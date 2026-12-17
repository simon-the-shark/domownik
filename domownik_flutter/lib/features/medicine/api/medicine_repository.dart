import "dart:math" as math;

import "package:clock/clock.dart";
import "package:domownik_client/domownik_client.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";

import "../../../core/serverpod_client.dart";
import "../../../providers/attachments_provider.dart";
import "../../../providers/household_provider.dart";
import "../../../utils/dates.dart";

part "medicine_repository.g.dart";

/// A recorded purchase together with the item as it was before, so it can be taken back.
typedef RecordedPurchase = ({MedicinePurchase purchase, Medicine before});

/// A recorded use (a new sensor, pen or box opened) together with the item as it was before.
typedef RecordedUsage = ({MedicineUsage usage, Medicine before});

/// What deleting an item takes with it, so [MedicineRepository.restore] can put it back.
typedef MedicineHistory = ({List<MedicinePurchase> purchases, List<MedicineUsage> usages, List<Attachment> files});

/// Writes to the medicine cabinet. Reading goes through the shared `medicinesProvider`.
@Riverpod(keepAlive: true)
class MedicineRepository extends _$MedicineRepository {
  @override
  void build() {}

  /// The medicine with this barcode (GTIN) in the Polish register of medicinal products, or null when it is not there.
  /// Needs the server (only the code leaves the phone): throws when offline or when the register is unreachable.
  Future<MedicinePack?> findPack(String gtin) => ref.read(serverpodClientProvider).medicineRegistry.lookup(gtin);

  /// Inserts a new item (no id) or updates an existing one.
  Future<Medicine> save(Medicine medicine) => writeInHousehold(
    ref,
    (session, transaction) => medicine.id == null
        ? Medicine.db.insertRow(session, medicine.copyWith(createdAt: clock.now().toUtc()), transaction: transaction)
        : Medicine.db.updateRow(session, medicine, transaction: transaction),
  );

  /// Deletes the item with its purchases, uses and files; [restore] puts everything back.
  Future<MedicineHistory> delete(Medicine medicine) async {
    final id = medicine.id;
    final files = id == null ? const <Attachment>[] : await ref.read(attachmentWriterProvider.notifier).deleteOwned(id);
    return writeInHousehold(ref, (session, transaction) async {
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
      return (purchases: purchases, usages: usages, files: files);
    });
  }

  Future<void> restore(Medicine medicine, MedicineHistory history) async {
    await writeInHousehold(ref, (session, transaction) async {
      await Medicine.db.insertRow(session, medicine, transaction: transaction);
      await MedicinePurchase.db.insert(session, history.purchases, transaction: transaction);
      await MedicineUsage.db.insert(session, history.usages, transaction: transaction);
    });
    await ref.read(attachmentWriterProvider.notifier).restoreOwned(history.files);
  }

  /// Records a purchase of a diabetes supply; the next purchase falls [coverageDays] after [purchasedOn].
  /// [units] (sensors, pens, boxes) are added to the stock. [externalRef] marks an imported order line.
  Future<RecordedPurchase> recordPurchase(
    Medicine medicine, {
    required DateTime purchasedOn,
    required int coverageDays,
    String? quantity,
    int? units,
    String? externalRef,
  }) => writeInHousehold(ref, (session, transaction) async {
    final me = await myMemberId(ref, session, transaction: transaction);
    final purchase = await MedicinePurchase.db.insertRow(
      session,
      MedicinePurchase(
        medicineId: medicine.id!,
        purchasedOn: storeDay(purchasedOn),
        quantity: quantity,
        units: units,
        coverageDays: coverageDays,
        purchasedBy: me,
        externalRef: externalRef,
      ),
      transaction: transaction,
    );
    await Medicine.db.updateRow(
      session,
      medicine.copyWith(
        nextPurchaseOn: storeDay(addDays(purchasedOn, coverageDays)),
        quantity: quantity ?? medicine.quantity,
        stock: units == null ? medicine.stock : (medicine.stock ?? 0) + units,
      ),
      transaction: transaction,
    );
    return (purchase: purchase, before: medicine);
  });

  Future<void> undoPurchase(RecordedPurchase recorded) => writeInHousehold(ref, (session, transaction) async {
    await MedicinePurchase.db.deleteRow(session, recorded.purchase, transaction: transaction);
    await Medicine.db.updateRow(session, recorded.before, transaction: transaction);
  });

  /// A new unit was opened (a sensor put on, a pen started): one less in stock, and with a wear time set,
  /// the current one is in use from [day].
  Future<RecordedUsage> recordUsage(Medicine medicine, {required DateTime day}) =>
      writeInHousehold(ref, (session, transaction) async {
        final me = await myMemberId(ref, session, transaction: transaction);
        final usage = await MedicineUsage.db.insertRow(
          session,
          MedicineUsage(medicineId: medicine.id!, usedOn: storeDay(day), usedBy: me),
          transaction: transaction,
        );
        final stock = medicine.stock;
        await Medicine.db.updateRow(
          session,
          medicine.copyWith(
            stock: stock == null ? null : math.max(0, stock - 1),
            inUseSince: medicine.wearDays == null ? medicine.inUseSince : storeDay(day),
          ),
          transaction: transaction,
        );
        return (usage: usage, before: medicine);
      });

  Future<void> undoUsage(RecordedUsage recorded) => writeInHousehold(ref, (session, transaction) async {
    await MedicineUsage.db.deleteRow(session, recorded.usage, transaction: transaction);
    await Medicine.db.updateRow(session, recorded.before, transaction: transaction);
  });
}
