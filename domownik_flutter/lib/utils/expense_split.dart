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
