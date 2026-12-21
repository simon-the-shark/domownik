import "package:domownik/features/expenses/utils/entered_split.dart";
import "package:domownik/models/person_slot.dart";
import "package:domownik/utils/expense_split.dart";
import "package:domownik_client/domownik_client.dart";
import "package:flutter_test/flutter_test.dart";

Expense _expense({
  required int amount,
  required Shares shares,
  SplitKind split = SplitKind.custom,
  int? originalAmount,
}) => Expense(
  title: "x",
  amount: amount,
  originalAmount: originalAmount,
  currency: originalAmount == null ? "PLN" : "EUR",
  category: ExpenseCategory.groceries,
  spentOn: DateTime.utc(2026, 12, 5),
  split: split,
  shareA: shares.a,
  shareB: shares.b,
  createdAt: DateTime.utc(2026, 12, 5),
);

void main() {
  test("typed amounts: an empty one is the rest, both may leave a part for someone else", () {
    expect(typedShares(amount: 10000, a: 3333, b: null), (a: 3333, b: 6667));
    expect(typedShares(amount: 10000, a: null, b: 0), (a: 10000, b: 0));
    expect(typedShares(amount: 10000, a: 3000, b: 5000), (a: 3000, b: 5000));
    expect(typedShares(amount: 10000, a: null, b: null), isNull);
    expect(typedShares(amount: 10000, a: 10001, b: null), isNull);
    expect(typedShares(amount: 10000, a: 6000, b: 4001), isNull);
  });

  test("shares in another currency keep their sum to the grosz", () {
    for (final (from, to) in [(1000, 4251), (999, 4247), (100000, 1103), (3, 13)]) {
      for (var a = 0; a <= from; a += 1 + from ~/ 97) {
        final all = scaleShares((a: a, b: from - a), from: from, to: to);
        expect(all.a + all.b, to);
        final part = scaleShares((a: a, b: (from - a) ~/ 2), from: from, to: to);
        expect(part.b, greaterThanOrEqualTo(0));
        expect(part.a + part.b, lessThanOrEqualTo(to));
      }
    }
  });

  test("a saved percent split comes back as percent, whoever paid", () {
    for (final payer in [...PersonSlot.values, null]) {
      for (var ratio = 0; ratio <= 10000; ratio += 500) {
        for (final amount in [1, 99, 1001, 12347]) {
          final shares = splitAmount(amount: amount, split: SplitKind.custom, ratioA: ratio, payer: payer);
          final entered = enteredSplitOf(_expense(amount: amount + 500, shares: shares), defaultRatioA: 5000);
          expect(entered.shares, isNull, reason: "$amount at $ratio, $payer");
          expect(splitAmount(amount: amount, split: SplitKind.custom, ratioA: entered.ratioA, payer: payer), shares);
          expect(entered.others, 500);
        }
      }
    }
  });

  test("typed amounts come back as amounts, in the currency they were typed in", () {
    final zloty = enteredSplitOf(_expense(amount: 10000, shares: (a: 3100, b: 5000)), defaultRatioA: 5000);
    expect((zloty.shares, zloty.others), ((a: 3100, b: 5000), 1900));

    // 10,00 EUR at 4,2512: 3,10 for A, 5,00 for B, the rest for someone else.
    final saved = scaleShares((a: 310, b: 500), from: 1000, to: 4251);
    final euro = enteredSplitOf(_expense(amount: 4251, originalAmount: 1000, shares: saved), defaultRatioA: 5000);
    expect((euro.shares, euro.others), ((a: 310, b: 500), 190));
  });

  test("an expense only for someone else has the household ratio to start from", () {
    final entered = enteredSplitOf(
      _expense(amount: 2000, shares: (a: 0, b: 0), split: SplitKind.household),
      defaultRatioA: 6000,
    );
    expect((entered.shares, entered.ratioA, entered.others), (null, 6000, 2000));
  });
}
