import "package:domownik/features/medicine/models/medicine_form.dart";
import "package:domownik/features/medicine/utils/medicine_row.dart";
import "package:domownik_client/domownik_client.dart";
import "package:flutter_test/flutter_test.dart";

void main() {
  final day = DateTime(2026, 12, 24);
  final before = Medicine(
    name: "Sensory",
    kind: MedicineKind.diabetes,
    inUseSince: DateTime.utc(2026, 12),
    nextPurchaseOn: DateTime.utc(2027, 2),
    createdAt: DateTime.utc(2026),
  );
  Medicine row(MedicineKind kind) => medicineRow(
    before,
    form: const MedicineForm(name: " Sensory G7 ", stock: "3", wearDays: "10", notes: "  "),
    kind: kind,
    memberId: null,
    expires: day,
    prescriptionExpires: day,
    earliestPurchase: null,
    inUseSince: DateTime(2026, 12, 20),
  );

  test("a diabetes supply keeps its prescription and wear", () {
    final supply = row(MedicineKind.diabetes);
    expect((supply.name, supply.stock, supply.wearDays, supply.notes), ("Sensory G7", 3, 10, null));
    expect(supply.nextPurchaseOn, before.nextPurchaseOn);
    expect((supply.prescriptionExpiresOn, supply.inUseSince), (DateTime.utc(2026, 12, 24), DateTime.utc(2026, 12, 20)));
  });

  test("another medicine has neither", () {
    final medicine = row(MedicineKind.medicine);
    expect((medicine.prescriptionExpiresOn, medicine.wearDays, medicine.inUseSince), (null, null, null));
    expect(medicine.nextPurchaseOn, isNull, reason: "the calendar would still show a purchase");
    expect(medicine.expiresOn, DateTime.utc(2026, 12, 24));
  });
}
