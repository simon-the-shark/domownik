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

  test("simple rules round-trip; complex ones are not simple", () {
    expect(frequencyOf(recurrenceOf(RepeatFrequency.monthly)), RepeatFrequency.monthly);
    expect(frequencyOf("RRULE:FREQ=WEEKLY;BYDAY=MO"), isNull);
    expect(frequencyOf(null), isNull);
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
