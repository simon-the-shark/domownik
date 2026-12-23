import "package:domownik_client/domownik_client.dart";
import "package:freezed_annotation/freezed_annotation.dart";

import "../../../utils/dates.dart";
import "../../../utils/recurrence.dart";

part "event_draft.freezed.dart";

/// What is picked in the event form with chips and date fields; the typed texts are in `EventForm`.
@freezed
abstract class EventDraft with _$EventDraft {
  const factory EventDraft({
    /// A local date.
    required DateTime day,

    /// The day the event ends on, included: [day] itself for a one-day event.
    required DateTime lastDay,

    /// Null for the shared "Dom" calendar.
    required UuidValue? memberId,

    /// The rule of the series as stored; it can say more than the form offers.
    String? recurrence,
    @Default(false) bool allDay,

    /// The whole series is changed instead of one of its days.
    @Default(false) bool wholeSeries,
  }) = _EventDraft;

  const EventDraft._();

  /// A new event of [memberId] on [day].
  factory EventDraft.fresh({required DateTime day, required UuidValue? memberId}) =>
      EventDraft(day: day, lastDay: day, memberId: memberId);

  factory EventDraft.of(CalendarEvent event) {
    DateTime read(DateTime stored) => event.allDay ? readDay(stored) : dateOnly(stored);
    return EventDraft(
      day: read(event.startsAt),
      lastDay: read(event.endsAt ?? event.startsAt),
      memberId: event.memberId,
      recurrence: event.recurrence,
      allDay: event.allDay,
    );
  }

  /// How often the event comes back, null for once or a rule the form doesn't offer.
  RepeatFrequency? get repeat => frequencyOf(recurrence);

  EventDraft repeated(RepeatFrequency? repeat) => copyWith(recurrence: repeat == null ? null : recurrenceOf(repeat));

  /// Moved to [day]: the end moves along, so the event keeps its length.
  EventDraft movedTo(DateTime day) =>
      copyWith(day: day, lastDay: addDays(lastDay, storeDay(day).difference(storeDay(this.day)).inDays));
}
