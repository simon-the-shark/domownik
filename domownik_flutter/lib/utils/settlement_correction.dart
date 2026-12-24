import "package:domownik_client/domownik_client.dart";

import "../models/person_slot.dart";
import "dates.dart";
import "expense_split.dart";
import "month_key.dart";

/// The settlements that close a month. When both phones closed the same month offline, sync keeps one and renames
/// the other's month (`2026-10__conflict__…`, the unique index on month); those are left out.
Iterable<Settlement> closedMonths(Iterable<Settlement> settlements) =>
    settlements.where((settlement) => parseMonthKey(settlement.month) != null);

/// The first month after [month] that is not in [closed]: where a late change of [month] goes.
String nextOpenMonth(String month, Set<String> closed) {
  var next = shiftMonth(month, 1);
  while (closed.contains(next)) {
    next = shiftMonth(next, 1);
  }
  return next;
}

/// What changed in closed months after closing and has not been carried into a later closed month yet, for the
/// open [month] right after a closed one (0 for any other month: the change waits for the first open month).
///
/// A closed month froze its own balance (balanceA minus the correction it carried). Its expenses may still change
/// (a receipt added late with that month's date); the difference to the frozen balance is a late change. Each
/// closed month carried the pending changes of the earlier ones, so what is left is all late changes minus all
/// carried corrections.
int pendingCorrection({
  required String month,
  required Iterable<Settlement> settlements,
  required Iterable<Expense> earlierExpenses,
  required PersonSlot? Function(UuidValue? memberId) slotOf,
}) {
  final closed = {
    for (final settlement in closedMonths(settlements))
      if (settlement.month.compareTo(month) < 0) settlement.month: settlement,
  };
  if (!closed.containsKey(shiftMonth(month, -1))) return 0;
  final byMonth = <String, List<Expense>>{};
  for (final expense in earlierExpenses) {
    final key = monthKey(readDay(expense.spentOn));
    if (closed.containsKey(key)) byMonth.putIfAbsent(key, () => []).add(expense);
  }
  var pending = 0;
  for (final settlement in closed.values) {
    final carried = settlement.correctionA ?? 0;
    final frozenOwn = settlement.balanceA - carried;
    pending += balanceA(byMonth[settlement.month] ?? const [], slotOf) - frozenOwn - carried;
  }
  return pending;
}

/// The change in a closed month's own expenses since it was closed (it goes to the next open month).
int lateChange(Settlement settlement, Iterable<Expense> expenses, PersonSlot? Function(UuidValue? memberId) slotOf) =>
    balanceA(expenses, slotOf) - (settlement.balanceA - (settlement.correctionA ?? 0));

/// The correction for a workbook of the months [first]..[last] that recomputes every month from its current
/// [expenses] (all expenses up to [last]; earlier ones are needed for the pending changes).
///
/// It makes the total match what was or will be transferred: a closed month settled its frozen balance (its own
/// expenses back then plus what it carried), an open month settles its expenses plus the late changes still pending.
/// A late change of a month inside the range is in the expense rows already, so it cancels out instead of counting
/// twice; one from before the range stays.
int rangeCorrection({
  required String first,
  required String last,
  required Iterable<Settlement> settlements,
  required Iterable<Expense> expenses,
  required PersonSlot? Function(UuidValue? memberId) slotOf,
}) {
  final closed = {for (final settlement in closedMonths(settlements)) settlement.month: settlement};
  var correction = 0;
  for (var month = first; month.compareTo(last) <= 0; month = shiftMonth(month, 1)) {
    final settlement = closed[month];
    if (settlement == null) {
      final start = storeDay(monthStart(month));
      correction += pendingCorrection(
        month: month,
        settlements: settlements,
        earlierExpenses: expenses.where((expense) => expense.spentOn.isBefore(start)),
        slotOf: slotOf,
      );
    } else {
      final own = expenses.where((expense) => monthKey(readDay(expense.spentOn)) == month);
      correction += (settlement.correctionA ?? 0) - lateChange(settlement, own, slotOf);
    }
  }
  return correction;
}
