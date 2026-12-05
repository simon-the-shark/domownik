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
    expect(booked.expense.recurringChargeId, charge.id);
    expect(await Expense.db.count(fake.session), 1);

    await writer.undoCharge(booked);
    expect((await RecurringCharge.db.find(fake.session)).single.lastCreatedMonth, isNull);
    expect(await Expense.db.count(fake.session), 0);
  });
}
