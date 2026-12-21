import "package:domownik/features/expenses/widgets/money_row.dart";
import "package:domownik/i18n/strings.g.dart";
import "package:domownik_client/domownik_client.dart";
import "package:flutter_test/flutter_test.dart";

import "../../../testing/fake_household.dart";

void main() {
  final household = fixtureHouseholdState();
  final labels = t.expenses.row;

  String detail({required SplitKind split, required int a, required int b}) => expenseDetail(
    Expense(
      title: "Lidl",
      amount: 10000,
      currency: "PLN",
      category: ExpenseCategory.groceries,
      spentOn: DateTime.utc(2026, 12, 5),
      split: split,
      shareA: a,
      shareB: b,
      createdAt: DateTime.utc(2026),
    ),
    household,
  );

  test("the detail names the part for someone else and shows the ratio of the rest", () {
    expect(detail(split: SplitKind.household, a: 6000, b: 4000), endsWith(labels.shared(ratio: "60/40")));
    expect(
      detail(split: SplitKind.household, a: 4800, b: 3200),
      endsWith("${labels.shared(ratio: "60/40")} · ${labels.partOthers(amount: "20,00 zł")}"),
    );
    expect(detail(split: SplitKind.custom, a: 0, b: 0), endsWith(labels.onlyOthers));
  });
}
