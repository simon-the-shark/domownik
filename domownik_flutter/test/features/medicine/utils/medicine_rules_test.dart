import "package:clock/clock.dart";
import "package:domownik/features/medicine/utils/medicine_rules.dart";
import "package:domownik/utils/medicine_dates.dart";
import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter_test/flutter_test.dart";

Medicine _supply(String name, {DateTime? next, DateTime? prescription}) => Medicine(
  name: name,
  kind: MedicineKind.diabetes,
  nextPurchaseOn: next,
  prescriptionExpiresOn: prescription,
  createdAt: DateTime.utc(2026),
);

void main() {
  test("expiry states around the 30-day window", () {
    withClock(Clock.fixed(DateTime(2026, 12, 5, 9)), () {
      expect(expiryState(null), ExpiryState.ok);
      expect(expiryState(DateTime.utc(2026, 12, 4)), ExpiryState.expired);
      expect(expiryState(DateTime.utc(2027)), ExpiryState.soon);
      expect(expiryState(DateTime.utc(2027, 2)), ExpiryState.ok);
    });
  });

  test("next purchase, ending prescription and supply left", () {
    withClock(Clock.fixed(DateTime(2026, 12, 5, 9)), () {
      final items = [
        _supply("Insulina", next: DateTime.utc(2027, 1, 10), prescription: DateTime.utc(2027, 6)),
        _supply("Sensory", next: DateTime.utc(2026, 12, 14), prescription: DateTime.utc(2026, 12, 28)),
        _supply("Igły"),
      ].lock;
      expect(nextMedicinePurchase(items)?.name, "Sensory");
      expect(endingPrescriptions(items).map((item) => item.name), ["Sensory"]);
      final ended = _supply("Paski", prescription: DateTime.utc(2026, 11));
      expect(endingPrescriptions(items.add(ended)).map((item) => item.name), ["Paski", "Sensory"]);
      final purchase = MedicinePurchase(
        medicineId: UuidValue.fromString("0190d3a0-0000-7000-8000-000000000001"),
        purchasedOn: DateTime.utc(2026, 11, 14),
        coverageDays: 30,
      );
      expect(supplyLeft(items[1], purchase), closeTo(0.3, 0.001));
      expect(supplyLeft(items[2], purchase), isNull);
    });
  });

  test("search covers name, substance and notes; batch date as on the box", () {
    final medicine = Medicine(
      name: "Apap",
      kind: MedicineKind.medicine,
      substance: "Paracetamol",
      notes: "na gorączkę",
      createdAt: DateTime.utc(2026),
    );
    expect(matchesMedicine(medicine, "para"), isTrue);
    expect(matchesMedicine(medicine, "GORĄCZ"), isTrue);
    expect(matchesMedicine(medicine, "ibuprofen"), isFalse);
    expect(formatBatch(DateTime.utc(2027, 3)), "03.2027");
  });

  test("supply forecast: change date, run-out date and the shortfall before the next purchase", () {
    withClock(Clock.fixed(DateTime(2026, 12, 5, 9)), () {
      Medicine sensors({int? stock, int? wear, DateTime? since, DateTime? next}) => Medicine(
        name: "Sensory",
        kind: MedicineKind.diabetes,
        stock: stock,
        wearDays: wear,
        inUseSince: since,
        nextPurchaseOn: next,
        createdAt: DateTime.utc(2026),
      );

      expect(supplyForecast(sensors(stock: 3)), (changeOn: null, runsOutOn: null, shortDays: 0));
      // Current sensor from 1 Dec changes on 15 Dec, 2 more last until 12 Jan; the purchase on 20 Jan is 8 days late.
      expect(
        supplyForecast(sensors(stock: 2, wear: 14, since: DateTime.utc(2026, 12), next: DateTime.utc(2027, 1, 20))),
        (changeOn: DateTime(2026, 12, 15), runsOutOn: DateTime(2027, 1, 12), shortDays: 8),
      );
      // Enough until the purchase.
      expect(
        supplyForecast(sensors(stock: 4, wear: 14, since: DateTime.utc(2026, 12), next: DateTime.utc(2027, 1, 20))),
        (changeOn: DateTime(2026, 12, 15), runsOutOn: DateTime(2027, 2, 9), shortDays: 0),
      );
      // Nothing in use yet: counted from today.
      expect(supplyForecast(sensors(stock: 1, wear: 10)).runsOutOn, DateTime(2026, 12, 15));
    });
  });
}
