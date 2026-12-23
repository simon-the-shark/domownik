import "package:domownik/features/expenses/api/expenses_writer.dart";
import "package:domownik_client/domownik_client.dart";
import "package:flutter_test/flutter_test.dart";

import "../../../testing/fake_household.dart";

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
  });
}
