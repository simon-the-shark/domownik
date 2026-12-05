import "package:clock/clock.dart";
import "package:domownik/features/medicine/api/medicine_repository.dart";
import "package:domownik_client/domownik_client.dart";
import "package:flutter_test/flutter_test.dart";

import "../../../testing/fake_household.dart";

void main() {
  test("a purchase sets the next one; undo and delete with restore keep the history straight", () async {
    final fake = await FakeHousehold.create();
    final container = fake.container();
    final repository = container.read(medicineRepositoryProvider.notifier);
    container.listen(medicineRepositoryProvider, (_, _) {});

    await repository.save(Medicine(name: "Sensory", kind: MedicineKind.diabetes, createdAt: clock.now().toUtc()));
    final sensors = (await Medicine.db.find(fake.session)).single;

    final recorded = await repository.recordPurchase(
      sensors,
      purchasedOn: DateTime(2026, 12, 5),
      coverageDays: 90,
      quantity: "3 sztuki",
    );
    var row = (await Medicine.db.find(fake.session)).single;
    expect(row.nextPurchaseOn, DateTime.utc(2027, 3, 5));
    expect(row.quantity, "3 sztuki");
    expect(recorded.purchase.coverageDays, 90);

    await repository.undoPurchase(recorded);
    row = (await Medicine.db.find(fake.session)).single;
    expect(row.nextPurchaseOn, isNull);
    expect(await MedicinePurchase.db.count(fake.session), 0);

    await repository.recordPurchase(row, purchasedOn: DateTime(2026, 12, 5), coverageDays: 30);
    row = (await Medicine.db.find(fake.session)).single;
    final history = await repository.delete(row);
    expect(history, hasLength(1));
    expect(await Medicine.db.count(fake.session), 0);

    await repository.restore(row, history);
    expect(await Medicine.db.count(fake.session), 1);
    expect(await MedicinePurchase.db.count(fake.session), 1);
  });
}
