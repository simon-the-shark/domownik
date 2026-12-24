import "package:clock/clock.dart";
import "package:domownik_client/domownik_client.dart";

import "../../../utils/blank_to_null.dart";
import "../../../utils/dates.dart";
import "../../../utils/google_event_mapping.dart";
import "../../../utils/recurrence.dart";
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

DateTime _dayOf(DateTime at, {required bool allDay}) => allDay ? readDay(at) : dateOnly(at);

/// How many days after [from] something starting at [startsAt] is.
int _daysMoved(CalendarEvent from, {required DateTime startsAt, required bool allDay}) =>
    storeDay(_dayOf(startsAt, allDay: allDay)).difference(storeDay(_dayOf(from.startsAt, allDay: from.allDay))).inDays;

/// The row to save: [before] with its changes, or a new event. The weekdays its rule names move with it, unless another
/// rule was picked.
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
      recurrence: before != null && recurrence != null && recurrence == before.recurrence
          ? shiftWeekdays(recurrence, _daysMoved(before, startsAt: times.startsAt, allDay: allDay))
          : recurrence,
    );

/// A changed or skipped [day] of a series that went from [before] to [after]: still the same day of it, so it stands
/// for the day at the new hours, moved by as many days as the series. One that kept its hours goes along.
CalendarEvent followSeries(CalendarEvent day, {required CalendarEvent before, required CalendarEvent after}) {
  final original = day.originalStartsAt;
  if (original == null) return day.copyWith(memberId: after.memberId);
  final planned = addDays(
    _dayOf(original, allDay: before.allDay),
    _daysMoved(before, startsAt: after.startsAt, allDay: after.allDay),
  );
  final hours = after.startsAt.toLocal();
  final moved = after.allDay
      ? storeDay(planned)
      : DateTime(planned.year, planned.month, planned.day, hours.hour, hours.minute).toUtc();
  final sameHours = day.startsAt == original && day.allDay == before.allDay && before.allDay == after.allDay;
  return day.copyWith(
    memberId: after.memberId,
    originalStartsAt: moved,
    startsAt: day.cancelled || sameHours ? moved : day.startsAt,
    endsAt: sameHours ? day.endsAt?.add(moved.difference(original)) : day.endsAt,
    allDay: day.cancelled ? after.allDay : day.allDay,
  );
}

/// The times of a whole [series] after its [occurrence] was moved to [times]: the series' own first day moved by as
/// many days, at the new hours. In calendar days and hours, not as a difference of instants, so a move across a clock
/// change (or to and from whole days, [allDay] now) keeps the hours picked.
EventTimes seriesTimes(
  CalendarEvent series, {
  required CalendarEvent occurrence,
  required EventTimes times,
  required bool allDay,
}) {
  final first = _dayOf(series.startsAt, allDay: series.allDay);
  final from = storeDay(_dayOf(occurrence.startsAt, allDay: occurrence.allDay));
  DateTime move(DateTime at) {
    final day = addDays(first, storeDay(_dayOf(at, allDay: allDay)).difference(from).inDays);
    if (allDay) return storeDay(day);
    final local = at.toLocal();
    return DateTime(day.year, day.month, day.day, local.hour, local.minute).toUtc();
  }

  final endsAt = times.endsAt;
  return (startsAt: move(times.startsAt), endsAt: endsAt == null ? null : move(endsAt));
}
