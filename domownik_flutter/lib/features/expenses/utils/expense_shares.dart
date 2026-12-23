import "dart:math" as math;

import "package:domownik_client/domownik_client.dart";

import "../../../models/person_slot.dart";
import "../../../utils/expense_split.dart";
import "../models/expense_draft.dart";
import "entered_split.dart";

/// What the form's amount and split come to. `shares` and `others` (the part for someone else) are in the currency the
/// expense is saved in, `typed` (the split typed as amounts) and `excess` in the one the amount was typed in.
typedef ExpenseShares = ({
  Shares shares,
  int others,
  Shares? typed,

  /// How much the parts are over the amount.
  int excess,

  /// Whether the parts fit in the amount, so the expense can be saved.
  bool fits,
});

/// Splits [amount] (in the currency saved) as [draft] says. [entered] is the amount as typed; [typedA], [typedB] and
/// [typedOthers] are the amounts typed for each person and for someone else, of which only those the chosen split shows
/// count.
ExpenseShares expenseShares(
  ExpenseDraft draft, {
  required int entered,
  required int amount,
  required int? typedA,
  required int? typedB,
  required int? typedOthers,
  required int householdRatioA,
  required PersonSlot? payer,
}) {
  final others = draft.withOthers ? typedOthers ?? 0 : 0;
  final parts = draft.byAmounts ? (typedA ?? 0) + (typedB ?? 0) : others;
  // Nothing to compare with until the amount of the expense is typed.
  final excess = entered == 0 ? 0 : math.max(0, parts - entered);
  final typed = draft.byAmounts ? typedShares(amount: entered, a: typedA, b: typedB) : null;
  final unfit = excess > 0 || (draft.byAmounts && typed == null);

  final Shares shares;
  if (draft.byLines) {
    shares = splitLines(
      amount: amount,
      lines: draft.lines.map((line) => (amount: line.amount, split: line.split)),
      ratioA: householdRatioA,
      payer: payer,
    );
  } else if (draft.byAmounts) {
    shares = typed == null ? (a: 0, b: 0) : scaleShares(typed, from: entered, to: amount);
  } else {
    final ours = scaleShares((a: math.max(0, entered - others), b: 0), from: entered, to: amount).a;
    final ratioA = draft.split == SplitKind.custom ? draft.customRatioA : householdRatioA;
    shares = splitAmount(amount: ours, split: draft.split, ratioA: ratioA, payer: payer);
  }
  final listed = draft.byLines ? draft.lines.fold(0, (total, line) => total + line.amount) : 0;
  return (
    shares: shares,
    others: unfit ? 0 : math.max(0, amount - shares.a - shares.b),
    typed: typed,
    excess: excess,
    fits: !unfit && listed <= amount,
  );
}
