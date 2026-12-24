import "package:domownik/features/calendar/models/event_form.dart";
import "package:domownik/features/calendar/utils/event_rows.dart";
import "package:domownik_client/domownik_client.dart";
import "package:flutter_test/flutter_test.dart";

void main() {
  final day = DateTime(2026, 12, 7);
  final next = DateTime(2026, 12, 8);
  const nine = (hour: 9, minute: 0);
  const ten = (hour: 10, minute: 30);

  test("times within a day, over days and for whole days", () {
    expect(eventTimes(day: day, lastDay: day, allDay: false, start: nine, end: null).times, (
      startsAt: DateTime(2026, 12, 7, 9).toUtc(),
      endsAt: null,
    ));
    expect(eventTimes(day: day, lastDay: next, allDay: false, start: ten, end: nine).times, (
      startsAt: DateTime(2026, 12, 7, 10, 30).toUtc(),
      endsAt: DateTime(2026, 12, 8, 9).toUtc(),
    ));
    expect(eventTimes(day: day, lastDay: next, allDay: true, start: null, end: null).times, (
      startsAt: DateTime.utc(2026, 12, 7),
      endsAt: DateTime.utc(2026, 12, 8),
    ));
  });

  test("what is wrong with the times", () {
    EventTimesError? error({DateTime? lastDay, bool allDay = false, ClockTime? start, ClockTime? end}) =>
        eventTimes(day: day, lastDay: lastDay ?? day, allDay: allDay, start: start, end: end).error;
    expect(error(), EventTimesError.startMissing);
    expect(error(lastDay: next, start: nine), EventTimesError.endMissing);
    expect(error(start: ten, end: nine), EventTimesError.endBeforeStart);
    expect(error(lastDay: DateTime(2026, 12, 6), allDay: true), EventTimesError.endBeforeStart);
  });

  group("a series", () {
    final series = CalendarEvent(
      id: UuidValue.fromString("01900000-0000-7000-8000-0000000000e1"),
      title: "Basen",
      startsAt: DateTime.utc(2026, 11, 2, 17),
      endsAt: DateTime.utc(2026, 11, 2, 18),
      allDay: false,
      recurrence: "RRULE:FREQ=WEEKLY",
      createdAt: DateTime.utc(2026),
    );
    final occurrence = series.copyWith(
      startsAt: DateTime.utc(2026, 12, 7, 17),
      endsAt: DateTime.utc(2026, 12, 7, 18),
      originalStartsAt: DateTime.utc(2026, 12, 7, 17),
    );
    final moved = (startsAt: DateTime.utc(2026, 12, 7, 18), endsAt: DateTime.utc(2026, 12, 7, 20));
    const form = EventForm(title: " Basen ", place: " ");

    test("one day changed is an exception of the series", () {
      final row = occurrenceRow(occurrence, form: form, times: moved, allDay: false);
      expect((row.id, row.title, row.place, row.recurrence), (null, "Basen", null, null));
      expect(row.originalStartsAt, occurrence.originalStartsAt);
      expect(row.recurringEventId, isNotNull);
    });

    test("the whole series moves from its own first day", () {
      final times = seriesTimes(series, occurrence: occurrence, times: moved, allDay: false);
      expect(times, (startsAt: DateTime.utc(2026, 11, 2, 18), endsAt: DateTime.utc(2026, 11, 2, 20)));
      final row = eventRow(
        series,
        form: form,
        times: times,
        allDay: false,
        memberId: null,
        recurrence: series.recurrence,
      );
      expect((row.id, row.startsAt, row.recurrence), (series.id, times.startsAt, series.recurrence));
    });

    test("the weekday named by the rule moves along, a picked rule stays as picked", () {
      final mondays = series.copyWith(recurrence: "RRULE:FREQ=WEEKLY;BYDAY=MO");
      CalendarEvent row(String recurrence) => eventRow(
        mondays,
        form: form,
        times: (startsAt: DateTime.utc(2026, 11, 4, 17), endsAt: null),
        allDay: false,
        memberId: null,
        recurrence: recurrence,
      );
      expect(row(mondays.recurrence!).recurrence, "RRULE:FREQ=WEEKLY;BYDAY=WE");
      expect(row("RRULE:FREQ=WEEKLY").recurrence, "RRULE:FREQ=WEEKLY");
    });

    test("its changed days follow: other hours, another day, whole days", () {
      CalendarEvent day(DateTime startsAt) => series.copyWith(
        startsAt: startsAt,
        endsAt: startsAt.add(const Duration(hours: 1)),
        recurringEventId: "s1",
        originalStartsAt: DateTime(2026, 12, 7, 18).toUtc(),
      );
      final before = series.copyWith(startsAt: DateTime(2026, 11, 2, 18).toUtc());
      final later = before.copyWith(startsAt: DateTime(2026, 11, 3, 20).toUtc());
      final renamed = followSeries(day(DateTime(2026, 12, 7, 18).toUtc()), before: before, after: later);
      final planned = DateTime(2026, 12, 8, 20).toUtc();
      expect((renamed.originalStartsAt, renamed.startsAt), (planned, planned));
      expect(renamed.endsAt, DateTime(2026, 12, 8, 21).toUtc());

      final moved = followSeries(day(DateTime(2026, 12, 9, 10).toUtc()), before: before, after: later);
      expect((moved.originalStartsAt, moved.startsAt), (planned, DateTime(2026, 12, 9, 10).toUtc()));

      final wholeDay = before.copyWith(startsAt: DateTime.utc(2026, 11, 2), allDay: true);
      final skipped = followSeries(
        day(DateTime(2026, 12, 7, 18).toUtc()).copyWith(cancelled: true),
        before: before,
        after: wholeDay,
      );
      expect((skipped.originalStartsAt, skipped.allDay), (DateTime.utc(2026, 12, 7), true));
    });

    test("the series keeps the picked hours whatever the clock did in between", () {
      // Local days, so this also holds where the clock changes between the two (Poland: 25 October 2026).
      final summer = series.copyWith(
        startsAt: DateTime(2026, 10, 5, 18).toUtc(),
        endsAt: DateTime(2026, 10, 5, 19).toUtc(),
      );
      final winter = summer.copyWith(
        startsAt: DateTime(2026, 11, 2, 18).toUtc(),
        endsAt: DateTime(2026, 11, 2, 19).toUtc(),
      );
      final later = (startsAt: DateTime(2026, 11, 3, 20).toUtc(), endsAt: DateTime(2026, 11, 4, 1).toUtc());
      expect(seriesTimes(summer, occurrence: winter, times: later, allDay: false), (
        startsAt: DateTime(2026, 10, 6, 20).toUtc(),
        endsAt: DateTime(2026, 10, 7, 1).toUtc(),
      ));
    });

    test("the series becomes one of whole days, and back", () {
      final wholeDay = (startsAt: DateTime.utc(2026, 12, 8), endsAt: null);
      final times = seriesTimes(series, occurrence: occurrence, times: wholeDay, allDay: true);
      expect(times, (startsAt: DateTime.utc(2026, 11, 3), endsAt: null));

      final days = series.copyWith(startsAt: DateTime.utc(2026, 11, 2), allDay: true)..endsAt = null;
      final day = days.copyWith(startsAt: DateTime.utc(2026, 12, 7));
      final evening = (startsAt: DateTime(2026, 12, 7, 18).toUtc(), endsAt: null);
      expect(seriesTimes(days, occurrence: day, times: evening, allDay: false), (
        startsAt: DateTime(2026, 11, 2, 18).toUtc(),
        endsAt: null,
      ));
    });
  });
}
