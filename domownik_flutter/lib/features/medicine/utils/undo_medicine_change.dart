import "dart:math" as math;

import "package:domownik_client/domownik_client.dart";

/// The [stored] item without the change that turned [before] into [after] (a purchase or a use taken back).
///
/// What happened to it since stays: pieces bought or used meanwhile still count, and a field somebody changed again
/// keeps their value.
Medicine undoMedicineChange(Medicine stored, {required Medicine before, required Medicine after}) {
  T undo<T>(T Function(Medicine medicine) field) => field(stored) == field(after) ? field(before) : field(stored);

  final stock = stored.stock;
  return stored.copyWith()
    ..nextPurchaseOn = undo((medicine) => medicine.nextPurchaseOn)
    ..earliestPurchaseOn = undo((medicine) => medicine.earliestPurchaseOn)
    ..quantity = undo((medicine) => medicine.quantity)
    ..inUseSince = undo((medicine) => medicine.inUseSince)
    ..stock = stock == after.stock || stock == null
        ? undo((medicine) => medicine.stock)
        : math.max(0, stock + (before.stock ?? 0) - (after.stock ?? 0));
}
