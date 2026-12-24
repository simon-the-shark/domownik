import "dart:math" as math;

import "package:domownik_client/domownik_client.dart";
import "package:serverpod_database/serverpod_database.dart" show DatabaseSession, Transaction;

/// What is in stock now. `Medicine.stock` holds only the last count; purchases add to it and uses take away from it, by
/// when they were recorded. Each is a row of its own, so two phones offline at once both count after the sync, where
/// one shared number would keep only the later phone's.
///
/// Null: nobody counts it. A purchase with pieces starts counting.
int? currentStock(Medicine medicine, Iterable<MedicinePurchase> purchases, Iterable<MedicineUsage> usages) {
  final counted = medicine.stockCountedAt;
  // A row without a time is already in the number.
  bool later(DateTime? recorded) => recorded != null && (counted == null || recorded.isAfter(counted));
  final changes = [
    for (final purchase in purchases)
      if (purchase.medicineId == medicine.id && later(purchase.createdAt))
        if (purchase.units case final units?) (at: purchase.createdAt!, id: purchase.id!.uuid, by: units),
    for (final usage in usages)
      if (usage.medicineId == medicine.id && later(usage.createdAt)) (at: usage.createdAt!, id: usage.id!.uuid, by: -1),
  ]..sort((a, b) => a.at != b.at ? a.at.compareTo(b.at) : a.id.compareTo(b.id));
  var stock = medicine.stock;
  for (final change in changes) {
    if (change.by < 0) {
      // Something used that nobody knew was there: the count was too low, and it can't get below nothing.
      if (stock case final left?) stock = math.max(0, left + change.by);
    } else {
      stock = (stock ?? 0) + change.by;
    }
  }
  return stock;
}

/// When a purchase or a use of [medicine] made [now] is recorded: after the last count, also when the phone that counted
/// has its clock ahead.
DateTime recordedAt(Medicine medicine, DateTime now) {
  final after = medicine.stockCountedAt?.add(const Duration(milliseconds: 1));
  return after != null && after.isAfter(now) ? after : now;
}

/// When a count made [now] happened: not before the [changes] this phone already knows about.
DateTime countedAt(Iterable<DateTime?> changes, DateTime now) =>
    changes.nonNulls.fold(now, (latest, change) => change.isAfter(latest) ? change : latest);

/// [medicines] with [currentStock] in place of the count, for screens. Rows to store changes from must be read from the
/// database, not taken from here (`MedicineRepository` does).
Future<List<Medicine>> withCurrentStock(
  DatabaseSession session,
  List<Medicine> medicines, {
  Transaction? transaction,
}) async {
  final purchases = await MedicinePurchase.db.find(session, transaction: transaction);
  final usages = await MedicineUsage.db.find(session, transaction: transaction);
  return [for (final medicine in medicines) medicine.copyWith()..stock = currentStock(medicine, purchases, usages)];
}
