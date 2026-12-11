import "package:domownik/features/trips/utils/trip_destination.dart";
import "package:domownik_client/domownik_client.dart";
import "package:flutter_test/flutter_test.dart";

void main() {
  final day = DateTime.utc(2026, 12, 20);
  Trip trip(String? destination) =>
      Trip(title: "Wyjazd", startsOn: day, endsOn: day, destination: destination, createdAt: day);
  CalendarEvent event(String? place) =>
      CalendarEvent(title: "Wyjazd", startsAt: day, endsAt: day, allDay: true, place: place, createdAt: day);

  test("the trip's own destination wins, else the event's place, blanks don't count", () {
    expect(tripDestination((trip: trip(" Zakopane "), start: day, end: day, event: event("Gdańsk"))), "Zakopane");
    expect(tripDestination((trip: trip("  "), start: day, end: day, event: event("Gdańsk"))), "Gdańsk");
    expect(tripDestination((trip: trip(null), start: day, end: day, event: null)), isNull);
    expect(tripDestination((trip: trip(""), start: day, end: day, event: event(" "))), isNull);
  });
}
