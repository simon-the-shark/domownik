import "package:domownik/features/expenses/utils/due_charges.dart";
import "package:domownik/features/expenses/utils/store_hints.dart";
import "package:domownik/utils/category_ratio.dart";
import "package:domownik/utils/expense_duplicates.dart";
import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter_test/flutter_test.dart";

Expense _expense(String store, ExpenseCategory category, SplitKind split, {int amount = 1000, int day = 2}) => Expense(
  title: store,
  store: store,
  amount: amount,
  currency: "PLN",
  category: category,
  spentOn: DateTime.utc(2026, 12, day),
  split: split,
  shareA: 0,
  shareB: 0,
  createdAt: DateTime.utc(2026),
);

RecurringCharge _charge(int day, {String? last, bool active = true}) => RecurringCharge(
  title: "Czynsz",
  amount: 100,
  dayOfMonth: day,
  category: ExpenseCategory.bills,
  split: SplitKind.household,
  variable: false,
  active: active,
  lastCreatedMonth: last,
  createdAt: DateTime.utc(2026),
);

void main() {
  test("learns the usual category and split at a store", () {
    final history = [
      _expense("Rossmann", ExpenseCategory.cosmetics, SplitKind.onlyA),
      _expense("rossmann ", ExpenseCategory.cosmetics, SplitKind.onlyA),
      _expense("Rossmann", ExpenseCategory.home, SplitKind.household),
      _expense("Biedronka", ExpenseCategory.groceries, SplitKind.household),
    ].lock;
    expect(storeHint("ROSSMANN", history), (category: ExpenseCategory.cosmetics, split: SplitKind.onlyA));
    expect(storeHint("Lidl", history), isNull);
    expect(knownStores(history), ["Rossmann", "Biedronka"]);
  });

  test("spots a receipt added twice", () {
    final expenses = [
      _expense("Lidl", ExpenseCategory.groceries, SplitKind.household),
      _expense("lidl", ExpenseCategory.groceries, SplitKind.household),
      _expense("Lidl", ExpenseCategory.groceries, SplitKind.household, amount: 999),
    ];
    expect(duplicateCount(expenses), 1);
  });

  test("charges are due from their day until booked for the month", () {
    final today = DateTime(2027, 2, 28);
    final charges = [_charge(31), _charge(10, last: "2027-02"), _charge(5, active: false)].lock;
    expect(chargeDay(charges.first, "2027-02"), DateTime(2027, 2, 28));
    expect(dueCharges(charges, today), [charges.first]);
    expect(dueCharges(charges, DateTime(2027, 2, 27)), isEmpty);
  });

  test("category exceptions and saved schemes", () {
    final exceptions = {ExpenseCategory.bills: 5000}.lock;
    expect(ratioFor(ExpenseCategory.bills, exceptions, 6000), 5000);
    expect(ratioFor(ExpenseCategory.groceries, exceptions, 6000), 6000);

    SplitScheme scheme(String name, String? store, int month) =>
        SplitScheme(name: name, store: store, split: SplitKind.onlyB, createdAt: DateTime.utc(2026, month));
    final schemes = [
      scheme("stary", "Rossmann", 1),
      scheme("nowy", "rossmann ", 6),
      scheme("bez sklepu", null, 7),
    ].lock;
    expect(schemeFor(" ROSSMANN", schemes)?.name, "nowy");
    expect(schemeFor("Biedronka", schemes), isNull);
    expect(schemeFor("", schemes), isNull);
  });

  test("scheme line rules", () {
    final rules = encodeRules([
      (name: "Krem do twarzy ", split: SplitKind.onlyB),
      (name: "Papier", split: SplitKind.household),
      (name: "Golarki", split: SplitKind.onlyA),
    ]);
    expect(rules, "krem do twarzy\tonlyB\ngolarki\tonlyA");
    expect(ruleSplit("KREM DO TWARZY nivea", rules), SplitKind.onlyB);
    expect(ruleSplit("Golarki Gillette", rules), SplitKind.onlyA);
    expect(ruleSplit("Chleb", rules), isNull);
    expect(ruleSplit("Chleb", null), isNull);
    expect(encodeRules([(name: "Papier", split: SplitKind.household)]), isNull);
  });
}
