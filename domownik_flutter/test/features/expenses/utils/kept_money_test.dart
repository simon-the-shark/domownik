import "package:domownik/features/expenses/utils/kept_money.dart";
import "package:domownik_client/domownik_client.dart";
import "package:flutter_test/flutter_test.dart";

void main() {
  Expense expense(SplitKind split, int a, int b) => Expense(
    title: "x",
    amount: a + b,
    currency: "PLN",
    category: ExpenseCategory.groceries,
    spentOn: DateTime.utc(2026, 11, 5),
    split: split,
    shareA: a,
    shareB: b,
    createdAt: DateTime.utc(2026),
  );
  ExpenseItem item(SplitKind split, int a, int b) => ExpenseItem(
    expenseId: UuidValue.fromString("01900000-0000-7000-8000-000000000001"),
    name: "x",
    amount: a + b,
    discount: 0,
    split: split,
    shareA: a,
    shareB: b,
    position: 0,
  );

  test("the ratio an expense was saved with", () {
    expect(savedRatioA(expense(SplitKind.household, 5000, 5000), const [], current: 6000), 5000);
    // 3 gr split 60/40 looks like 65/35: the ratio of today is the likely one.
    expect(savedRatioA(expense(SplitKind.household, 2, 1), const [], current: 6000), 6000);
    expect(savedRatioA(expense(SplitKind.onlyA, 1000, 0), const [], current: 6000), 6000);
  });

  test("the ratio of receipt lines comes from the shared ones and the rest of the receipt", () {
    final lines = [item(SplitKind.onlyB, 0, 3000), item(SplitKind.household, 500, 500)];
    expect(savedRatioA(expense(SplitKind.items, 4500, 7500), lines, current: 6000), 5000);
    expect(savedRatioA(expense(SplitKind.items, 0, 3000), [lines.first], current: 6000), 6000);
  });
}
