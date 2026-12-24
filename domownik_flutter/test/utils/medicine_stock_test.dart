import "package:domownik/utils/medicine_stock.dart";
import "package:domownik_client/domownik_client.dart";
import "package:flutter_test/flutter_test.dart";

void main() {
  final id = const Uuid().v7obj();
  DateTime at(int hour) => DateTime.utc(2026, 12, 6, hour);
  Medicine sensors(int? stock, {int? counted}) => Medicine(
    id: id,
    name: "Sensory",
    kind: MedicineKind.diabetes,
    stock: stock,
    stockCountedAt: counted == null ? null : at(counted),
    createdAt: at(0),
  );
  MedicinePurchase bought(int? units, int? hour) => MedicinePurchase(
    id: const Uuid().v7obj(),
    medicineId: id,
    purchasedOn: at(0),
    coverageDays: 30,
    units: units,
    createdAt: hour == null ? null : at(hour),
  );
  MedicineUsage used(int? hour, {UuidValue? of}) => MedicineUsage(
    id: const Uuid().v7obj(),
    medicineId: of ?? id,
    usedOn: at(0),
    createdAt: hour == null ? null : at(hour),
  );

  test("only what was recorded after the count changes it", () {
    expect(currentStock(sensors(5, counted: 8), [bought(3, 7), bought(4, 9)], [used(8), used(10)]), 8);
    expect(currentStock(sensors(5), [bought(3, null)], [used(null), used(9)]), 4);
    expect(currentStock(sensors(5), const [], [used(9, of: const Uuid().v7obj())]), 5);
  });

  test("it never goes below zero, so a later purchase counts in full", () {
    expect(currentStock(sensors(1, counted: 8), [bought(3, 12)], [used(9), used(10)]), 3);
  });

  test("not counted: uses change nothing, a purchase with pieces starts counting", () {
    expect(currentStock(sensors(null, counted: 8), [bought(null, 9)], [used(10)]), isNull);
    expect(currentStock(sensors(null, counted: 8), [bought(6, 9)], [used(7), used(10)]), 5);
  });

  test("a phone with its clock behind records after the count it has seen", () {
    expect(recordedAt(sensors(5, counted: 12), at(9)).isAfter(at(12)), isTrue);
    expect(countedAt([null, at(13), at(7)], at(9)), at(13));
  });
}
