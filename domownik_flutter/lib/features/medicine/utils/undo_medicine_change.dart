import "package:domownik_client/domownik_client.dart";

/// The [stored] item without the change that turned [before] into [after] (a purchase or a use taken back). A field
/// somebody changed again since keeps their value. The stock follows the purchases and uses by itself.
Medicine undoMedicineChange(Medicine stored, {required Medicine before, required Medicine after}) {
  T undo<T>(T Function(Medicine medicine) field) => field(stored) == field(after) ? field(before) : field(stored);

  return stored.copyWith()
    ..nextPurchaseOn = undo((medicine) => medicine.nextPurchaseOn)
    ..earliestPurchaseOn = undo((medicine) => medicine.earliestPurchaseOn)
    ..quantity = undo((medicine) => medicine.quantity)
    ..inUseSince = undo((medicine) => medicine.inUseSince)
    // Only changes when a row from before the stock was counted from them is deleted ([inOldStock]).
    ..stock = undo((medicine) => medicine.stock);
}
