import "package:domownik_client/domownik_client.dart";

import "../config/google_calendar_config.dart";
import "dates.dart";

/// The id of the occurrence that follows the repeating task or deadline [id]. The same on both phones, so when both of
/// you check it off offline, there is still one next occurrence.
UuidValue nextRowId(UuidValue id) => const Uuid().v5obj(GoogleCalendarConfig.idNamespace, "next/$id");

/// The next due day of a repeating task after [due] (stored UTC midnight), or null for a one-off. One done late
/// ([doneOn], a local day) skips the days it missed: the next one is always after the day it was done.
///
/// [previousDue] is the due day of the occurrence before, when known: a monthly task moved to the end of a short month
/// (31 January → 28 February) goes back to its own day afterwards (31 March).
DateTime? nextDue(DateTime? due, TaskRepeat repeat, {required DateTime doneOn, DateTime? previousDue}) {
  if (due == null || repeat == TaskRepeat.none) return null;
  final done = storeDay(doneOn);
  var (before, day) = (previousDue, due);
  do {
    final next = _step(day, repeat, previousDue: before);
    (before, day) = (day, next);
  } while (!day.isAfter(done));
  return day;
}

DateTime _step(DateTime due, TaskRepeat repeat, {required DateTime? previousDue}) => switch (repeat) {
  TaskRepeat.none || TaskRepeat.daily => storeDay(addDays(due, 1)),
  TaskRepeat.weekly => storeDay(addDays(due, DateTime.daysPerWeek)),
  TaskRepeat.monthly => _nextMonth(due, previousDue),
};

DateTime _nextMonth(DateTime due, DateTime? previousDue) {
  final next = storeDay(addMonths(due, 1));
  if (previousDue == null || due.day != daysInMonth(due) || previousDue.day <= due.day) return next;
  final length = daysInMonth(next);
  return DateTime.utc(next.year, next.month, previousDue.day > length ? length : previousDue.day);
}
