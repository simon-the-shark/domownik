import "package:domownik/features/settlement/utils/settlement_math.dart";
import "package:domownik/models/person_slot.dart";
import "package:domownik/utils/expense_split.dart";
import "package:domownik_client/domownik_client.dart";
import "package:flutter_test/flutter_test.dart";

final _a = UuidValue.fromString("0190d3a0-0000-7000-8000-00000000000a");
final _b = UuidValue.fromString("0190d3a0-0000-7000-8000-00000000000b");

PersonSlot? _slotOf(UuidValue? id) => id == _a ? PersonSlot.a : (id == _b ? PersonSlot.b : null);

Expense _expense(int zloty, UuidValue? payer, SplitKind split, {ExpenseCategory category = ExpenseCategory.home}) {
  final amount = zloty * 100;
  final shares = splitAmount(amount: amount, split: split, ratioA: 6000, payer: _slotOf(payer));
  return Expense(
    title: "x",
    amount: amount,
    currency: "PLN",
    category: category,
    spentOn: DateTime.utc(2026, 11, 3),
    payerId: payer,
    split: split,
    shareA: shares.a,
    shareB: shares.b,
    createdAt: DateTime.utc(2026, 11, 3),
  );
}

void main() {
  test("the spec's 60/40 example gives +620 zł for A", () {
    final expenses = [
      _expense(3600, _a, SplitKind.household),
      _expense(1400, _b, SplitKind.household, category: ExpenseCategory.groceries),
      _expense(50, _a, SplitKind.onlyB),
      _expense(30, _b, SplitKind.onlyA),
      _expense(200, _a, SplitKind.onlyA),
      _expense(1240, null, SplitKind.household),
    ];
    final breakdown = MonthBreakdown.of(expenses, _slotOf);
    expect((breakdown.paidShared.a, breakdown.paidShared.b), (360000, 140000));
    expect((breakdown.shareShared.a, breakdown.shareShared.b), (300000, 200000));
    expect((breakdown.differenceA, breakdown.differenceB), (60000, -60000));
    expect((breakdown.forOther.a, breakdown.forOther.b), (5000, 3000));
    expect(breakdown.balanceA, 62000);
    expect(breakdown.balanceA, balanceA(expenses, _slotOf));
    expect(breakdown.joint.amount, 124000);
    expect(breakdown.sharedTotal, 500000);
    expect(breakdown.categories.map((c) => c.category), [ExpenseCategory.home, ExpenseCategory.groceries]);
    expect(breakdown.categories.map((c) => c.ratioA), [6000, 6000]);
    expect(breakdown.commonRatioA, 6000);
  });

  test("a category split differently (rent 50/50) shows its own ratio and makes the total mixed", () {
    final rent = splitAmount(amount: 250000, split: SplitKind.household, ratioA: 5000, payer: PersonSlot.a);
    final breakdown = MonthBreakdown.of([
      _expense(100, _a, SplitKind.household, category: ExpenseCategory.groceries),
      _expense(33, _b, SplitKind.household, category: ExpenseCategory.groceries),
      Expense(
        title: "Czynsz",
        amount: 250000,
        currency: "PLN",
        category: ExpenseCategory.bills,
        spentOn: DateTime.utc(2026, 11, 10),
        payerId: _a,
        split: SplitKind.household,
        shareA: rent.a,
        shareB: rent.b,
        createdAt: DateTime.utc(2026, 11, 10),
      ),
    ], _slotOf);
    final ratios = {for (final category in breakdown.categories) category.category: category.ratioA};
    expect(ratios, {ExpenseCategory.bills: 5000, ExpenseCategory.groceries: 6000});
    expect(breakdown.commonRatioA, isNull);
  });

  test("a part for someone else and typed amounts: every step counts only A's and B's shares", () {
    // A paid 100 zł: 33,33 for A, 46,67 for B, 20 zł for a friend; and 50 zł only for the friend.
    final expenses = [
      _expense(100, _a, SplitKind.custom).copyWith(shareA: 3333, shareB: 4667),
      _expense(50, _a, SplitKind.household, category: ExpenseCategory.gifts).copyWith(shareA: 0, shareB: 0),
      _expense(30, _a, SplitKind.onlyB).copyWith(shareA: 0, shareB: 2500),
      _expense(40, null, SplitKind.household).copyWith(shareA: 1800, shareB: 1200),
    ];
    final breakdown = MonthBreakdown.of(expenses, _slotOf);
    expect((breakdown.paidShared.a, breakdown.paidShared.b), (8000, 0));
    expect((breakdown.shareShared.a, breakdown.shareShared.b), (3333, 4667));
    expect((breakdown.forOther.a, breakdown.forOther.b), (2500, 0));
    expect(breakdown.balanceA, 4667 + 2500);
    expect(breakdown.balanceA, balanceA(expenses, _slotOf));
    expect((breakdown.joint.amount, breakdown.sharedTotal), (3000, 8000));
    // Typed amounts have no ratio to show, and nothing was spent on gifts.
    expect(breakdown.categories.map((c) => (c.category, c.amount, c.ratioA)), [(ExpenseCategory.home, 8000, null)]);
  });
}
