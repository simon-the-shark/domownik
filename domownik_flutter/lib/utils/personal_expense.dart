import "package:domownik_client/domownik_client.dart";

import "../models/household_state.dart";
import "../models/person_slot.dart";

/// A personal expense paid by the other person. The spec shows the partner only the month's sum.
bool isPartnerPersonal(Expense expense, HouseholdState? household) {
  final mine = household?.me?.personSlot;
  if (mine == null) return false;
  final payer = household?.slotOf(expense.payerId);
  return switch ((payer, expense.split)) {
    (PersonSlot.a, SplitKind.onlyA) when mine != PersonSlot.a => true,
    (PersonSlot.b, SplitKind.onlyB) when mine != PersonSlot.b => true,
    _ => false,
  };
}

/// Sum of [isPartnerPersonal] expenses, and the partner's name when there is one.
({int sum, String? name}) partnerPersonalTotal(Iterable<Expense> expenses, HouseholdState? household) {
  var sum = 0;
  String? name;
  for (final expense in expenses) {
    if (!isPartnerPersonal(expense, household)) continue;
    sum += expense.amount;
    name ??= household?.memberById(expense.payerId)?.name;
  }
  return (sum: sum, name: name);
}
