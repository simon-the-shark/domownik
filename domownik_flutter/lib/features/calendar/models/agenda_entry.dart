import "package:domownik_client/domownik_client.dart";
import "package:freezed_annotation/freezed_annotation.dart";

part "agenda_entry.freezed.dart";

/// One line of the day's agenda: an event or a task due that day.
@freezed
sealed class AgendaEntry with _$AgendaEntry {
  const factory AgendaEntry.event(CalendarEvent event) = AgendaEvent;
  const factory AgendaEntry.task(Task task) = AgendaTask;
}
