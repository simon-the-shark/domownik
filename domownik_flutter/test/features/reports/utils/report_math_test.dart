import "package:domownik/features/reports/utils/report_math.dart";
import "package:domownik/models/person_slot.dart";
import "package:domownik_client/domownik_client.dart";
import "package:flutter_test/flutter_test.dart";

void main() {
  final a = UuidValue.fromString("01900000-0000-7000-8000-0000000000a1");
  final b = UuidValue.fromString("01900000-0000-7000-8000-0000000000b1");
  PersonSlot? slotOf(UuidValue? id) => id == a ? PersonSlot.a : (id == b ? PersonSlot.b : null);

  Expense expense(
    int amount,
    SplitKind split, {
    UuidValue? payer,
    String? store,
    ExpenseCategory? category,
    int others = 0,
  }) => Expense(
    title: "x",
    store: store,
    amount: amount,
    currency: "PLN",
    category: category ?? ExpenseCategory.groceries,
    spentOn: DateTime.utc(2026, 11, 5),
    payerId: payer,
    split: split,
    shareA: split == SplitKind.onlyB ? 0 : amount - others,
    shareB: split == SplitKind.onlyB ? amount - others : 0,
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
      isHidden: (_) => false,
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

  test("what was paid for someone else is left out", () {
    final spending = spendingOf(
      expenses: [
        expense(10000, SplitKind.household, payer: a, store: "Biedronka", others: 2000),
        expense(5000, SplitKind.custom, payer: a, store: "Kwiaciarnia", category: ExpenseCategory.gifts, others: 5000),
        expense(3000, SplitKind.onlyB, payer: b, others: 500),
      ],
      previous: [expense(12000, SplitKind.household, payer: a, others: 12000)],
      slotOf: slotOf,
      isHidden: (_) => false,
    );
    expect((spending.total, spending.shared, spending.personalB), (10500, 8000, 2500));
    expect(spending.categories, [(category: ExpenseCategory.groceries, amount: 10500, previous: 0)]);
    expect(spending.stores, [(store: "Biedronka", amount: 8000, count: 1)]);
  });

  test("a store is one however it was typed; someone else's personal shopping counts, its store does not show", () {
    final spending = spendingOf(
      expenses: [
        expense(1000, SplitKind.household, payer: a, store: "Biedronka"),
        expense(500, SplitKind.household, payer: b, store: "biedronka "),
        expense(90000, SplitKind.onlyB, payer: b, store: "Jubiler", category: ExpenseCategory.gifts),
      ],
      previous: const [],
      slotOf: slotOf,
      isHidden: (expense) => expense.payerId == b && expense.split == SplitKind.onlyB,
    );
    expect(spending.stores, [(store: "Biedronka", amount: 1500, count: 2)]);
    expect((spending.total, spending.personalB), (91500, 90000));
    expect(spending.categories.first, (category: ExpenseCategory.gifts, amount: 90000, previous: 0));
  });
}
