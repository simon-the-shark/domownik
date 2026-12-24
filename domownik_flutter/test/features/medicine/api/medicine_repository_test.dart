import "package:clock/clock.dart";
import "package:domownik/features/medicine/api/medicine_repository.dart";
import "package:domownik/providers/sync_session_provider.dart";
import "package:domownik/utils/medicine_stock.dart";
import "package:domownik_client/domownik_client.dart" hide MedicineRepository;
import "package:flutter_test/flutter_test.dart";
import "package:serverpod_database/serverpod_database.dart" show DatabaseSession;
import "package:serverpod_offline_sync_client/serverpod_offline_sync_client.dart" show OfflineSyncDatabaseSession;

import "../../../testing/create_container.dart";
import "../../../testing/fake_household.dart";
import "../../../testing/local_session.dart";
import "../../../testing/sync_phones.dart";

/// The cabinet as the screens show it.
Future<List<Medicine>> _shown(DatabaseSession session) async =>
    withCurrentStock(session, await Medicine.db.find(session));

void main() {
  test("a purchase sets the next one; undo and delete with restore keep the history straight", () async {
    final fake = await FakeHousehold.create();
    final container = fake.container();
    final repository = container.read(medicineRepositoryProvider.notifier);
    container.listen(medicineRepositoryProvider, (_, _) {});

    await repository.save(Medicine(name: "Sensory", kind: MedicineKind.diabetes, createdAt: clock.now().toUtc()));
    final sensors = (await _shown(fake.session)).single;

    final recorded = await repository.recordPurchase(
      sensors,
      purchasedOn: DateTime(2026, 12, 5),
      coverageDays: 90,
      quantity: "3 sztuki",
    );
    var row = (await _shown(fake.session)).single;
    expect(row.nextPurchaseOn, DateTime.utc(2027, 3, 5));
    expect(row.quantity, "3 sztuki");
    expect(recorded!.purchase.coverageDays, 90);

    await repository.undoPurchase(recorded);
    row = (await _shown(fake.session)).single;
    expect(row.nextPurchaseOn, isNull);
    expect(await MedicinePurchase.db.count(fake.session), 0);

    await repository.recordPurchase(
      row,
      purchasedOn: DateTime(2026, 12, 5),
      coverageDays: 30,
      externalRef: "diabetyk24:1000000002:sensor",
    );
    expect((await MedicinePurchase.db.find(fake.session)).single.externalRef, "diabetyk24:1000000002:sensor");
    row = (await _shown(fake.session)).single;
    final history = await repository.delete(row);
    expect(history.purchases, hasLength(1));
    expect(await Medicine.db.count(fake.session), 0);

    await repository.restore(history);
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
    var row = (await _shown(fake.session)).single;
    await repository.recordPurchase(row, purchasedOn: DateTime(2026, 12, 5), coverageDays: 90, units: 6);
    row = (await _shown(fake.session)).single;
    expect(row.stock, 7);
    expect((await MedicinePurchase.db.find(fake.session)).single.units, 6);

    final used = await repository.recordUsage(row, day: DateTime(2026, 12, 6));
    row = (await _shown(fake.session)).single;
    expect(row.stock, 6);
    expect(row.inUseSince, DateTime.utc(2026, 12, 6));
    expect(used.usage.usedOn, DateTime.utc(2026, 12, 6));

    await repository.undoUsage(used);
    row = (await _shown(fake.session)).single;
    expect(row.stock, 7);
    expect(row.inUseSince, isNull);
    expect(await MedicineUsage.db.count(fake.session), 0);

    await repository.recordUsage(row, day: DateTime(2026, 12, 6));
    row = (await _shown(fake.session)).single;
    final history = await repository.delete(row);
    expect(history.usages, hasLength(1));
    expect(await MedicineUsage.db.count(fake.session), 0);
    await repository.restore(history);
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

    await repository.undoPurchase(bought!);
    final row = (await _shown(fake.session)).single;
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
    var row = (await _shown(fake.session)).single;
    expect(row.stock, 4);
    expect(row.quantity, "5 × 3 ml");
    expect(row.inUseSince, isNull);

    await repository.undoUsage(used);
    row = (await _shown(fake.session)).single;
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
    final row = (await _shown(fake.session)).single;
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
    var row = (await _shown(fake.session)).single;
    expect(row.stock, 11);
    expect(row.nextPurchaseOn, DateTime.utc(2027, 1, 14), reason: "the newest order decides");
    expect(await MedicinePurchase.db.count(fake.session), 2);

    await repository.undoPurchases(recorded);
    row = (await _shown(fake.session)).single;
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
    expect((await _shown(fake.session)).single.stock, 3);
    await repository.recordPurchase(shown, purchasedOn: DateTime(2026, 12, 6), coverageDays: 30, units: 6);
    expect((await _shown(fake.session)).single.stock, 9);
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
    expect(old!.after.nextPurchaseOn, DateTime.utc(2027, 1, 14));
    final corrected = await repository.recordPurchase(sensors, purchasedOn: DateTime(2026, 12, 10), coverageDays: 30);
    expect(corrected!.after.nextPurchaseOn, DateTime.utc(2027, 1, 9));
  });

  test("a forgotten older purchase typed in later leaves the next one where the newer purchase put it", () async {
    final fake = await FakeHousehold.create();
    final repository = fake.container().read(medicineRepositoryProvider.notifier);
    final sensors = await repository.save(
      Medicine(name: "Sensory", kind: MedicineKind.diabetes, createdAt: clock.now().toUtc()),
    );
    await repository.recordPurchase(sensors, purchasedOn: DateTime(2026, 12), coverageDays: 30);

    final forgotten = await repository.recordPurchase(sensors, purchasedOn: DateTime(2026, 11), coverageDays: 30);

    expect(forgotten!.after.nextPurchaseOn, DateTime.utc(2026, 12, 31));
  });

  test("a purchase clears the day it was allowed from, undo brings it back; a later day stays", () async {
    final fake = await FakeHousehold.create();
    final repository = fake.container().read(medicineRepositoryProvider.notifier);
    final sensors = await repository.save(
      Medicine(
        name: "Sensory",
        kind: MedicineKind.diabetes,
        earliestPurchaseOn: DateTime.utc(2026, 12, 3),
        createdAt: clock.now().toUtc(),
      ),
    );
    Future<Medicine> stored() async => (await _shown(fake.session)).single;

    final bought = await repository.recordPurchase(sensors, purchasedOn: DateTime(2026, 12, 5), coverageDays: 90);
    expect((await stored()).earliestPurchaseOn, isNull);
    await repository.undoPurchase(bought!);
    expect((await stored()).earliestPurchaseOn, DateTime.utc(2026, 12, 3));

    await repository.recordPurchase(sensors, purchasedOn: DateTime(2026, 11, 20), coverageDays: 90);
    expect((await stored()).earliestPurchaseOn, DateTime.utc(2026, 12, 3));
  });

  test("a purchase or a use recorded by mistake is deleted with what it changed, and can be put back", () async {
    final fake = await FakeHousehold.create();
    final repository = fake.container().read(medicineRepositoryProvider.notifier);
    final sensors = await repository.save(
      Medicine(name: "Sensory", kind: MedicineKind.diabetes, stock: 1, wearDays: 14, createdAt: clock.now().toUtc()),
    );
    Future<(int?, DateTime?, DateTime?)> stored() async {
      final row = (await _shown(fake.session)).single;
      return (row.stock, row.nextPurchaseOn, row.inUseSince);
    }

    await repository.recordPurchase(sensors, purchasedOn: DateTime(2026, 10), coverageDays: 60, units: 4);
    final mistake = await repository.recordPurchase(
      sensors,
      purchasedOn: DateTime(2026, 12, 5),
      coverageDays: 90,
      units: 6,
    );
    await repository.recordUsage(sensors, day: DateTime(2026, 12, 6));
    final used = await repository.recordUsage(sensors, day: DateTime(2026, 12, 20));
    final all = (9, DateTime.utc(2027, 3, 5), DateTime.utc(2026, 12, 20));
    expect(await stored(), all);

    final deleted = await repository.deletePurchase(mistake!.purchase);
    expect(await stored(), (3, DateTime.utc(2026, 11, 30), DateTime.utc(2026, 12, 20)));
    expect(await MedicinePurchase.db.count(fake.session), 1);
    expect(await repository.deletePurchase(mistake.purchase), isNull, reason: "a second tap");
    await repository.undoDeletePurchase(deleted!);
    expect(await stored(), all);

    final unused = await repository.deleteUsage(used.usage);
    expect(await stored(), (10, DateTime.utc(2027, 3, 5), DateTime.utc(2026, 12, 6)));
    await repository.undoDeleteUsage(unused!);
    expect(await stored(), all);
    expect(await MedicineUsage.db.count(fake.session), 2);
  });

  test("an order line recorded on both phones while offline is one purchase after the sync", () async {
    const ref = "diabetyk24:1:s";
    final line = (externalRef: ref, purchasedOn: DateTime(2026, 12, 10), units: 5, coverageDays: 35);
    final mine = await FakeHousehold.create();
    final hers = await createLocalSession(mine.userId);
    final here = mine.container().read(medicineRepositoryProvider.notifier);
    final sensors = await here.save(
      Medicine(name: "Sensory", kind: MedicineKind.diabetes, stock: 1, createdAt: clock.now().toUtc()),
    );
    await syncPhones(mine.session, hers);
    final there = createContainer(
      overrides: [
        ...mine.overrides.where((override) => override != mine.overrides.last),
        syncSessionProvider.overrideWith((ref) => Future.syncValue(hers)),
      ],
    ).read(medicineRepositoryProvider.notifier);
    Future<void> expectBoth({required int purchases, required int stock}) async {
      await syncPhones(mine.session, hers);
      for (final phone in [mine.session, hers]) {
        expect(await MedicinePurchase.db.count(phone), purchases);
        expect((await _shown(phone)).single.stock, stock);
      }
    }

    Future<RecordedPurchase?> recordThere() => there.recordPurchase(
      sensors,
      purchasedOn: line.purchasedOn,
      coverageDays: line.coverageDays,
      units: line.units,
      externalRef: ref,
    );

    final recorded = await here.recordPurchases([(medicineId: sensors.id!, purchase: line)]);
    expect(await recordThere(), isNotNull);
    await expectBoth(purchases: 1, stock: 6);

    // The proposal was still on her screen when the purchase arrived.
    expect(await recordThere(), isNull);
    expect((await there.recordPurchases([(medicineId: sensors.id!, purchase: line)])).purchases, isEmpty);
    await expectBoth(purchases: 1, stock: 6);

    // Taken back, the line can be recorded again, under the same id.
    await here.undoPurchases(recorded);
    await expectBoth(purchases: 0, stock: 1);
    expect(await recordThere(), isNotNull);
    await expectBoth(purchases: 1, stock: 6);
  });

  /// The phones of Szymon and Ola sharing one household, each with its own repository.
  Future<({FakeHousehold mine, OfflineSyncDatabaseSession hers, MedicineRepository here, MedicineRepository there})>
  twoPhones() async {
    final mine = await FakeHousehold.create();
    final hers = await createLocalSession(mine.userId);
    final there = createContainer(
      overrides: [
        ...mine.overrides.where((override) => override != mine.overrides.last),
        syncSessionProvider.overrideWith((ref) => Future.syncValue(hers)),
      ],
    ).read(medicineRepositoryProvider.notifier);
    return (mine: mine, hers: hers, here: mine.container().read(medicineRepositoryProvider.notifier), there: there);
  }

  test("two phones offline at once: every piece used, bought and counted is there after the sync", () async {
    final (:mine, :hers, :here, :there) = await twoPhones();
    final sensors = await here.save(
      Medicine(name: "Sensory", kind: MedicineKind.diabetes, stock: 5, createdAt: clock.now().toUtc()),
    );
    Future<void> expectBoth(int stock) async {
      await syncPhones(mine.session, hers);
      for (final phone in [mine.session, hers]) {
        expect((await _shown(phone)).single.stock, stock);
      }
    }

    await expectBoth(5);
    final day = DateTime(2026, 12, 6);
    await here.recordUsage(sensors, day: day);
    await there.recordUsage(sensors, day: day);
    await there.recordPurchase(sensors, purchasedOn: day, coverageDays: 30, units: 3);
    await expectBoth(6);

    // One counts by hand; the other's use before that is in the count, one after it is not.
    await there.recordUsage(sensors, day: day);
    final opened = (await _shown(mine.session)).single;
    await here.save(opened.copyWith(stock: 2), before: opened);
    await expectBoth(2);
    await there.recordUsage(sensors, day: day);
    await expectBoth(1);
  });

  test("saving the form without touching the stock is no count", () async {
    final fake = await FakeHousehold.create();
    final repository = fake.container().read(medicineRepositoryProvider.notifier);
    final sensors = await repository.save(
      Medicine(name: "Sensory", kind: MedicineKind.diabetes, stock: 5, createdAt: clock.now().toUtc()),
    );
    await repository.recordUsage(sensors, day: DateTime(2026, 12, 6));
    final opened = (await _shown(fake.session)).single;
    expect(opened.stock, 4);

    await repository.save(opened.copyWith(name: "Libre 3"), before: opened);

    final stored = (await Medicine.db.find(fake.session)).single;
    expect((stored.name, stored.stock), ("Libre 3", 5));
    expect((await _shown(fake.session)).single.stock, 4);
  });

  test("a number from before the times were kept stays right, also when an old row is deleted", () async {
    final fake = await FakeHousehold.create();
    final session = fake.session;
    final repository = fake.container().read(medicineRepositoryProvider.notifier);
    final sensors = await Medicine.db.insertRow(
      session,
      Medicine(name: "Sensory", kind: MedicineKind.diabetes, stock: 4, createdAt: DateTime.utc(2026)),
    );
    final day = DateTime.utc(2026, 12, 5);
    final bought = await MedicinePurchase.db.insertRow(
      session,
      MedicinePurchase(medicineId: sensors.id!, purchasedOn: day, coverageDays: 30, units: 3),
    );
    final used = await MedicineUsage.db.insertRow(session, MedicineUsage(medicineId: sensors.id!, usedOn: day));
    Future<int?> stock() async => (await _shown(session)).single.stock;
    expect(await stock(), 4);

    await repository.recordUsage(sensors, day: DateTime(2026, 12, 6));
    expect(await stock(), 3);
    final unused = await repository.deleteUsage(used);
    expect(await stock(), 4);
    await repository.undoDeleteUsage(unused!);
    expect(await stock(), 3);
    await repository.deletePurchase(bought);
    expect(await stock(), 0);
  });
}
