import "../i18n/strings.g.dart";
import "../models/household_state.dart";
import "../models/person_slot.dart";

/// The balance as the signed-in person sees it: `amount` in grosze (positive: the other one owes me) and what it means
/// in words. Someone outside the settlement sees the balance between A and B. [balanceA] is positive when B owes A.
({int amount, String label}) balanceLabel(int balanceA, HouseholdState household) {
  final b = t.today.balance;
  final (a: nameA, b: nameB) = household.settlerNames;
  final partner = household.partner?.name ?? "";
  return switch (household.slotOf(household.me?.id)) {
    null when balanceA == 0 => (amount: 0, label: b.othersSettled(a: nameA, b: nameB)),
    null => (
      amount: balanceA,
      label: balanceA > 0 ? b.othersOwe(from: nameB, to: nameA) : b.othersOwe(from: nameA, to: nameB),
    ),
    final slot => switch (slot == PersonSlot.b ? -balanceA : balanceA) {
      0 => (amount: 0, label: b.settled),
      final mine when mine > 0 => (amount: mine, label: b.owesYou(name: partner)),
      final mine => (amount: mine, label: b.youOwe(name: partner)),
    },
  };
}
