import "package:domownik/features/settlement/utils/settlement_correction.dart";
import "package:domownik/models/person_slot.dart";
import "package:domownik_client/domownik_client.dart";
import "package:flutter_test/flutter_test.dart";

void main() {
  final a = UuidValue.fromString("01900000-0000-7000-8000-0000000000a1");
  final b = UuidValue.fromString("01900000-0000-7000-8000-0000000000b1");
  PersonSlot? slotOf(UuidValue? id) => id == a ? PersonSlot.a : (id == b ? PersonSlot.b : null);

  /// A paid for both, B owes A [shareB].
  Expense paidByA(DateTime day, int shareB) => Expense(
    title: "Zakupy",
    amount: shareB * 2,
    currency: "PLN",
    category: ExpenseCategory.groceries,
    spentOn: day,
    payerId: a,
    split: SplitKind.household,
    shareA: shareB,
    shareB: shareB,
    createdAt: DateTime.utc(2026),
  );

  Settlement closed(String month, int balanceA, {int? correctionA}) => Settlement(
    month: month,
    balanceA: balanceA,
    ratioA: 5000,
    correctionA: correctionA,
    closedAt: DateTime.utc(2026),
  );

  test("a receipt added late to a closed month goes to the next one", () {
    final october = [paidByA(DateTime.utc(2026, 10, 3), 1000)];
    final lateReceipt = paidByA(DateTime.utc(2026, 10, 20), 500);
    final settlements = [closed("2026-10", 1000)];

    expect(lateChange(settlements.single, [...october, lateReceipt], slotOf), 500);
    expect(
      pendingCorrection(
        month: "2026-11",
        settlements: settlements,
        earlierExpenses: [...october, lateReceipt],
        slotOf: slotOf,
      ),
      500,
    );
    // Only the first open month after a closed one carries it.
    expect(
      pendingCorrection(
        month: "2026-12",
        settlements: settlements,
        earlierExpenses: [...october, lateReceipt],
        slotOf: slotOf,
      ),
      0,
    );
  });

  test("a correction carried by a closed month is not counted again", () {
    final october = [paidByA(DateTime.utc(2026, 10, 3), 1000), paidByA(DateTime.utc(2026, 10, 20), 500)];
    final november = [paidByA(DateTime.utc(2026, 11, 3), 200)];
    // November closed with its own 200 plus October's late 500.
    final settlements = [closed("2026-10", 1000), closed("2026-11", 700, correctionA: 500)];
    expect(
      pendingCorrection(
        month: "2026-12",
        settlements: settlements,
        earlierExpenses: [...october, ...november],
        slotOf: slotOf,
      ),
      0,
    );
    // Another late change in October after November closed waits for December.
    final again = paidByA(DateTime.utc(2026, 10, 25), 300);
    expect(
      pendingCorrection(
        month: "2026-12",
        settlements: settlements,
        earlierExpenses: [...october, again, ...november],
        slotOf: slotOf,
      ),
      300,
    );
  });
}
