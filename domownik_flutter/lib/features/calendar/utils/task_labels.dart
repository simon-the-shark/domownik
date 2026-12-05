import "package:domownik_client/domownik_client.dart";

import "../../../i18n/strings.g.dart";
import "../../../utils/dates.dart";

/// "na dziś", "na jutro", "do soboty" within a week, "do 24 grudnia" later, "po terminie" when late.
String? dueLabel(Task task) {
  final due = task.dueOn;
  if (due == null) return null;
  final day = readDay(due);
  final tasks = t.calendar.tasks;
  return switch (daysFromToday(day)) {
    < 0 when task.doneAt == null => tasks.overdue(day: formatRelativeDay(day)),
    0 => tasks.dueToday,
    1 => tasks.dueTomorrow,
    final days when days > 1 && days < DateTime.daysPerWeek => tasks.dueWeekday(
      weekday: tasks.weekdaysUntil[day.weekday - 1],
    ),
    _ => tasks.due(day: formatDay(day)),
  };
}

/// "co tydzień, w czwartek".
String repeatLabel(TaskRepeat repeat, DateTime? due) {
  final r = t.calendar.tasks.repeat;
  return switch (repeat) {
    TaskRepeat.none => r.none,
    TaskRepeat.daily => r.daily,
    TaskRepeat.weekly when due != null => r.weeklyOn(weekday: t.common.dates.onWeekday[readDay(due).weekday - 1]),
    TaskRepeat.weekly => r.weekly,
    TaskRepeat.monthly => r.monthly,
  };
}
