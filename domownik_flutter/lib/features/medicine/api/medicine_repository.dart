import "package:clock/clock.dart";
import "package:domownik_client/domownik_client.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";
import "package:serverpod_database/serverpod_database.dart" show DatabaseSession, Transaction;

import "../../../core/serverpod_client.dart";
import "../../../providers/attachments_provider.dart";
import "../../../providers/household_provider.dart";
import "../../../utils/current_household.dart";
import "../../../utils/dates.dart";
import "../../../utils/medicine_stock.dart";
import "../../../utils/store_changes.dart";
import "../models/imported_supply.dart";
import "../utils/diabetyk24_history.dart";
import "../utils/stock_history.dart";
import "../utils/undo_medicine_change.dart";

part "medicine_repository.g.dart";

/// A recorded purchase together with the item before and after it, so it can be taken back.
typedef RecordedPurchase = ({MedicinePurchase purchase, Medicine before, Medicine after});

/// A recorded use (a new sensor, pen or box opened) together with the item before and after it.
typedef RecordedUsage = ({MedicineUsage usage, Medicine before, Medicine after});

/// Imported purchases together with each supply before and after them, so they can be taken back.
typedef RecordedPurchases = ({List<MedicinePurchase> purchases, List<({Medicine before, Medicine after})> supplies});

/// Supplies added from orders with their purchases, so they can be taken back.
typedef AddedSupplies = ({List<Medicine> medicines, List<MedicinePurchase> purchases});

/// What deleting an item takes with it, so [MedicineRepository.restore] can put it back.
typedef MedicineHistory = ({
  Medicine medicine,
  List<MedicinePurchase> purchases,
  List<MedicineUsage> usages,
  List<Attachment> files,
});

/// The count and its time only make sense together.
const _stockColumns = {"stock", "stockCountedAt"};

/// Writes to the medicine cabinet. Reading goes through the shared `medicinesProvider`.
@Riverpod(keepAlive: true)
class MedicineRepository extends _$MedicineRepository {
  @override
  void build() {}

  /// The medicine with this barcode (GTIN) in the Polish register of medicinal products, or null when it is not there.
  /// Needs the server (only the code leaves the phone): throws when offline or when the register is unreachable.
  Future<MedicinePack?> findPack(String gtin) => ref.read(serverpodClientProvider).medicineRegistry.lookup(gtin);

  /// Inserts a new item (no id) or stores what changed in an existing one since [before], the item it was made from,
  /// both with the stock as the screens show it (`medicinesProvider`). Another number in [medicine] is a new count.
  Future<Medicine> save(Medicine medicine, {Medicine? before}) {
    final now = clock.now().toUtc();
    return writeInHousehold(ref, (session, transaction) async {
      if (medicine.id == null) {
        final added = medicine.copyWith(createdAt: now, stockCountedAt: now);
        return Medicine.db.insertRow(session, added, transaction: transaction);
      }
      final opened = before ?? await _shown(session, medicine, transaction);
      final counted = medicine.stock == opened.stock
          ? medicine
          : medicine.copyWith(stockCountedAt: await _countedAt(session, medicine.id!, now, transaction));
      return counted.storeChanges(session, since: opened, transaction: transaction, together: _stockColumns);
    });
  }

  Future<DateTime> _countedAt(DatabaseSession session, UuidValue id, DateTime now, Transaction transaction) async {
    final purchases = await MedicinePurchase.db.find(
      session,
      where: (t) => t.medicineId.equals(id),
      transaction: transaction,
    );
    final usages = await MedicineUsage.db.find(
      session,
      where: (t) => t.medicineId.equals(id),
      transaction: transaction,
    );
    return countedAt([
      for (final purchase in purchases) purchase.createdAt,
      for (final usage in usages) usage.createdAt,
    ], now);
  }

  /// [medicine] as it is stored, with what is in stock now.
  Future<Medicine> shown(Medicine medicine) =>
      writeInHousehold(ref, (session, transaction) => _shown(session, medicine, transaction));

  Future<Medicine> _shown(DatabaseSession session, Medicine medicine, Transaction transaction) async =>
      (await withCurrentStock(session, [
        await _stored(session, medicine, transaction),
      ], transaction: transaction)).single;

  /// Deletes the item with its purchases, uses and files; [restore] puts everything back.
  Future<MedicineHistory> delete(Medicine medicine) async {
    final id = medicine.id;
    final files = id == null ? const <Attachment>[] : await ref.read(attachmentWriterProvider.notifier).deleteOwned(id);
    return writeInHousehold(ref, (session, transaction) async {
      final stored = await _stored(session, medicine, transaction);
      final purchases = await MedicinePurchase.db.find(
        session,
        where: (t) => t.medicineId.equals(medicine.id),
        transaction: transaction,
      );
      final usages = await MedicineUsage.db.find(
        session,
        where: (t) => t.medicineId.equals(medicine.id),
        transaction: transaction,
      );
      await MedicinePurchase.db.delete(session, purchases, transaction: transaction);
      await MedicineUsage.db.delete(session, usages, transaction: transaction);
      await Medicine.db.deleteRow(session, medicine, transaction: transaction);
      return (medicine: stored, purchases: purchases, usages: usages, files: files);
    });
  }

  Future<void> restore(MedicineHistory history) async {
    await writeInHousehold(ref, (session, transaction) async {
      await Medicine.db.insertRow(session, history.medicine, transaction: transaction);
      await MedicinePurchase.db.insert(session, history.purchases, transaction: transaction);
      await MedicineUsage.db.insert(session, history.usages, transaction: transaction);
    });
    await ref.read(attachmentWriterProvider.notifier).restoreOwned(history.files);
  }

  /// [medicine] as it is stored now: the screen's copy may be from before the last tap.
  Future<Medicine> _stored(DatabaseSession session, Medicine medicine, Transaction transaction) async =>
      await Medicine.db.findById(session, medicine.id!, transaction: transaction) ?? medicine;

  /// Takes back the change that turned [before] into [after], from the item as it is stored now.
  Future<void> _undo(
    DatabaseSession session, {
    required Medicine before,
    required Medicine after,
    required Transaction transaction,
  }) => after.changeStored(
    session,
    (stored) => undoMedicineChange(stored, before: before, after: after),
    transaction: transaction,
  );

  /// Records a purchase of a diabetes supply; the next purchase falls [coverageDays] after [purchasedOn], unless a
  /// newer purchase already moved it further. [units] (sensors, pens, boxes) are added to the stock. [externalRef]
  /// marks an imported order line: null when it is recorded already (on the other phone meanwhile).
  Future<RecordedPurchase?> recordPurchase(
    Medicine medicine, {
    required DateTime purchasedOn,
    required int coverageDays,
    String? quantity,
    int? units,
    String? externalRef,
  }) => writeInHousehold(ref, (session, transaction) async {
    if (externalRef != null && await _isRecorded(session, externalRef, transaction)) return null;
    final me = await myMemberId(ref, session, transaction: transaction);
    final before = await _stored(session, medicine, transaction);
    final newer = await MedicinePurchase.db.count(
      session,
      where: (t) => t.medicineId.equals(medicine.id) & (t.purchasedOn > storeDay(purchasedOn)),
      transaction: transaction,
    );
    final purchase = await MedicinePurchase.db.insertRow(
      session,
      MedicinePurchase(
        id: externalRef == null ? null : importedPurchaseId(medicine.id!, externalRef),
        medicineId: medicine.id!,
        purchasedOn: storeDay(purchasedOn),
        quantity: quantity,
        units: units,
        coverageDays: coverageDays,
        purchasedBy: me,
        externalRef: externalRef,
        createdAt: recordedAt(before, clock.now().toUtc()),
      ),
      transaction: transaction,
    );
    final after = await withPurchase(
      before,
      purchasedOn: purchasedOn,
      coverageDays: coverageDays,
      quantity: quantity,
      keepLater: externalRef != null || newer > 0,
    ).storeChanges(session, since: before, transaction: transaction);
    return (purchase: purchase, before: before, after: after);
  });

  Future<bool> _isRecorded(DatabaseSession session, String externalRef, Transaction transaction) async =>
      await MedicinePurchase.db.count(
        session,
        where: (t) => t.externalRef.equals(externalRef),
        transaction: transaction,
      ) >
      0;

  /// Records imported order lines of existing supplies in one go, oldest first: each adds its pieces to the stock
  /// and the next purchase becomes the latest one any of them covers until. Lines recorded already are left out.
  Future<RecordedPurchases> recordPurchases(
    List<({UuidValue medicineId, ImportedPurchase purchase})> lines,
  ) => writeInHousehold(ref, (session, transaction) async {
    final me = await myMemberId(ref, session, transaction: transaction);
    final recorded = clock.now().toUtc();
    final sorted = [...lines]..sort((a, b) => a.purchase.purchasedOn.compareTo(b.purchase.purchasedOn));
    final before = <UuidValue, Medicine>{};
    final current = <UuidValue, Medicine>{};
    final purchases = <MedicinePurchase>[];
    for (final (:medicineId, :purchase) in sorted) {
      final medicine = current[medicineId] ?? await Medicine.db.findById(session, medicineId, transaction: transaction);
      if (medicine == null || await _isRecorded(session, purchase.externalRef, transaction)) continue;
      before.putIfAbsent(medicineId, () => medicine);
      purchases.add(
        await MedicinePurchase.db.insertRow(
          session,
          _importedRow(purchase, medicineId: medicineId, me: me, recorded: recordedAt(medicine, recorded)),
          transaction: transaction,
        ),
      );
      current[medicineId] = withPurchase(
        medicine,
        purchasedOn: purchase.purchasedOn,
        coverageDays: purchase.coverageDays,
        keepLater: true,
      );
    }
    final supplies = [
      for (final MapEntry(key: id, value: medicine) in current.entries)
        (before: before[id]!, after: await medicine.storeChanges(session, since: before[id], transaction: transaction)),
    ];
    return (purchases: purchases, supplies: supplies);
  });

  MedicinePurchase _importedRow(
    ImportedPurchase purchase, {
    required UuidValue medicineId,
    required UuidValue? me,
    required DateTime recorded,
  }) => MedicinePurchase(
    id: importedPurchaseId(medicineId, purchase.externalRef),
    medicineId: medicineId,
    purchasedOn: storeDay(purchase.purchasedOn),
    units: purchase.units,
    coverageDays: purchase.coverageDays,
    purchasedBy: me,
    externalRef: purchase.externalRef,
    createdAt: recorded,
  );

  Future<void> undoPurchases(RecordedPurchases recorded) => writeInHousehold(ref, (session, transaction) async {
    await MedicinePurchase.db.delete(session, recorded.purchases, transaction: transaction);
    for (final (:before, :after) in recorded.supplies) {
      await _undo(session, before: before, after: after, transaction: transaction);
    }
  });

  /// Adds diabetes supplies worked out from orders (for the person using this phone), each with its purchases.
  Future<AddedSupplies> addSupplies(List<SupplySetup> setups) => writeInHousehold(ref, (session, transaction) async {
    final me = await myMemberId(ref, session, transaction: transaction);
    // The stock was worked out from these purchases, so they are recorded when it is counted and not on top of it.
    final now = clock.now().toUtc();
    final medicines = <Medicine>[];
    final purchases = <MedicinePurchase>[];
    for (final setup in setups) {
      final next = setup.nextPurchaseOn;
      final medicine = await Medicine.db.insertRow(
        session,
        Medicine(
          name: setup.name,
          kind: MedicineKind.diabetes,
          memberId: me,
          stock: setup.stock,
          stockCountedAt: now,
          wearDays: setup.wearDays,
          nextPurchaseOn: next == null ? null : storeDay(next),
          createdAt: now,
        ),
        transaction: transaction,
      );
      medicines.add(medicine);
      for (final purchase in setup.purchases) {
        purchases.add(
          await MedicinePurchase.db.insertRow(
            session,
            _importedRow(purchase, medicineId: medicine.id!, me: me, recorded: now),
            transaction: transaction,
          ),
        );
      }
    }
    return (medicines: medicines, purchases: purchases);
  });

  /// Adds the supplies [missing] finds against the cabinet (for the person using this phone), with nothing in stock:
  /// what is really left is typed in or comes with the next purchase. Nothing without a household.
  Future<List<OrderedSupply>> addOrderedSupplies(
    List<OrderedSupply> Function(List<Medicine> supplies, List<MedicinePurchase> purchases) missing,
  ) => writeInHousehold(ref, (session, transaction) async {
    if (await currentHousehold(session, transaction: transaction) == null) return const [];
    final supplies = missing(
      await Medicine.db.find(session, where: (t) => t.kind.equals(MedicineKind.diabetes), transaction: transaction),
      await MedicinePurchase.db.find(session, transaction: transaction),
    );
    if (supplies.isEmpty) return const [];
    final me = await myMemberId(ref, session, transaction: transaction);
    final now = clock.now().toUtc();
    await Medicine.db.insert(session, [
      for (final supply in supplies)
        Medicine(
          name: supply.name,
          kind: MedicineKind.diabetes,
          memberId: me,
          stock: 0,
          stockCountedAt: now,
          wearDays: supply.wearDays,
          createdAt: now,
        ),
    ], transaction: transaction);
    return supplies;
  });

  Future<void> removeAddedSupplies(AddedSupplies added) => writeInHousehold(ref, (session, transaction) async {
    await MedicinePurchase.db.delete(session, added.purchases, transaction: transaction);
    await Medicine.db.delete(session, added.medicines, transaction: transaction);
  });

  Future<void> undoPurchase(RecordedPurchase recorded) => writeInHousehold(ref, (session, transaction) async {
    await MedicinePurchase.db.deleteRow(session, recorded.purchase, transaction: transaction);
    await _undo(session, before: recorded.before, after: recorded.after, transaction: transaction);
  });

  /// A new unit was opened (a sensor put on, a pen started): one less in stock (`currentStock` counts it), and with a
  /// wear time set, the current one is in use from [day].
  Future<RecordedUsage> recordUsage(Medicine medicine, {required DateTime day}) =>
      writeInHousehold(ref, (session, transaction) async {
        final me = await myMemberId(ref, session, transaction: transaction);
        final before = await _stored(session, medicine, transaction);
        final usage = await MedicineUsage.db.insertRow(
          session,
          MedicineUsage(
            medicineId: medicine.id!,
            usedOn: storeDay(day),
            usedBy: me,
            createdAt: recordedAt(before, clock.now().toUtc()),
          ),
          transaction: transaction,
        );
        final after = await before
            .copyWith(inUseSince: before.wearDays == null ? before.inUseSince : storeDay(day))
            .storeChanges(session, since: before, transaction: transaction);
        return (usage: usage, before: before, after: after);
      });

  Future<void> undoUsage(RecordedUsage recorded) => writeInHousehold(ref, (session, transaction) async {
    await MedicineUsage.db.deleteRow(session, recorded.usage, transaction: transaction);
    await _undo(session, before: recorded.before, after: recorded.after, transaction: transaction);
  });

  /// Deletes a purchase recorded by mistake and works out the stock and the next purchase without it. Null when the
  /// supply or the purchase is gone; [undoDeletePurchase] puts it back.
  Future<RecordedPurchase?> deletePurchase(MedicinePurchase purchase) =>
      writeInHousehold(ref, (session, transaction) async {
        final before = await Medicine.db.findById(session, purchase.medicineId, transaction: transaction);
        final purchases = await MedicinePurchase.db.find(
          session,
          where: (t) => t.medicineId.equals(purchase.medicineId),
          transaction: transaction,
        );
        if (before == null || !purchases.any((other) => other.id == purchase.id)) return null;
        await MedicinePurchase.db.deleteRow(session, purchase, transaction: transaction);
        final after = await withoutPurchase(
          before,
          purchase,
          purchases.where((other) => other.id != purchase.id),
        ).storeChanges(session, since: before, transaction: transaction);
        return (purchase: purchase, before: before, after: after);
      });

  Future<void> undoDeletePurchase(RecordedPurchase deleted) => writeInHousehold(ref, (session, transaction) async {
    await MedicinePurchase.db.insertRow(session, deleted.purchase, transaction: transaction);
    await _undo(session, before: deleted.before, after: deleted.after, transaction: transaction);
  });

  /// Deletes a use recorded by mistake: its piece is back in the stock. Null when the item or the use is gone;
  /// [undoDeleteUsage] puts it back.
  Future<RecordedUsage?> deleteUsage(MedicineUsage usage) => writeInHousehold(ref, (session, transaction) async {
    final before = await Medicine.db.findById(session, usage.medicineId, transaction: transaction);
    final usages = await MedicineUsage.db.find(
      session,
      where: (t) => t.medicineId.equals(usage.medicineId),
      transaction: transaction,
    );
    if (before == null || !usages.any((other) => other.id == usage.id)) return null;
    await MedicineUsage.db.deleteRow(session, usage, transaction: transaction);
    final after = await withoutUsage(
      before,
      usage,
      usages.where((other) => other.id != usage.id),
    ).storeChanges(session, since: before, transaction: transaction);
    return (usage: usage, before: before, after: after);
  });

  Future<void> undoDeleteUsage(RecordedUsage deleted) => writeInHousehold(ref, (session, transaction) async {
    await MedicineUsage.db.insertRow(session, deleted.usage, transaction: transaction);
    await _undo(session, before: deleted.before, after: deleted.after, transaction: transaction);
  });
}
