import "package:domownik/features/medicine/utils/undo_medicine_change.dart";
import "package:domownik_client/domownik_client.dart";
import "package:flutter_test/flutter_test.dart";

void main() {
  Medicine sensors({int? stock, DateTime? next, DateTime? inUse, String? quantity}) => Medicine(
    name: "Sensory",
    kind: MedicineKind.diabetes,
    stock: stock,
    nextPurchaseOn: next,
    inUseSince: inUse,
    quantity: quantity,
    createdAt: DateTime.utc(2026),
  );
  final march = DateTime.utc(2027, 3, 5);
  final april = DateTime.utc(2027, 4, 5);

  test("nothing happened since: the item is as before the change", () {
    final before = sensors();
    final after = sensors(next: march, quantity: "6 szt.");
    final undone = undoMedicineChange(after, before: before, after: after);
    expect((undone.nextPurchaseOn, undone.quantity), (null, null));
  });

  test("a new count and dates changed since stay", () {
    final before = sensors(stock: 1);
    final after = sensors(stock: 1, next: march);
    final stored = sensors(stock: 6, next: april, inUse: DateTime.utc(2026, 12, 6));
    final undone = undoMedicineChange(stored, before: before, after: after);
    expect((undone.stock, undone.nextPurchaseOn, undone.inUseSince), (6, april, DateTime.utc(2026, 12, 6)));
  });
}
