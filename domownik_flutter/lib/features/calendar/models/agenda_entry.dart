import "package:domownik_client/domownik_client.dart";
import "package:freezed_annotation/freezed_annotation.dart";

part "agenda_entry.freezed.dart";

/// One line of the day's agenda: an event, a deadline from the safe, a medicine date (next purchase or end of a
/// prescription) or a task due that day.
@freezed
sealed class AgendaEntry with _$AgendaEntry {
  const factory AgendaEntry.event(CalendarEvent event) = AgendaEvent;
  const factory AgendaEntry.deadline(Deadline deadline) = AgendaDeadline;
  const factory AgendaEntry.medicine(Medicine medicine, {required bool prescription}) = AgendaMedicine;
  const factory AgendaEntry.task(Task task) = AgendaTask;
}
