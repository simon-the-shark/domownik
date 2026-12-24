import "package:domownik/features/trips/models/trip_form.dart";
import "package:domownik/features/trips/utils/trip_row.dart";
import "package:domownik_client/domownik_client.dart";
import "package:flutter_test/flutter_test.dart";

void main() {
  final (start, end) = (DateTime(2026, 12, 10), DateTime(2026, 12, 12));
  Trip before({TripWeatherSource? source}) => Trip(
    title: "Góry",
    destination: "Zakopane",
    startsOn: DateTime.utc(2026, 12),
    endsOn: DateTime.utc(2026, 12, 2),
    weatherSource: source,
    weatherUpdatedAt: DateTime.utc(2026, 11, 30),
    createdAt: DateTime.utc(2026),
  );
  Trip row(Trip? trip, String destination, {bool linked = true}) => tripRow(
    trip,
    form: TripForm(title: "Góry", destination: destination),
    start: start,
    end: end,
    linked: linked,
  );

  test("the days come from the form, or stay with a trip linked to an event", () {
    expect(row(before(), "Zakopane", linked: false).startsOn, DateTime.utc(2026, 12, 10));
    expect(row(before(), "Zakopane").startsOn, DateTime.utc(2026, 12));
  });

  test("a new place or new days need new weather, unless it was set by hand", () {
    expect(row(before(), "Zakopane").weatherUpdatedAt, isNotNull);
    expect(row(before(), "Szczyrk").weatherUpdatedAt, isNull);
    expect(row(before(), "Zakopane", linked: false).weatherUpdatedAt, isNull);
    expect(row(before(source: TripWeatherSource.manual), "Szczyrk").weatherUpdatedAt, isNotNull);
  });
}
