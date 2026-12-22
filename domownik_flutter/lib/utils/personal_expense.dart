import "package:domownik_client/domownik_client.dart";

import "../models/household_state.dart";
import "../models/person_slot.dart";
import "expense_split.dart";

/// A personal expense someone else paid for themselves. The spec shows the others only the month's sum. A household
/// member outside the settlement sees the personal expenses of both A and B that way.
bool isPartnerPersonal(Expense expense, HouseholdState? household) {
  if (household?.me == null) return false;
  final mine = household?.slotOf(household.me?.id);
  final payer = household?.slotOf(expense.payerId);
  return switch ((payer, expense.split)) {
    (PersonSlot.a, SplitKind.onlyA) when mine != PersonSlot.a => true,
    (PersonSlot.b, SplitKind.onlyB) when mine != PersonSlot.b => true,
    _ => false,
  };
}

/// Sum of [isPartnerPersonal] expenses, and whose they are (names joined with a comma), when there are any.
({int sum, String? name}) partnerPersonalTotal(Iterable<Expense> expenses, HouseholdState? household) {
  var sum = 0;
  final names = <String>{};
  for (final expense in expenses) {
    if (!isPartnerPersonal(expense, household)) continue;
    sum += expense.ours;
    if (household?.memberById(expense.payerId)?.name case final name?) names.add(name);
  }
  return (sum: sum, name: names.isEmpty ? null : names.join(", "));
}
