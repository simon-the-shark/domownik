import "package:domownik/features/expenses/models/expense_draft.dart";
import "package:domownik/features/expenses/utils/expense_shares.dart";
import "package:domownik/models/person_slot.dart";
import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter_test/flutter_test.dart";

void main() {
  final draft = ExpenseDraft(
    day: DateTime(2026, 12, 5),
    currency: "PLN",
    convert: true,
    payerId: null,
    split: SplitKind.household,
    customRatioA: 7000,
    amountsMode: false,
    category: ExpenseCategory.groceries,
  );
  ExpenseShares of(ExpenseDraft draft, {int entered = 10000, int? amount, int? a, int? b, int? others}) =>
      expenseShares(
        draft,
        entered: entered,
        amount: amount ?? entered,
        typedA: a,
        typedB: b,
        typedOthers: others,
        householdRatioA: 6000,
        payer: PersonSlot.a,
      );

  test("shared by the household ratio, or by the ratio set for this expense", () {
    expect(of(draft).shares, (a: 6000, b: 4000));
    expect(of(draft.copyWith(split: SplitKind.custom)).shares, (a: 7000, b: 3000));
  });

  test("a part for someone else is nobody's share; more than the amount doesn't fit", () {
    final split = of(draft, others: 2000);
    expect((split.shares, split.others, split.fits), ((a: 4800, b: 3200), 2000, true));
    final over = of(draft, others: 12000);
    expect((over.excess, over.others, over.fits), (2000, 0, false));
    // Nothing to compare with yet.
    expect(of(draft, entered: 0, others: 12000).excess, 0);
  });

  test("typed amounts: converted with the expense, hidden fields don't count", () {
    final byAmounts = draft.copyWith(split: SplitKind.custom, amountsMode: true);
    final euro = of(byAmounts, amount: 42000, a: 2500, others: 9999);
    expect((euro.shares, euro.typed, euro.fits), ((a: 10500, b: 31500), (a: 2500, b: 7500), true));
    expect(of(byAmounts).fits, isFalse);
    expect(of(byAmounts, a: 8000, b: 3000).excess, 1000);
  });

  test("by receipt lines; lines over the amount don't fit", () {
    final byLines = draft.copyWith(
      split: SplitKind.items,
      lines: const IListConst([
        (name: "Szampon", amount: 3000, discount: 0, split: SplitKind.onlyB),
        (name: "Dla Kasi", amount: 2000, discount: 0, split: SplitKind.custom),
      ]),
    );
    final split = of(byLines);
    expect((split.shares, split.others, split.fits), ((a: 3000, b: 5000), 2000, true));
    expect(of(byLines, entered: 4000).fits, isFalse);
  });
}
