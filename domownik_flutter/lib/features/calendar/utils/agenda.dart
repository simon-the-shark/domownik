import "package:domownik_client/domownik_client.dart";

import "../../../utils/dates.dart";
import "../models/agenda_entry.dart";

/// Local calendar days an event covers (all-day events are stored as days, timed ones as instants). A timed event
/// ending at midnight doesn't take the day it ends on.
Iterable<DateTime> eventDays(CalendarEvent event) sync* {
  final start = event.allDay ? readDay(event.startsAt) : dateOnly(event.startsAt);
  final endsAt = event.endsAt;
  var end = endsAt == null ? start : (event.allDay ? readDay(endsAt) : dateOnly(endsAt));
  if (!event.allDay && endsAt != null && end.isAfter(start) && endsAt.toLocal() == end) end = addDays(end, -1);
  for (var day = start; !day.isAfter(end); day = addDays(day, 1)) {
    yield day;
  }
}

/// Where [day] falls in a multi-day event: (1, 3) is its first of three days; null for a one-day event.
({int n, int count})? spanOf(CalendarEvent event, DateTime day) {
  final days = eventDays(event).toList();
  if (days.length < 2) return null;
  final index = days.indexWhere((covered) => isSameDay(covered, day));
  return index < 0 ? null : (n: index + 1, count: days.length);
}

/// Whether [event] takes the whole of [day]: all-day, or a timed event that began earlier and ends later.
bool coversWholeDay(CalendarEvent event, DateTime day) {
  if (event.allDay) return true;
  final days = eventDays(event).toList();
  return days.length > 2 && !isSameDay(days.first, day) && !isSameDay(days.last, day);
}

/// What happens on [day]: deadlines and all-day events first, then timed ones by start, then open tasks due.
List<AgendaEntry> agendaFor(
  DateTime day,
  Iterable<CalendarEvent> events,
  Iterable<Task> tasks, {
  Iterable<Deadline> deadlines = const [],
  Iterable<Medicine> medicines = const [],
}) {
  // Whole days first, then events that began earlier (they are under way), then by start.
  int rank(CalendarEvent event) => coversWholeDay(event, day)
      ? 0
      : isSameDay(event.allDay ? readDay(event.startsAt) : dateOnly(event.startsAt), day)
      ? 2
      : 1;
  final dayEvents = events.where((event) => eventDays(event).any((covered) => isSameDay(covered, day))).toList()
    ..sort((a, b) => rank(a) == rank(b) ? a.startsAt.compareTo(b.startsAt) : rank(a).compareTo(rank(b)));
  return [
    for (final deadline in deadlines)
      if (isSameDay(readDay(deadline.dueOn), day)) AgendaEntry.deadline(deadline),
    for (final medicine in medicines) ...[
      if (medicine.nextPurchaseOn case final next? when isSameDay(readDay(next), day))
        AgendaEntry.medicine(medicine, prescription: false),
      if (medicine.prescriptionExpiresOn case final ends? when isSameDay(readDay(ends), day))
        AgendaEntry.medicine(medicine, prescription: true),
    ],
    for (final event in dayEvents) AgendaEntry.event(event),
    for (final task in tasks)
      if (task.doneAt == null && task.dueOn != null && isSameDay(readDay(task.dueOn!), day)) AgendaEntry.task(task),
  ];
}

/// Days of [events], [deadlines] and open [tasks] with a due date, for the dots in the week strip.
Set<DateTime> busyDays(
  Iterable<CalendarEvent> events,
  Iterable<Task> tasks, {
  Iterable<Deadline> deadlines = const [],
  Iterable<Medicine> medicines = const [],
}) => {
  for (final deadline in deadlines) readDay(deadline.dueOn),
  for (final medicine in medicines) ...[?medicine.nextPurchaseOn, ?medicine.prescriptionExpiresOn].map(readDay),
  for (final event in events) ...eventDays(event),
  for (final task in tasks)
    if (task.doneAt == null && task.dueOn != null) readDay(task.dueOn!),
};
