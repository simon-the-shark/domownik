import "package:domownik/utils/google_event_mapping.dart";
import "package:domownik/utils/recurrence.dart";
import "package:domownik_client/domownik_client.dart";
import "package:flutter_test/flutter_test.dart";

void main() {
  final monday = DateTime(2026, 12, 7, 18);

  List<DateTime> starts(String rule, {DateTime? start, int days = 28}) =>
      occurrenceStarts(rule, start ?? monday, DateTime(2026, 12), DateTime(2026, 12, 7 + days)).toList();

  test("weekly, with interval, by day and with a count", () {
    expect(starts("RRULE:FREQ=WEEKLY"), [
      for (final day in [7, 14, 21, 28]) DateTime(2026, 12, day, 18),
    ]);
    expect(starts("RRULE:FREQ=WEEKLY;INTERVAL=2"), [DateTime(2026, 12, 7, 18), DateTime(2026, 12, 21, 18)]);
    expect(starts("RRULE:FREQ=WEEKLY;BYDAY=MO,TH;COUNT=3"), [
      DateTime(2026, 12, 7, 18),
      DateTime(2026, 12, 10, 18),
      DateTime(2026, 12, 14, 18),
    ]);
  });

  test("daily until, exdates, monthly skipping short months", () {
    expect(starts("RRULE:FREQ=DAILY;UNTIL=20261209T235959Z\nEXDATE:20261208T180000", days: 7), [
      DateTime(2026, 12, 7, 18),
      DateTime(2026, 12, 9, 18),
    ]);
    expect(occurrenceStarts("RRULE:FREQ=MONTHLY", DateTime(2027, 1, 31), DateTime(2027), DateTime(2027, 5)).toList(), [
      DateTime(2027, 1, 31),
      DateTime(2027, 3, 31),
    ]);
  });

  group("days of the month", () {
    List<DateTime> days(String rule, DateTime start, DateTime to) => occurrenceStarts(rule, start, start, to).toList();

    test("the second Monday and the last Friday", () {
      expect(days("RRULE:FREQ=MONTHLY;BYDAY=2MO", DateTime(2026, 12, 14, 18), DateTime(2027, 4)), [
        DateTime(2026, 12, 14, 18),
        DateTime(2027, 1, 11, 18),
        DateTime(2027, 2, 8, 18),
        DateTime(2027, 3, 8, 18),
      ]);
      expect(days("RRULE:FREQ=MONTHLY;BYDAY=-1FR;COUNT=3", DateTime(2026, 12, 25), DateTime(2028)), [
        DateTime(2026, 12, 25),
        DateTime(2027, 1, 29),
        DateTime(2027, 2, 26),
      ]);
    });

    test("numbered days, the last day and the first working day", () {
      expect(days("RRULE:FREQ=MONTHLY;BYMONTHDAY=1,15", DateTime(2026, 12, 15), DateTime(2027, 2)), [
        DateTime(2026, 12, 15),
        DateTime(2027),
        DateTime(2027, 1, 15),
      ]);
      expect(days("RRULE:FREQ=MONTHLY;BYMONTHDAY=-1", DateTime(2026, 12, 31), DateTime(2027, 3)), [
        DateTime(2026, 12, 31),
        DateTime(2027, 1, 31),
        DateTime(2027, 2, 28),
      ]);
      expect(days("RRULE:FREQ=MONTHLY;BYDAY=MO,TU,WE,TH,FR;BYSETPOS=1", DateTime(2026, 12), DateTime(2027, 3)), [
        DateTime(2026, 12),
        DateTime(2027),
        DateTime(2027, 2),
      ]);
    });

    test("yearly in a month, also on 29 February", () {
      expect(days("RRULE:FREQ=YEARLY;BYMONTH=5;BYDAY=2SU", DateTime(2026, 5, 10), DateTime(2028, 6)), [
        DateTime(2026, 5, 10),
        DateTime(2027, 5, 9),
        DateTime(2028, 5, 14),
      ]);
      expect(days("RRULE:FREQ=YEARLY", DateTime(2024, 2, 29), DateTime(2030)), [
        DateTime(2024, 2, 29),
        DateTime(2028, 2, 29),
      ]);
    });

    test("a day that never comes ends, and a rule not understood shows only its first day", () {
      expect(days("RRULE:FREQ=YEARLY;BYMONTH=2;BYMONTHDAY=31", DateTime(2026, 2), DateTime(2030)), isEmpty);
      expect(days("RRULE:FREQ=YEARLY;BYDAY=20MO", DateTime(2026, 5, 18), DateTime(2030)), [DateTime(2026, 5, 18)]);
      expect(days("RRULE:FREQ=DAILY;BYHOUR=8,20", DateTime(2026, 5, 18, 8), DateTime(2026, 6)), [
        DateTime(2026, 5, 18, 8),
      ]);
    });
  });

  test("simple rules round-trip; complex ones are not simple", () {
    expect(frequencyOf(recurrenceOf(RepeatFrequency.monthly)), RepeatFrequency.monthly);
    expect(frequencyOf("RRULE:FREQ=WEEKLY;WKST=MO;BYDAY=TU"), RepeatFrequency.weekly);
    expect(frequencyOf("RRULE:FREQ=WEEKLY;BYDAY=MO,TH"), isNull);
    expect(frequencyOf("RRULE:FREQ=WEEKLY;INTERVAL=2"), isNull);
    expect(frequencyOf(null), isNull);
  });

  test("the weekdays of a weekly rule move with the series", () {
    expect(shiftWeekdays("RRULE:FREQ=WEEKLY;BYDAY=TU,SU", 1), "RRULE:FREQ=WEEKLY;BYDAY=WE,MO");
    expect(shiftWeekdays("RRULE:FREQ=WEEKLY;BYDAY=MO", -1), "RRULE:FREQ=WEEKLY;BYDAY=SU");
    expect(shiftWeekdays("RRULE:FREQ=MONTHLY;BYDAY=2MO", 1), "RRULE:FREQ=MONTHLY;BYDAY=2MO");
    expect(shiftWeekdays("RRULE:FREQ=WEEKLY", 3), "RRULE:FREQ=WEEKLY");
  });

  test("two people's copies of one series have their own changed days, two rows for one day show the newer", () {
    CalendarEvent series(int id, UuidValue member) => CalendarEvent(
      id: UuidValue.fromString("01938a2c-7b1e-7c3d-9f00-0123456789a$id"),
      title: "Trening",
      startsAt: monday.toUtc(),
      allDay: false,
      memberId: member,
      googleEventId: "training1",
      recurrence: "RRULE:FREQ=WEEKLY",
      createdAt: DateTime.utc(2026),
    );
    final me = UuidValue.fromString("01938a2c-7b1e-7c3d-9f00-000000000001");
    final other = UuidValue.fromString("01938a2c-7b1e-7c3d-9f00-000000000002");
    CalendarEvent day(String title, {required int updated, bool cancelled = false}) => CalendarEvent(
      title: title,
      startsAt: monday.toUtc(),
      allDay: false,
      memberId: me,
      recurringEventId: "training1",
      originalStartsAt: monday.toUtc(),
      cancelled: cancelled,
      updatedAt: DateTime.utc(2026, 1, updated),
      createdAt: DateTime.utc(2026),
    );

    final shown = expandEvents(
      [series(1, me), series(2, other), day("Później", updated: 2), day("", updated: 1, cancelled: true)],
      monday,
      monday.add(const Duration(days: 1)),
    );
    expect(shown.map((event) => (event.title, event.memberId)), [("Trening", other), ("Później", me)]);
  });

  test("expandEvents unfolds series, applies changed and cancelled days", () {
    final series = CalendarEvent(
      id: UuidValue.fromString("01938a2c-7b1e-7c3d-9f00-0123456789ab"),
      title: "Basen",
      startsAt: monday.toUtc(),
      endsAt: monday.add(const Duration(hours: 1)).toUtc(),
      allDay: false,
      recurrence: "RRULE:FREQ=WEEKLY",
      createdAt: DateTime.utc(2026),
    );
    final seriesId = googleIdOf(series.id!);
    final moved = CalendarEvent(
      title: "Basen (później)",
      startsAt: DateTime(2026, 12, 14, 20).toUtc(),
      allDay: false,
      recurringEventId: seriesId,
      originalStartsAt: DateTime(2026, 12, 14, 18).toUtc(),
      createdAt: DateTime.utc(2026),
    );
    final skipped = CalendarEvent(
      title: "",
      startsAt: DateTime(2026, 12, 21, 18).toUtc(),
      allDay: false,
      recurringEventId: seriesId,
      originalStartsAt: DateTime(2026, 12, 21, 18).toUtc(),
      cancelled: true,
      createdAt: DateTime.utc(2026),
    );
    final orphan = moved.copyWith(recurringEventId: "gone");

    final shown = expandEvents([series, moved, skipped, orphan], DateTime(2026, 12), DateTime(2026, 12, 29));
    expect(shown.map((e) => (e.title, e.startsAt.toLocal())), [
      ("Basen", DateTime(2026, 12, 7, 18)),
      ("Basen", DateTime(2026, 12, 28, 18)),
      ("Basen (później)", DateTime(2026, 12, 14, 20)),
    ]);
    expect(shown.first.endsAt?.toLocal(), DateTime(2026, 12, 7, 19));
    expect(shown.first.originalStartsAt, isNotNull);
  });

  test("expandEvents keeps a multi-day all-day series its length in days", () {
    final series = CalendarEvent(
      id: UuidValue.fromString("01938a2c-7b1e-7c3d-9f00-0123456789ac"),
      title: "Weekend",
      startsAt: DateTime.utc(2026, 10, 24),
      endsAt: DateTime.utc(2026, 10, 26),
      allDay: true,
      recurrence: "RRULE:FREQ=WEEKLY",
      createdAt: DateTime.utc(2026),
    );
    // The last Sunday of October moves the clocks back in Poland; the occurrence must still end on a Monday.
    final shown = expandEvents([series], DateTime(2026, 10, 20), DateTime(2026, 11, 2));
    expect(shown.map((e) => (e.startsAt, e.endsAt)), [
      (DateTime.utc(2026, 10, 24), DateTime.utc(2026, 10, 26)),
      (DateTime.utc(2026, 10, 31), DateTime.utc(2026, 11, 2)),
    ]);
  });
}
