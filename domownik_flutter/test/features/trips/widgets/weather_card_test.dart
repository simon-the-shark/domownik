import "package:domownik/features/trips/widgets/weather_card.dart";
import "package:domownik/i18n/strings.g.dart";
import "package:domownik_client/domownik_client.dart";
import "package:flutter_test/flutter_test.dart";
import "package:spot/spot.dart";

import "../../../testing/pump_app.dart";

void main() {
  testWidgets("hours outside are offered only for fetched weather", (tester) async {
    Future<void> pump(TripWeatherSource source) => pumpApp(
      tester,
      WeatherCard(
        trip: Trip(
          title: "Góry",
          startsOn: DateTime.utc(2026, 12, 4),
          endsOn: DateTime.utc(2026, 12, 6),
          weatherSource: source,
          createdAt: DateTime.utc(2026),
        ),
        days: 3,
        loading: false,
        onRefresh: () {},
        onSetManually: () {},
        onOutdoorHours: () {},
      ),
    );
    await pump(TripWeatherSource.forecast);
    spotText(t.trips.outdoor.change).existsOnce();
    await pump(TripWeatherSource.manual);
    spotText(t.trips.outdoor.change).doesNotExist();
  });
}
