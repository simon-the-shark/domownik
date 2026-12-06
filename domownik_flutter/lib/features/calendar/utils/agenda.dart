import "package:domownik_client/domownik_client.dart";

import "../../../utils/dates.dart";
import "../models/agenda_entry.dart";

/// Local calendar days an event covers (all-day events are stored as days, timed ones as instants).
Iterable<DateTime> eventDays(CalendarEvent event) sync* {
  final start = event.allDay ? readDay(event.startsAt) : dateOnly(event.startsAt);
  final endsAt = event.endsAt;
  final end = endsAt == null ? start : (event.allDay ? readDay(endsAt) : dateOnly(endsAt));
  for (var day = start; !day.isAfter(end); day = DateTime(day.year, day.month, day.day + 1)) {
    yield day;
  }
}

/// What happens on [day]: deadlines and all-day events first, then timed ones by start, then open tasks due.
List<AgendaEntry> agendaFor(
  DateTime day,
  Iterable<CalendarEvent> events,
  Iterable<Task> tasks, {
  Iterable<Deadline> deadlines = const [],
  Iterable<Medicine> medicines = const [],
}) {
  final dayEvents = events.where((event) => eventDays(event).any((covered) => isSameDay(covered, day))).toList()
    ..sort((a, b) => a.allDay == b.allDay ? a.startsAt.compareTo(b.startsAt) : (a.allDay ? -1 : 1));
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
