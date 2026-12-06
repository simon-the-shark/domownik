import "package:domownik/features/reports/utils/report_math.dart";
import "package:domownik/models/person_slot.dart";
import "package:domownik_client/domownik_client.dart";
import "package:flutter_test/flutter_test.dart";

void main() {
  final a = UuidValue.fromString("01900000-0000-7000-8000-0000000000a1");
  final b = UuidValue.fromString("01900000-0000-7000-8000-0000000000b1");
  PersonSlot? slotOf(UuidValue? id) => id == a ? PersonSlot.a : (id == b ? PersonSlot.b : null);

  Expense expense(int amount, SplitKind split, {UuidValue? payer, String? store, ExpenseCategory? category}) => Expense(
    title: "x",
    store: store,
    amount: amount,
    currency: "PLN",
    category: category ?? ExpenseCategory.groceries,
    spentOn: DateTime.utc(2026, 11, 5),
    payerId: payer,
    split: split,
    shareA: 0,
    shareB: 0,
    createdAt: DateTime.utc(2026),
  );

  test("splits the month into shared, personal and joint; compares categories with last month", () {
    final spending = spendingOf(
      expenses: [
        expense(10000, SplitKind.household, payer: a, store: "Biedronka"),
        expense(5000, SplitKind.household, payer: b, store: "Biedronka"),
        expense(2000, SplitKind.onlyA, payer: a, store: "Rossmann", category: ExpenseCategory.cosmetics),
        expense(3000, SplitKind.onlyB, payer: a, category: ExpenseCategory.clothes),
        expense(40000, SplitKind.household, category: ExpenseCategory.bills),
      ],
      previous: [
        expense(12000, SplitKind.household, payer: a),
        expense(1000, SplitKind.household, payer: a, category: ExpenseCategory.travel),
      ],
      slotOf: slotOf,
    );
    expect(spending.total, 60000);
    expect(spending.shared, 15000);
    expect(spending.joint, 40000);
    expect(spending.personalA, 2000);
    expect(spending.personalB, 3000);
    expect(spending.categories.first.category, ExpenseCategory.bills);
    final groceries = spending.categories.firstWhere((c) => c.category == ExpenseCategory.groceries);
    expect((groceries.amount, groceries.previous), (15000, 12000));
    final travel = spending.categories.firstWhere((c) => c.category == ExpenseCategory.travel);
    expect((travel.amount, travel.previous), (0, 1000));
    expect(spending.stores.first, (store: "Biedronka", amount: 15000, count: 2));
  });
}
