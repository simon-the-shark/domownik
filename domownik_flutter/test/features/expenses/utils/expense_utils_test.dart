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
    expect(dueCharges(charges, today), [(charge: charges.first, month: "2027-01")]);
    final january = [_charge(31, last: "2027-01"), charges[1], charges[2]].lock;
    expect(dueCharges(january, today), [(charge: january.first, month: "2027-02")]);
    expect(dueCharges(january, DateTime(2027, 2, 27)), isEmpty);
  });

  test("a charge missed on the last day of a month is still offered in the next one", () {
    final rent = _charge(31, last: "2026-11");
    final charges = [rent].lock;
    expect(dueCharges(charges, DateTime(2026, 12, 31)), [(charge: rent, month: "2026-12")]);
    expect(dueCharges(charges, DateTime(2027)), [(charge: rent, month: "2026-12")]);
    // Not older ones: a charge left alone for months does not pile up.
    expect(dueCharges([_charge(5, last: "2026-06")].lock, DateTime(2027)).single.month, "2026-12");
  });

  test("a charge is not offered for months from before it was created", () {
    final charge = _charge(10).copyWith(createdAt: DateTime.utc(2026, 12, 20));
    expect(dueCharges([charge].lock, DateTime(2027, 1, 5)), isEmpty);
    expect(dueCharges([charge].lock, DateTime(2027, 1, 10)).single.month, "2027-01");
  });

  test("a recurring charge added twice for a month is a possible duplicate, one in another currency is not", () {
    final chargeId = UuidValue.fromString("01900000-0000-7000-8000-0000000000c1");
    Expense rent(int id, int month) => _expense("Czynsz", ExpenseCategory.bills, SplitKind.household).copyWith(
      id: UuidValue.fromString("01900000-0000-7000-8000-00000000000$id"),
      spentOn: DateTime.utc(2026, month, 10),
      recurringChargeId: chargeId,
    )..store = null;
    final expenses = [rent(1, 11), rent(2, 12), rent(3, 12)];
    expect(duplicateCount(expenses), 1);
    expect(possibleDuplicates(expenses), expenses.skip(1));

    final lidl = _expense("Lidl", ExpenseCategory.groceries, SplitKind.household);
    expect(duplicateCount([lidl, lidl.copyWith(currency: "EUR")]), 0);
  });

  test("a store where receipts were split their own way is suggested as shared", () {
    final history = [
      for (final split in [SplitKind.custom, SplitKind.items, SplitKind.custom, SplitKind.onlyA])
        _expense("Allegro", ExpenseCategory.home, split),
    ].lock;
    expect(storeHint("Allegro", history)?.split, SplitKind.household);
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
