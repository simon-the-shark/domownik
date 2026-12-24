import "package:domownik/features/expenses/utils/reratio.dart";
import "package:domownik/models/person_slot.dart";
import "package:domownik/utils/expense_split.dart";
import "package:domownik_client/domownik_client.dart";
import "package:flutter_test/flutter_test.dart";

Expense _expense(int amount, SplitKind split, Shares shares) => Expense(
  title: "Zakupy",
  amount: amount,
  currency: "PLN",
  category: ExpenseCategory.groceries,
  spentOn: DateTime.utc(2026, 12, 3),
  split: split,
  shareA: shares.a,
  shareB: shares.b,
  createdAt: DateTime.utc(2026, 12, 3),
);

ExpenseItem _item(int amount, SplitKind split, Shares shares) => ExpenseItem(
  expenseId: const Uuid().v7obj(),
  name: "Pozycja",
  amount: amount,
  discount: 0,
  split: split,
  shareA: shares.a,
  shareB: shares.b,
  position: 0,
);

void main() {
  test("a shared expense goes by the new ratio, the odd grosz to whoever paid", () {
    final expense = _expense(1001, SplitKind.household, (a: 600, b: 401));
    final after = withHouseholdRatio(expense, const [], from: 6000, to: 5000, payer: PersonSlot.b)!.expense;
    expect((after.shareA, after.shareB), (500, 501));
  });

  test("a part for someone else stays outside the shares", () {
    final expense = _expense(12000, SplitKind.household, (a: 6000, b: 4000));
    final after = withHouseholdRatio(expense, const [], from: 6000, to: 5000, payer: null)!.expense;
    expect((after.shareA, after.shareB, after.others), (5000, 5000, 2000));
  });

  test("what somebody split another way stays", () {
    for (final expense in [
      _expense(1000, SplitKind.onlyA, (a: 1000, b: 0)),
      _expense(1000, SplitKind.custom, (a: 600, b: 400)),
      // Shared, but by a category's exception of that time.
      _expense(1000, SplitKind.household, (a: 500, b: 500)),
    ]) {
      expect(withHouseholdRatio(expense, const [], from: 6000, to: 7000, payer: PersonSlot.a), isNull);
    }
  });

  test("a receipt split by lines: the shared lines and the rest change, one person's line does not", () {
    final items = [
      _item(1000, SplitKind.household, (a: 600, b: 400)),
      _item(500, SplitKind.onlyB, (a: 0, b: 500)),
      _item(300, othersLine, (a: 0, b: 0)),
    ];
    // 1000 shared, 500 for B, 300 for someone else and 2000 not listed.
    final expense = _expense(3800, SplitKind.items, (a: 1800, b: 1700));
    final after = withHouseholdRatio(expense, items, from: 6000, to: 5000, payer: PersonSlot.a)!;

    expect((after.expense.shareA, after.expense.shareB), (1500, 2000));
    expect([for (final item in after.items) (item.shareA, item.shareB)], [(500, 500), (0, 500), (0, 0)]);
  });
}
