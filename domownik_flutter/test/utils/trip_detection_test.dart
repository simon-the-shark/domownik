import "package:domownik/utils/trip_detection.dart";
import "package:domownik_client/domownik_client.dart";
import "package:flutter_test/flutter_test.dart";

CalendarEvent _event(String title, {DateTime? endsAt, bool allDay = true, bool busyOnly = false}) => CalendarEvent(
  title: title,
  startsAt: DateTime.utc(2026, 12, 20),
  endsAt: endsAt,
  allDay: allDay,
  busyOnly: busyOnly,
  createdAt: DateTime.utc(2026, 12),
);

void main() {
  test("a multi-day event is a trip", () {
    final event = _event("Mama i tata", endsAt: DateTime.utc(2026, 12, 22));
    expect(looksLikeTrip(event), isTrue);
    expect(eventDays(event).end, DateTime(2026, 12, 22));
  });

  test("a one-day event is a trip when its title says so", () {
    expect(looksLikeTrip(_event("Wycieczka do Krakowa")), isTrue);
    expect(looksLikeTrip(_event("URLOP")), isTrue);
    expect(looksLikeTrip(_event("Dentysta")), isFalse);
    expect(looksLikeTrip(_event("Szlotowanie")), isFalse);
  });

  test("an evening past midnight is not a trip, a night away is", () {
    CalendarEvent evening(Duration length) => CalendarEvent(
      title: "Mama i tata",
      startsAt: DateTime(2026, 12, 31, 20).toUtc(),
      endsAt: DateTime(2026, 12, 31, 20).add(length).toUtc(),
      allDay: false,
      createdAt: DateTime.utc(2026, 12),
    );
    expect(looksLikeTrip(evening(const Duration(hours: 6))), isFalse);
    expect(looksLikeTrip(evening(const Duration(hours: 18))), isTrue);
  });

  test("the partner's private events are left out", () {
    expect(looksLikeTrip(_event("Zajęty", endsAt: DateTime.utc(2026, 12, 22), busyOnly: true)), isFalse);
  });
}
