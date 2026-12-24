import "package:domownik/features/expenses/api/expenses_writer.dart";
import "package:domownik/providers/auth_provider.dart";
import "package:domownik/providers/sync_session_provider.dart";
import "package:domownik/utils/dates.dart";
import "package:domownik/utils/month_key.dart";
import "package:domownik_client/domownik_client.dart";
import "package:flutter_test/flutter_test.dart";
import "package:serverpod_offline_sync_client/serverpod_offline_sync_client.dart" show OfflineSyncDatabaseSession;

import "../../../testing/create_container.dart";
import "../../../testing/fake_household.dart";
import "../../../testing/local_session.dart";
import "../../../testing/sync_phones.dart";

void main() {
  test("booking a recurring charge marks the month; undo takes both back", () async {
    final fake = await FakeHousehold.create();
    final container = fake.container();
    final writer = container.read(expensesWriterProvider.notifier);

    await writer.saveCharge(
      RecurringCharge(
        title: "Czynsz",
        amount: 250000,
        dayOfMonth: 10,
        category: ExpenseCategory.bills,
        split: SplitKind.household,
        variable: false,
        active: true,
        createdAt: DateTime.utc(2026),
      ),
    );
    final charge = (await RecurringCharge.db.find(fake.session)).single;
    final booked = await writer.bookCharge(
      charge,
      Expense(
        title: "Czynsz",
        amount: 250000,
        currency: "PLN",
        category: ExpenseCategory.bills,
        spentOn: DateTime.utc(2026, 12, 10),
        split: SplitKind.household,
        shareA: 125000,
        shareB: 125000,
        createdAt: DateTime.utc(2026),
      ),
    );
    expect((await RecurringCharge.db.find(fake.session)).single.lastCreatedMonth, "2026-12");
    expect(booked!.expense.recurringChargeId, charge.id);
    expect(await writer.bookCharge(charge, booked.expense.copyWith(id: null)), isNull, reason: "a double tap");
    expect(await Expense.db.count(fake.session), 1);

    await writer.undoCharge(booked);
    expect((await RecurringCharge.db.find(fake.session)).single.lastCreatedMonth, isNull);
    expect(await Expense.db.count(fake.session), 0);
  });

  test("a category exception replaces the old one, undo puts it back; schemes save and delete", () async {
    final fake = await FakeHousehold.create();
    final container = fake.container();
    final writer = container.read(expensesWriterProvider.notifier);

    await writer.setCategoryRatio(ExpenseCategory.bills, 5000);
    final before = await writer.setCategoryRatio(ExpenseCategory.bills, 7000);
    expect(before.single.ratioA, 5000);
    expect((await CategoryRatio.db.find(fake.session)).single.ratioA, 7000);

    await writer.restoreCategoryRatio(ExpenseCategory.bills, before);
    expect((await CategoryRatio.db.find(fake.session)).single.ratioA, 5000);
    await writer.setCategoryRatio(ExpenseCategory.bills, null);
    expect(await CategoryRatio.db.count(fake.session), 0);

    await writer.saveScheme(
      SplitScheme(name: "Rossmann", store: "Rossmann", split: SplitKind.onlyB, createdAt: DateTime.utc(2026)),
    );
    final scheme = (await SplitScheme.db.find(fake.session)).single;
    await writer.deleteScheme(scheme);
    expect(await SplitScheme.db.count(fake.session), 0);
    await writer.restoreScheme(scheme);
    expect(await SplitScheme.db.count(fake.session), 1);
  });

  test("receipt lines are saved with the expense, replaced on edit and deleted with it", () async {
    final fake = await FakeHousehold.create();
    final container = fake.container();
    final writer = container.read(expensesWriterProvider.notifier);
    ExpenseItem line(String name, int amount, SplitKind split) => ExpenseItem(
      expenseId: UuidValue.fromString("00000000-0000-0000-0000-000000000000"),
      name: name,
      amount: amount,
      discount: 0,
      split: split,
      shareA: split == SplitKind.onlyA ? amount : 0,
      shareB: split == SplitKind.onlyB ? amount : 0,
      position: 0,
    );

    final expense = await writer.save(
      Expense(
        title: "Rossmann",
        amount: 12000,
        currency: "PLN",
        category: ExpenseCategory.cosmetics,
        spentOn: DateTime.utc(2026, 12, 5),
        split: SplitKind.items,
        shareA: 5400,
        shareB: 6600,
        createdAt: DateTime.utc(2026),
      ),
      items: [line("Krem", 3000, SplitKind.onlyB), line("Golarki", 1500, SplitKind.onlyA)],
    );
    final items = await ExpenseItem.db.find(fake.session, orderBy: (t) => t.position);
    expect(items.map((item) => (item.name, item.position, item.expenseId)), [
      ("Krem", 0, expense.id),
      ("Golarki", 1, expense.id),
    ]);

    await writer.save(expense, items: [line("Krem", 3000, SplitKind.onlyB)]);
    expect(await ExpenseItem.db.count(fake.session), 1);
    await writer.save(expense, items: const []);
    expect(await ExpenseItem.db.count(fake.session), 0);
    await writer.save(expense, items: [line("Krem", 3000, SplitKind.onlyB)]);

    final deleted = await writer.delete(expense);
    expect(deleted.items, hasLength(1));
    expect(await ExpenseItem.db.count(fake.session), 0);
    await writer.restore(expense, deleted);
    expect(await ExpenseItem.db.count(fake.session), 1);
    expect(await Expense.db.count(fake.session), 1);

    // The other phone deleted it first.
    await Expense.db.deleteWhere(fake.session, where: (t) => t.id.equals(expense.id));
    await expectLater(writer.delete(expense), completes);
  });

  test("a charge added on both phones before they sync is one expense, also after an undo", () async {
    final (:mine, :hers) = await _twoPhones();
    await mine.writer.saveCharge(_charge());
    await syncPhones(mine.session, hers.session);
    await syncPhones(mine.session, hers.session);
    final charge = (await RecurringCharge.db.find(hers.session)).single;

    final booked = await mine.writer.bookCharge(charge, _rent(12));
    await hers.writer.bookCharge(charge, _rent(12));
    await syncPhones(mine.session, hers.session);
    await syncPhones(mine.session, hers.session);
    expect((await Expense.db.count(mine.session), await Expense.db.count(hers.session)), (1, 1));

    await mine.writer.undoCharge(booked!);
    await syncPhones(mine.session, hers.session);
    expect(await Expense.db.count(hers.session), 0);
    final free = (await RecurringCharge.db.find(mine.session)).single;
    expect(await mine.writer.bookCharge(free, _rent(12)), isNotNull);
    await syncPhones(mine.session, hers.session);
    await syncPhones(mine.session, hers.session);
    expect((await Expense.db.count(mine.session), await Expense.db.count(hers.session)), (1, 1));
  });

  test("a missed month is skipped or added before the current one; undo offers it again", () async {
    final fake = await FakeHousehold.create();
    final writer = fake.container().read(expensesWriterProvider.notifier);
    Future<RecurringCharge> stored() async => (await RecurringCharge.db.find(fake.session)).single;
    await writer.saveCharge(_charge());

    final skipped = await writer.skipCharge(await stored(), "2026-11");
    expect((await stored()).lastCreatedMonth, "2026-11");
    expect(await writer.skipCharge(await stored(), "2026-11"), isNull);
    await writer.undoSkip(skipped!);
    expect((await stored()).lastCreatedMonth, isNull);

    await writer.bookCharge(await stored(), _rent(12));
    expect(await writer.bookCharge(await stored(), _rent(11)), isNull, reason: "the mark never goes back");
    expect((await stored()).lastCreatedMonth, "2026-12");
  });

  test("a month that has its expense already is only marked, also one from an earlier version", () async {
    final fake = await FakeHousehold.create();
    final writer = fake.container().read(expensesWriterProvider.notifier);
    Future<RecurringCharge> stored() async => (await RecurringCharge.db.find(fake.session)).single;
    await writer.saveCharge(_charge());
    await Expense.db.insertRow(fake.session, _rent(12).copyWith(recurringChargeId: (await stored()).id));

    expect(await writer.bookCharge(await stored(), _rent(12)), isNull);
    expect(await Expense.db.count(fake.session), 1);
    expect((await stored()).lastCreatedMonth, "2026-12", reason: "the card doesn't ask again");
  });

  test("a charge made active again does not ask for the months it was paused", () async {
    final fake = await FakeHousehold.create();
    final writer = fake.container().read(expensesWriterProvider.notifier);
    Future<RecurringCharge> stored() async => (await RecurringCharge.db.find(fake.session)).single;
    await writer.saveCharge(_charge().copyWith(active: false));
    final paused = await stored();
    await writer.saveCharge(paused.copyWith(active: true), before: paused);
    expect((await stored()).lastCreatedMonth, shiftMonth(monthKey(today()), -1));
  });

  test("receipt lines changed on both phones offline don't double", () async {
    final (:mine, :hers) = await _twoPhones();
    final bread = _line("Chleb", 500);
    final saved = await mine.writer.save(_rent(12), items: [bread, _line("Krem", 3000)]);
    await syncPhones(mine.session, hers.session);
    await syncPhones(mine.session, hers.session);
    final ids = {for (final item in await ExpenseItem.db.find(mine.session)) item.id};

    await mine.writer.save(saved, items: [bread, _line("Krem do rąk", 3000)]);
    await hers.writer.save(saved, items: [bread, _line("Krem", 2500)]);
    await syncPhones(mine.session, hers.session);
    await syncPhones(mine.session, hers.session);
    for (final session in [mine.session, hers.session]) {
      expect({for (final item in await ExpenseItem.db.find(session)) item.id}, ids);
    }

    // Null: the lines were not touched.
    await mine.writer.save(saved.copyWith(title: "Zakupy"), before: saved, items: null);
    expect(await ExpenseItem.db.count(mine.session), 2);
  });
}

RecurringCharge _charge() => RecurringCharge(
  title: "Czynsz",
  amount: 250000,
  dayOfMonth: 10,
  category: ExpenseCategory.bills,
  split: SplitKind.household,
  variable: false,
  active: true,
  createdAt: DateTime.utc(2026),
);

Expense _rent(int month) => Expense(
  title: "Czynsz",
  amount: 250000,
  currency: "PLN",
  category: ExpenseCategory.bills,
  spentOn: DateTime.utc(2026, month, 10),
  split: SplitKind.household,
  shareA: 125000,
  shareB: 125000,
  createdAt: DateTime.utc(2026),
);

ExpenseItem _line(String name, int amount) => ExpenseItem(
  expenseId: UuidValue.fromString("00000000-0000-0000-0000-000000000000"),
  name: name,
  amount: amount,
  discount: 0,
  split: SplitKind.onlyA,
  shareA: amount,
  shareB: 0,
  position: 0,
);

typedef _Phone = ({OfflineSyncDatabaseSession session, ExpensesWriter writer});

/// Two phones of one household, already synced.
Future<({_Phone mine, _Phone hers})> _twoPhones() async {
  final fake = await FakeHousehold.create();
  final other = await createLocalSession(fake.userId);
  await syncPhones(fake.session, other);
  await syncPhones(fake.session, other);
  final hers = createContainer(
    overrides: [
      authProvider.overrideWith(() => FakeAuth(fake.userId)),
      syncSessionProvider.overrideWith((ref) => Future.syncValue(other)),
    ],
  );
  return (
    mine: (session: fake.session, writer: fake.container().read(expensesWriterProvider.notifier)),
    hers: (session: other, writer: hers.read(expensesWriterProvider.notifier)),
  );
}
