import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";

Expense _expense(String title, int amount, ExpenseCategory category) => Expense(
  title: title,
  amount: amount,
  currency: "PLN",
  category: category,
  spentOn: DateTime.utc(2026, 12, 2),
  split: SplitKind.household,
  shareA: amount ~/ 2,
  shareB: amount - amount ~/ 2,
  createdAt: DateTime.utc(2026, 12, 2),
);

/// Fake content for the loading skeleton of the expense list.
final expensesScreenFixture = [
  _expense("Biedronka", 8647, ExpenseCategory.groceries),
  _expense("Rossmann", 4520, ExpenseCategory.cosmetics),
  _expense("Paliwo", 25000, ExpenseCategory.transport),
].lock;

/// Fake content for the loading skeleton of the recurring charges.
final recurringChargesFixture = [
  for (final (title, amount) in [("Czynsz", 250000), ("Internet", 6000)])
    RecurringCharge(
      title: title,
      amount: amount,
      dayOfMonth: 10,
      category: ExpenseCategory.bills,
      split: SplitKind.household,
      variable: false,
      active: true,
      createdAt: DateTime.utc(2026),
    ),
];
