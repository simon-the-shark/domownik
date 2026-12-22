import "dart:math" as math;

import "package:domownik_client/domownik_client.dart";

import "../../../config/household_config.dart";
import "../../../models/person_slot.dart";
import "../../../utils/expense_split.dart";

/// The split typed as amounts: an empty one takes the rest of [amount]. Null when both are empty or they are more than
/// [amount]; when both are given and are less, the rest is for someone else.
Shares? typedShares({required int amount, required int? a, required int? b}) => switch ((a, b)) {
  (null, null) => null,
  (final a?, null) => a > amount ? null : (a: a, b: amount - a),
  (null, final b?) => b > amount ? null : (a: amount - b, b: b),
  (final a?, final b?) => a + b > amount ? null : (a: a, b: b),
};

/// [shares] of an amount [from] as shares of the same amount in another currency, [to]. What is nobody's share stays
/// nobody's: shares adding up to all of [from] add up to all of [to].
Shares scaleShares(Shares shares, {required int from, required int to}) {
  if (from == to || from == 0) return shares;
  int scaled(int part) => (part * to / from).round();
  final a = scaled(shares.a);
  return (a: a, b: scaled(shares.a + shares.b) - a);
}

/// How a saved expense was split, back into the editor, in the currency its amount was typed in. `shares` are the
/// typed amounts, null for a split by percent (then `ratioA`); `others` is the part for someone else.
typedef EnteredSplit = ({Shares? shares, int ratioA, int others});

EnteredSplit enteredSplitOf(Expense expense, {required int defaultRatioA}) {
  final ours = expense.ours;
  final saved = (a: expense.shareA, b: expense.shareB);
  final entered = expense.originalAmount ?? expense.amount;
  final shares = scaleShares(saved, from: expense.amount, to: entered);
  final ratioA = ours <= 0 ? defaultRatioA : roundToRatioStep(expense.shareA * HouseholdConfig.ratioScale / ours);
  // Either rounding: who paid may have been unknown when it was saved.
  final byPercent = PersonSlot.values.any(
    (payer) => splitAmount(amount: ours, split: SplitKind.custom, ratioA: ratioA, payer: payer) == saved,
  );
  return (
    shares: expense.split == SplitKind.custom && !byPercent ? shares : null,
    ratioA: ratioA,
    others: math.max(0, entered - shares.a - shares.b),
  );
}

int roundToRatioStep(num ratio) =>
    ((ratio / HouseholdConfig.ratioStep).round() * HouseholdConfig.ratioStep).clamp(0, HouseholdConfig.ratioScale);
