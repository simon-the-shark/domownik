import "package:clock/clock.dart";
import "package:domownik_client/domownik_client.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";

import "../../../providers/household_provider.dart";
import "../../../utils/dates.dart";

part "medicine_repository.g.dart";

/// A recorded purchase together with the item as it was before, so it can be taken back.
typedef RecordedPurchase = ({MedicinePurchase purchase, Medicine before});

/// Writes to the medicine cabinet. Reading goes through the shared `medicinesProvider`.
@riverpod
class MedicineRepository extends _$MedicineRepository {
  @override
  void build() {}

  /// Inserts a new item (no id) or updates an existing one.
  Future<void> save(Medicine medicine) => writeInHousehold(
    ref,
    (session, transaction) => medicine.id == null
        ? Medicine.db.insertRow(session, medicine.copyWith(createdAt: clock.now().toUtc()), transaction: transaction)
        : Medicine.db.updateRow(session, medicine, transaction: transaction),
  );

  /// Deletes the item with its purchase history; [restore] puts both back.
  Future<List<MedicinePurchase>> delete(Medicine medicine) => writeInHousehold(ref, (session, transaction) async {
    final purchases = await MedicinePurchase.db.find(
      session,
      where: (t) => t.medicineId.equals(medicine.id),
      transaction: transaction,
    );
    await MedicinePurchase.db.delete(session, purchases, transaction: transaction);
    await Medicine.db.deleteRow(session, medicine, transaction: transaction);
    return purchases;
  });

  Future<void> restore(Medicine medicine, List<MedicinePurchase> purchases) =>
      writeInHousehold(ref, (session, transaction) async {
        await Medicine.db.insertRow(session, medicine, transaction: transaction);
        await MedicinePurchase.db.insert(session, purchases, transaction: transaction);
      });

  /// Records a purchase of a diabetes supply; the next purchase falls [coverageDays] after [purchasedOn].
  Future<RecordedPurchase> recordPurchase(
    Medicine medicine, {
    required DateTime purchasedOn,
    required int coverageDays,
    String? quantity,
  }) => writeInHousehold(ref, (session, transaction) async {
    final me = await myMemberId(ref, session, transaction: transaction);
    final purchase = await MedicinePurchase.db.insertRow(
      session,
      MedicinePurchase(
        medicineId: medicine.id!,
        purchasedOn: storeDay(purchasedOn),
        quantity: quantity,
        coverageDays: coverageDays,
        purchasedBy: me,
      ),
      transaction: transaction,
    );
    await Medicine.db.updateRow(
      session,
      medicine.copyWith(
        nextPurchaseOn: storeDay(purchasedOn.add(Duration(days: coverageDays))),
        quantity: quantity ?? medicine.quantity,
      ),
      transaction: transaction,
    );
    return (purchase: purchase, before: medicine);
  });

  Future<void> undoPurchase(RecordedPurchase recorded) => writeInHousehold(ref, (session, transaction) async {
    await MedicinePurchase.db.deleteRow(session, recorded.purchase, transaction: transaction);
    await Medicine.db.updateRow(session, recorded.before, transaction: transaction);
  });
}
