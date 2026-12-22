import "package:domownik_client/domownik_client.dart";

import "../config/household_config.dart";
import "../models/person_slot.dart";

/// Shares of persons A and B in an amount (grosze). They add up to it, or to less when a part of the expense is for
/// someone outside the settlement (see [ExpenseSharesX.others]).
typedef Shares = ({int a, int b});

/// The split of a receipt line for someone else (a friend's shopping on the same receipt): nobody's share. A line has
/// no custom split of its own.
const othersLine = SplitKind.custom;

extension ExpenseSharesX on Expense {
  /// What the expense cost A and B: the settlement, the month's total and the reports count this.
  int get ours => shareA + shareB;

  /// The part for someone else, outside the settlement: what is left of `amount`.
  int get others => amount - ours;
}

/// Splits [amount] for [split]. [ratioA] is the household's (or the custom) share of A in basis points;
/// the grosz left over by rounding goes to whoever paid (A for the joint account). [SplitKind.items] is split line
/// by line by the caller; here it falls back to [ratioA] (a receipt without lines yet).
Shares splitAmount({required int amount, required SplitKind split, required int ratioA, PersonSlot? payer}) {
  switch (split) {
    case SplitKind.onlyA:
      return (a: amount, b: 0);
    case SplitKind.onlyB:
      return (a: 0, b: amount);
    case SplitKind.household || SplitKind.custom || SplitKind.items:
      final a = amount * ratioA ~/ HouseholdConfig.ratioScale;
      final b = amount * (HouseholdConfig.ratioScale - ratioA) ~/ HouseholdConfig.ratioScale;
      final rest = amount - a - b;
      return payer == PersonSlot.b ? (a: a, b: b + rest) : (a: a + rest, b: b);
  }
}

/// Person A's balance (grosze) from [expenses]: what A paid for B minus what B paid for A. Positive: B owes A.
/// Expenses from the joint account ([slotOf] returns null) stay outside the balance.
int balanceA(Iterable<Expense> expenses, PersonSlot? Function(UuidValue? memberId) slotOf) {
  var balance = 0;
  for (final expense in expenses) {
    switch (slotOf(expense.payerId)) {
      case PersonSlot.a:
        balance += expense.shareB;
      case PersonSlot.b:
        balance -= expense.shareA;
      case null:
        break;
    }
  }
  return balance;
}

/// Shares of a receipt split per line: each line by its own [SplitKind] (shared lines by [ratioA]),
/// whatever the lines don't cover by [ratioA] too. Lines for someone else ([othersLine]) are in nobody's share. Lines
/// over [amount] are not checked here.
Shares splitLines({
  required int amount,
  required Iterable<({int amount, SplitKind split})> lines,
  required int ratioA,
  PersonSlot? payer,
}) {
  var a = 0;
  var b = 0;
  var listed = 0;
  for (final line in lines) {
    final shares = splitLine(amount: line.amount, split: line.split, ratioA: ratioA, payer: payer);
    a += shares.a;
    b += shares.b;
    listed += line.amount;
  }
  final rest = splitAmount(amount: amount - listed, split: SplitKind.household, ratioA: ratioA, payer: payer);
  return (a: a + rest.a, b: b + rest.b);
}

/// Shares of one receipt line, see [splitLines].
Shares splitLine({required int amount, required SplitKind split, required int ratioA, PersonSlot? payer}) =>
    split == othersLine ? (a: 0, b: 0) : splitAmount(amount: amount, split: split, ratioA: ratioA, payer: payer);
