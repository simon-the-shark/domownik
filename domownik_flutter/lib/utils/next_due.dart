import "package:domownik_client/domownik_client.dart";

import "dates.dart";

/// The next due day of a repeating task after [due] (stored UTC midnight), or null for a one-off.
///
/// [previousDue] is the due day of the occurrence before, when known: a monthly task moved to the end of a short month
/// (31 January → 28 February) goes back to its own day afterwards (31 March).
DateTime? nextDue(DateTime? due, TaskRepeat repeat, {DateTime? previousDue}) {
  if (due == null) return null;
  return switch (repeat) {
    TaskRepeat.none => null,
    TaskRepeat.daily => storeDay(addDays(due, 1)),
    TaskRepeat.weekly => storeDay(addDays(due, DateTime.daysPerWeek)),
    TaskRepeat.monthly => _nextMonth(due, previousDue),
  };
}

DateTime _nextMonth(DateTime due, DateTime? previousDue) {
  final next = storeDay(addMonths(due, 1));
  if (previousDue == null || due.day != daysInMonth(due) || previousDue.day <= due.day) return next;
  final length = daysInMonth(next);
  return DateTime.utc(next.year, next.month, previousDue.day > length ? length : previousDue.day);
}
