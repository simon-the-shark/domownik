import "package:domownik_client/domownik_client.dart";

/// The next due day of a repeating task after [due] (stored UTC midnight), or null for a one-off.
DateTime? nextDue(DateTime? due, TaskRepeat repeat) {
  if (due == null) return null;
  return switch (repeat) {
    TaskRepeat.none => null,
    TaskRepeat.daily => DateTime.utc(due.year, due.month, due.day + 1),
    TaskRepeat.weekly => DateTime.utc(due.year, due.month, due.day + DateTime.daysPerWeek),
    TaskRepeat.monthly => _addMonth(due),
  };
}

/// Same day next month, clamped (31 January → 28/29 February).
DateTime _addMonth(DateTime due) {
  final lastDay = DateTime.utc(due.year, due.month + 2, 0).day;
  return DateTime.utc(due.year, due.month + 1, due.day > lastDay ? lastDay : due.day);
}
