import "package:domownik/utils/google_event_mapping.dart";
import "package:domownik_client/domownik_client.dart";
import "package:flutter_test/flutter_test.dart";

void main() {
  final id = UuidValue.fromString("01938a2c-7b1e-7c3d-9f00-0123456789ab");

  test("app rows get Google ids from their UUID and back", () {
    expect(googleIdOf(id), "01938a2c7b1e7c3d9f000123456789ab");
    expect(rowIdOfGoogleId(googleIdOf(id)), id);
    expect(rowIdOfGoogleId("abc123_20261207"), isNull);
    expect(pulledRowId("dom", "abc"), pulledRowId("dom", "abc"));
    expect(pulledRowId("dom", "abc"), isNot(pulledRowId("primary", "abc")));
  });

  test("instance ids of occurrences", () {
    expect(instanceId("s1", DateTime.utc(2026, 12, 7, 17, 30), allDay: false), "s1_20261207T173000Z");
    expect(instanceId("s1", DateTime.utc(2026, 12, 7), allDay: true), "s1_20261207");
  });

  test("an all-day event spans its days with an exclusive end in Google", () {
    final json = eventToGoogle(
      CalendarEvent(
        id: id,
        title: "Wyjazd",
        startsAt: DateTime.utc(2026, 12, 24),
        endsAt: DateTime.utc(2026, 12, 26),
        allDay: true,
        recurrence: "RRULE:FREQ=YEARLY",
        createdAt: DateTime.utc(2026),
      ),
    );
    expect(json["start"], {"date": "2026-12-24"});
    expect(json["end"], {"date": "2026-12-27"});
    expect(json["recurrence"], ["RRULE:FREQ=YEARLY"]);

    final back = googleEventFrom({...json, "id": "x"});
    expect(back.allDay, isTrue);
    expect(back.startsAt, DateTime.utc(2026, 12, 24));
    expect(back.endsAt, DateTime.utc(2026, 12, 26));
  });

  test("a deadline is an all-day event in its colour with reminders", () {
    final json = deadlineToGoogle(
      Deadline(
        id: id,
        title: "OC auta",
        type: DeadlineType.carInsurance,
        dueOn: DateTime.utc(2027, 1, 15),
        repeat: DeadlineRepeat.yearly,
        createdAt: DateTime.utc(2026),
      ),
    );
    expect(json["start"], {"date": "2027-01-15"});
    expect(json["end"], {"date": "2027-01-16"});
    expect(json["colorId"], isNotNull);
    expect((json["reminders"]! as Map)["overrides"], hasLength(2));
  });

  test("reads timed and private events, and cancelled occurrences", () {
    final timed = googleEventFrom({
      "id": "g1",
      "summary": "Dentysta",
      "start": {"dateTime": "2026-12-07T10:00:00+01:00"},
      "end": {"dateTime": "2026-12-07T11:00:00+01:00"},
      "visibility": "private",
      "location": " ",
    });
    expect(timed.startsAt, DateTime.utc(2026, 12, 7, 9));
    expect(timed.endsAt, DateTime.utc(2026, 12, 7, 10));
    expect(timed.private, isTrue);
    expect(timed.place, isNull);

    final cancelled = googleEventFrom({
      "id": "s1_20261214T090000Z",
      "status": "cancelled",
      "recurringEventId": "s1",
      "originalStartTime": {"dateTime": "2026-12-14T10:00:00+01:00"},
    });
    expect(cancelled.cancelled, isTrue);
    expect(cancelled.originalStartsAt, DateTime.utc(2026, 12, 14, 9));
  });

  test("pending and overwritten parts", () {
    final synced = DateTime.utc(2026, 12);
    expect(pendingForGoogle(updatedAt: synced, syncedAt: synced), isFalse);
    expect(pendingForGoogle(updatedAt: synced.add(const Duration(minutes: 1)), syncedAt: synced), isTrue);
    expect(pendingForGoogle(), isTrue);
    final local = CalendarEvent(title: "A", startsAt: synced, allDay: false, createdAt: synced);
    final google = googleEventFrom({
      "id": "x",
      "summary": "B",
      "start": {"dateTime": synced.toIso8601String()},
    });
    expect(overwrittenParts(local, google), ["title"]);
  });
}
