import "package:clock/clock.dart";
import "package:domownik_client/domownik_client.dart";

import "../../../utils/blank_to_null.dart";
import "../../../utils/dates.dart";
import "../../../utils/google_event_mapping.dart";
import "../models/event_form.dart";

/// When an event starts and ends as stored: UTC, or UTC midnights for whole days.
typedef EventTimes = ({DateTime startsAt, DateTime? endsAt});

enum EventTimesError { startMissing, endMissing, endBeforeStart }

typedef ClockTime = ({int hour, int minute});

/// The times picked in the form: from [start] on [day] to [end] on [lastDay], both days included. An event within one
/// day may have no end.
({EventTimes? times, EventTimesError? error}) eventTimes({
  required DateTime day,
  required DateTime lastDay,
  required bool allDay,
  required ClockTime? start,
  required ClockTime? end,
}) {
  if (!allDay && start == null) return (times: null, error: EventTimesError.startMissing);
  if (lastDay.isBefore(day)) return (times: null, error: EventTimesError.endBeforeStart);
  final multiDay = lastDay.isAfter(day);
  if (allDay || start == null) {
    return (times: (startsAt: storeDay(day), endsAt: multiDay ? storeDay(lastDay) : null), error: null);
  }
  if (multiDay && end == null) return (times: null, error: EventTimesError.endMissing);
  DateTime at(DateTime on, ClockTime time) => DateTime(on.year, on.month, on.day, time.hour, time.minute).toUtc();
  final startsAt = at(day, start);
  final endsAt = end == null ? null : at(lastDay, end);
  if (endsAt != null && !endsAt.isAfter(startsAt)) return (times: null, error: EventTimesError.endBeforeStart);
  return (times: (startsAt: startsAt, endsAt: endsAt), error: null);
}

/// One changed day of a series: an exception row in the calendar of the series [occurrence] belongs to.
CalendarEvent occurrenceRow(
  CalendarEvent occurrence, {
  required EventForm form,
  required EventTimes times,
  required bool allDay,
}) => CalendarEvent(
  title: form.title.trim(),
  startsAt: times.startsAt,
  endsAt: times.endsAt,
  allDay: allDay,
  place: form.place.blankToNull,
  notes: form.notes.blankToNull,
  memberId: occurrence.memberId,
  googleCalendarId: occurrence.googleCalendarId,
  recurringEventId: occurrence.googleEventId ?? googleIdOf(occurrence.id!),
  originalStartsAt: occurrence.originalStartsAt,
  createdAt: clock.now().toUtc(),
);

/// The row to save: [before] with its changes, or a new event.
CalendarEvent eventRow(
  CalendarEvent? before, {
  required EventForm form,
  required EventTimes times,
  required bool allDay,
  required UuidValue? memberId,
  required String? recurrence,
}) => (before ?? CalendarEvent(title: "", startsAt: times.startsAt, allDay: allDay, createdAt: clock.now().toUtc()))
    .copyWith(
      title: form.title.trim(),
      startsAt: times.startsAt,
      endsAt: times.endsAt,
      allDay: allDay,
      place: form.place.blankToNull,
      notes: form.notes.blankToNull,
      memberId: memberId,
      recurrence: recurrence,
      originalStartsAt: null,
    );

/// The times of a whole [series] after its [occurrence] was moved to [times]: the same change, from the series' own
/// first day.
EventTimes seriesTimes(CalendarEvent series, {required CalendarEvent occurrence, required EventTimes times}) => (
  startsAt: series.startsAt.add(times.startsAt.difference(occurrence.startsAt)),
  endsAt: times.endsAt?.add(series.startsAt.difference(occurrence.startsAt)),
);
