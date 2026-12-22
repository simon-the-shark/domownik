import "package:domownik/models/person_slot.dart";
import "package:domownik/utils/expense_currency.dart";
import "package:domownik/utils/expense_split.dart";
import "package:domownik/utils/money.dart";
import "package:domownik_client/domownik_client.dart";
import "package:flutter_test/flutter_test.dart";

final _a = UuidValue.fromString("0193a7d0-0000-7000-8000-00000000000a");
final _b = UuidValue.fromString("0193a7d0-0000-7000-8000-00000000000b");

PersonSlot? _slotOf(UuidValue? id) => id == _a ? PersonSlot.a : (id == _b ? PersonSlot.b : null);

Expense _expense(int amount, {String currency = "PLN", int? originalAmount, UuidValue? payer, int? shareA}) => Expense(
  title: "x",
  amount: amount,
  originalAmount: originalAmount,
  currency: currency,
  category: ExpenseCategory.groceries,
  spentOn: DateTime.utc(2026, 12, 5),
  payerId: payer,
  split: SplitKind.household,
  shareA: shareA ?? amount ~/ 2,
  shareB: amount - (shareA ?? amount ~/ 2),
  createdAt: DateTime.utc(2026, 12, 5),
);

void main() {
  test("a foreign expense is in złoty when converted, in its currency when kept", () {
    expect(_expense(1000).amountCurrency, "PLN");
    expect(_expense(4251, currency: "EUR", originalAmount: 1000).amountCurrency, "PLN");
    expect(_expense(1000, currency: "EUR").amountCurrency, "EUR");
    expect(_expense(1000, currency: "EUR").inZloty, isFalse);
  });

  test("balances and totals of kept expenses per currency, apart from złoty", () {
    final expenses = [
      _expense(10000, payer: _a),
      _expense(4251, currency: "EUR", originalAmount: 1000, payer: _a),
      _expense(6000, currency: "EUR", payer: _a),
      _expense(2000, currency: "EUR", payer: _b),
      _expense(500, currency: "CZK", payer: _b, shareA: 250),
      _expense(400, currency: "CZK", payer: _a, shareA: 200),
    ];
    expect(zlotyExpenses(expenses).length, 2);
    // A paid 60 € (B owes 30), B paid 20 € (A owes 10): B gives A 20 €. CZK: B owes 2, A owes 2.5 → A gives 0.5.
    expect(foreignBalancesA(expenses, _slotOf), {"EUR": 2000, "CZK": -50});
    expect(foreignTotals(expenses), {"EUR": 8000, "CZK": 900});
    expect(foreignBalancesA([_expense(1000, currency: "EUR", payer: _a, shareA: 1000)], _slotOf), isEmpty);
  });

  test("the joint account is summed per currency, a converted expense in złoty", () {
    final expenses = [
      _expense(10000),
      _expense(4251, currency: "EUR", originalAmount: 1000),
      _expense(6000, currency: "EUR"),
      _expense(2000, currency: "EUR", payer: _b),
    ];
    expect(jointTotals(expenses), {"PLN": 14251, "EUR": 6000});
    expect(jointTotals([_expense(500, currency: "EUR")]), {"EUR": 500});
    expect(jointTotals([_expense(500, payer: _a)]), isEmpty);
  });

  test("money in a foreign currency is formatted with its code", () {
    expect(formatMoney(4550, currency: "EUR"), "45,50 EUR");
    expect(formatMoney(4550), "45,50 zł");
  });

  test("the part for someone else is not counted as spent by the household", () {
    Expense partOf(int amount, {required int a, required int b, String currency = "PLN"}) =>
        _expense(amount, currency: currency).copyWith(shareA: a, shareB: b);
    expect((partOf(10000, a: 3000, b: 5000).ours, partOf(10000, a: 3000, b: 5000).others), (8000, 2000));
    expect(jointTotals([partOf(10000, a: 3000, b: 5000)]), {"PLN": 8000});
    expect(foreignTotals([partOf(5000, a: 1000, b: 1000, currency: "EUR")]), {"EUR": 2000});
  });
}
