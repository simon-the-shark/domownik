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

    await repository.recordPurchase(
      row,
      purchasedOn: DateTime(2026, 12, 5),
      coverageDays: 30,
      externalRef: "diabetyk24:1000000002:sensor",
    );
    expect((await MedicinePurchase.db.find(fake.session)).single.externalRef, "diabetyk24:1000000002:sensor");
    row = (await Medicine.db.find(fake.session)).single;
    final history = await repository.delete(row);
    expect(history.purchases, hasLength(1));
    expect(await Medicine.db.count(fake.session), 0);

    await repository.restore(row, history);
    expect(await Medicine.db.count(fake.session), 1);
    expect(await MedicinePurchase.db.count(fake.session), 1);
  });

  test("purchased pieces go to the stock, opening one takes it out and starts the wear time", () async {
    final fake = await FakeHousehold.create();
    final container = fake.container();
    final repository = container.read(medicineRepositoryProvider.notifier);
    container.listen(medicineRepositoryProvider, (_, _) {});

    await repository.save(
      Medicine(name: "Sensory", kind: MedicineKind.diabetes, stock: 1, wearDays: 14, createdAt: clock.now().toUtc()),
    );
    var row = (await Medicine.db.find(fake.session)).single;
    await repository.recordPurchase(row, purchasedOn: DateTime(2026, 12, 5), coverageDays: 90, units: 6);
    row = (await Medicine.db.find(fake.session)).single;
    expect(row.stock, 7);
    expect((await MedicinePurchase.db.find(fake.session)).single.units, 6);

    final used = await repository.recordUsage(row, day: DateTime(2026, 12, 6));
    row = (await Medicine.db.find(fake.session)).single;
    expect(row.stock, 6);
    expect(row.inUseSince, DateTime.utc(2026, 12, 6));
    expect(used.usage.usedOn, DateTime.utc(2026, 12, 6));

    await repository.undoUsage(used);
    row = (await Medicine.db.find(fake.session)).single;
    expect(row.stock, 7);
    expect(row.inUseSince, isNull);
    expect(await MedicineUsage.db.count(fake.session), 0);

    await repository.recordUsage(row, day: DateTime(2026, 12, 6));
    row = (await Medicine.db.find(fake.session)).single;
    final history = await repository.delete(row);
    expect(history.usages, hasLength(1));
    expect(await MedicineUsage.db.count(fake.session), 0);
    await repository.restore(row, history);
    expect(await MedicineUsage.db.count(fake.session), 1);
  });

  test("taking back a purchase keeps a piece opened since", () async {
    final fake = await FakeHousehold.create();
    final repository = fake.container().read(medicineRepositoryProvider.notifier);
    final sensors = await repository.save(
      Medicine(name: "Sensory", kind: MedicineKind.diabetes, stock: 2, wearDays: 14, createdAt: clock.now().toUtc()),
    );
    final bought = await repository.recordPurchase(
      sensors,
      purchasedOn: DateTime(2026, 12, 5),
      coverageDays: 90,
      units: 6,
    );
    await repository.recordUsage(sensors, day: DateTime(2026, 12, 6));

    await repository.undoPurchase(bought);
    final row = (await Medicine.db.find(fake.session)).single;
    expect(row.stock, 1);
    expect(row.nextPurchaseOn, isNull);
    expect(row.inUseSince, DateTime.utc(2026, 12, 6));
  });

  test("opening a cartridge of a medicine takes one piece out of the box and leaves its contents", () async {
    final fake = await FakeHousehold.create();
    final container = fake.container();
    final repository = container.read(medicineRepositoryProvider.notifier);
    container.listen(medicineRepositoryProvider, (_, _) {});

    final fiasp = await repository.save(
      Medicine(
        name: "Fiasp",
        kind: MedicineKind.medicine,
        quantity: "5 × 3 ml",
        stock: 5,
        createdAt: clock.now().toUtc(),
      ),
    );
    final used = await repository.recordUsage(fiasp, day: DateTime(2026, 12, 22));
    var row = (await Medicine.db.find(fake.session)).single;
    expect(row.stock, 4);
    expect(row.quantity, "5 × 3 ml");
    expect(row.inUseSince, isNull);

    await repository.undoUsage(used);
    row = (await Medicine.db.find(fake.session)).single;
    expect(row.stock, 5);
  });

  test("supplies from orders come with their purchases, stock and next purchase; undo takes all of it back", () async {
    final fake = await FakeHousehold.create();
    final container = fake.container();
    final repository = container.read(medicineRepositoryProvider.notifier);
    container.listen(medicineRepositoryProvider, (_, _) {});

    final added = await repository.addSupplies([
      (
        name: "Sensor CGM Simplera Sync",
        wearDays: 7,
        stock: 3,
        nextPurchaseOn: DateTime(2027, 1, 7),
        purchases: [
          (externalRef: "diabetyk24:1:sensor", purchasedOn: DateTime(2026, 12, 3), units: 5, coverageDays: 35),
        ],
      ),
    ]);
    final row = (await Medicine.db.find(fake.session)).single;
    expect(row.kind, MedicineKind.diabetes);
    expect(row.stock, 3);
    expect(row.wearDays, 7);
    expect(row.nextPurchaseOn, DateTime.utc(2027, 1, 7));
    expect(row.memberId, isNotNull, reason: "the person using this phone");
    final purchase = (await MedicinePurchase.db.find(fake.session)).single;
    expect(purchase.medicineId, row.id);
    expect(purchase.externalRef, "diabetyk24:1:sensor");

    await repository.removeAddedSupplies(added);
    expect(await Medicine.db.count(fake.session), 0);
    expect(await MedicinePurchase.db.count(fake.session), 0);
  });

  test("imported lines of known supplies are recorded together and undone together", () async {
    final fake = await FakeHousehold.create();
    final container = fake.container();
    final repository = container.read(medicineRepositoryProvider.notifier);
    container.listen(medicineRepositoryProvider, (_, _) {});

    final sensors = await repository.save(
      Medicine(name: "Sensory", kind: MedicineKind.diabetes, stock: 1, createdAt: clock.now().toUtc()),
    );
    final recorded = await repository.recordPurchases([
      (
        medicineId: sensors.id!,
        purchase: (externalRef: "diabetyk24:2:s", purchasedOn: DateTime(2026, 12, 10), units: 5, coverageDays: 35),
      ),
      (
        medicineId: sensors.id!,
        purchase: (externalRef: "diabetyk24:1:s", purchasedOn: DateTime(2026, 11, 12), units: 5, coverageDays: 35),
      ),
    ]);
    var row = (await Medicine.db.find(fake.session)).single;
    expect(row.stock, 11);
    expect(row.nextPurchaseOn, DateTime.utc(2027, 1, 14), reason: "the newest order decides");
    expect(await MedicinePurchase.db.count(fake.session), 2);

    await repository.undoPurchases(recorded);
    row = (await Medicine.db.find(fake.session)).single;
    expect(row.stock, 1);
    expect(row.nextPurchaseOn, isNull);
    expect(await MedicinePurchase.db.count(fake.session), 0);
  });

  test("a change is counted from the stored row, not from the screen's older copy", () async {
    final fake = await FakeHousehold.create();
    final container = fake.container();
    final repository = container.read(medicineRepositoryProvider.notifier);
    container.listen(medicineRepositoryProvider, (_, _) {});

    final shown = await repository.save(
      Medicine(name: "Sensory", kind: MedicineKind.diabetes, stock: 5, createdAt: clock.now().toUtc()),
    );
    // Two quick taps on "used", both with the row as it was drawn.
    await repository.recordUsage(shown, day: DateTime(2026, 12, 6));
    await repository.recordUsage(shown, day: DateTime(2026, 12, 6));
    expect((await Medicine.db.find(fake.session)).single.stock, 3);
    await repository.recordPurchase(shown, purchasedOn: DateTime(2026, 12, 6), coverageDays: 30, units: 6);
    expect((await Medicine.db.find(fake.session)).single.stock, 9);
  });

  test("an older order line does not bring the next purchase forward, one typed by hand does", () async {
    final fake = await FakeHousehold.create();
    final container = fake.container();
    final repository = container.read(medicineRepositoryProvider.notifier);
    container.listen(medicineRepositoryProvider, (_, _) {});

    final sensors = await repository.save(
      Medicine(name: "Sensory", kind: MedicineKind.diabetes, createdAt: clock.now().toUtc()),
    );
    await repository.recordPurchase(sensors, purchasedOn: DateTime(2026, 12, 10), coverageDays: 35);
    final old = await repository.recordPurchase(
      sensors,
      purchasedOn: DateTime(2026, 11, 12),
      coverageDays: 35,
      externalRef: "diabetyk24:1:s",
    );
    expect(old.after.nextPurchaseOn, DateTime.utc(2027, 1, 14));
    final corrected = await repository.recordPurchase(sensors, purchasedOn: DateTime(2026, 12, 10), coverageDays: 30);
    expect(corrected.after.nextPurchaseOn, DateTime.utc(2027, 1, 9));
  });
}
