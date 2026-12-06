import "package:domownik_client/domownik_client.dart";

import "../config/household_config.dart";
import "../models/person_slot.dart";

/// Shares of persons A and B in an amount (grosze), which always add up to it.
typedef Shares = ({int a, int b});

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
/// whatever the lines don't cover by [ratioA] too. Lines over [amount] are not checked here.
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
    final split = line.split == SplitKind.items ? SplitKind.household : line.split;
    final shares = splitAmount(amount: line.amount, split: split, ratioA: ratioA, payer: payer);
    a += shares.a;
    b += shares.b;
    listed += line.amount;
  }
  final rest = splitAmount(amount: amount - listed, split: SplitKind.household, ratioA: ratioA, payer: payer);
  return (a: a + rest.a, b: b + rest.b);
}
