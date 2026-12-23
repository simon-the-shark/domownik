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
    final after = sensors(stock: 6, next: march, quantity: "6 szt.");
    final undone = undoMedicineChange(after, before: before, after: after);
    expect(undone.stock, isNull);
    expect(undone.nextPurchaseOn, isNull);
    expect(undone.quantity, isNull);
  });

  test("pieces used and dates changed since stay", () {
    final before = sensors(stock: 1);
    final after = sensors(stock: 7, next: march);
    final stored = sensors(stock: 6, next: april, inUse: DateTime.utc(2026, 12, 6));
    final undone = undoMedicineChange(stored, before: before, after: after);
    expect(undone.stock, 0);
    expect(undone.nextPurchaseOn, april);
    expect(undone.inUseSince, DateTime.utc(2026, 12, 6));
  });

  test("a use taken back returns its piece on top of a purchase made since; the stock never goes below zero", () {
    expect(undoMedicineChange(sensors(stock: 9), before: sensors(stock: 4), after: sensors(stock: 3)).stock, 10);
    expect(undoMedicineChange(sensors(stock: 2), before: sensors(), after: sensors(stock: 6)).stock, 0);
    expect(
      undoMedicineChange(sensors(), before: sensors(stock: 4), after: sensors(stock: 3)).stock,
      isNull,
      reason: "somebody stopped counting it meanwhile",
    );
  });
}
