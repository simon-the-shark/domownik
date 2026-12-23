import "package:clock/clock.dart";
import "package:domownik/features/trips/widgets/trip_card.dart";
import "package:domownik/i18n/strings.g.dart";
import "package:domownik_client/domownik_client.dart";
import "package:flutter/widgets.dart";
import "package:flutter_test/flutter_test.dart";
import "package:spot/spot.dart";

import "../../../testing/fake_household.dart";
import "../../../testing/pump_app.dart";

void main() {
  testWidgets("a missing packing list is mentioned until the trip is over", (tester) async {
    final trip = Trip(
      title: "Góry",
      startsOn: DateTime.utc(2026, 12, 4),
      endsOn: DateTime.utc(2026, 12, 6),
      createdAt: DateTime.utc(2026),
    );
    Future<void> pumpOn(DateTime now) => withClock(
      Clock.fixed(now),
      () => pumpApp(
        tester,
        TripCard(
          view: (trip: trip, start: DateTime(2026, 12, 4), end: DateTime(2026, 12, 6), event: null),
          memberId: null,
          onTap: () {},
        ),
        overrides: widgetTestOverrides(),
      ),
    );
    await pumpOn(DateTime(2026, 12, 6, 20));
    spotText(t.trips.notStarted).existsOnce();
    await tester.pumpWidget(const SizedBox.shrink());
    await pumpOn(DateTime(2026, 12, 7, 8));
    spotText("Góry").existsOnce();
    spotText(t.trips.notStarted).doesNotExist();
  });
}
