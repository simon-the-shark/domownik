import "package:clock/clock.dart";
import "package:domownik_client/domownik_client.dart";

import "../../../utils/dates.dart";
import "../models/trip_view.dart";

/// Fake trips rendered under the skeleton while the real ones load.
List<TripView> get tripsScreenFixture {
  final now = clock.now().toUtc();
  return [
    for (final (index, title) in ["Zakopane", "Gdańsk"].indexed)
      (
        trip: Trip(title: title, startsOn: now, endsOn: now, destination: title, createdAt: now),
        start: addDays(today(), 7 + index * 30),
        end: addDays(today(), 10 + index * 30),
        event: null,
      ),
  ];
}
