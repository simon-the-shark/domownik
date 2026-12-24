import "package:clock/clock.dart";
import "package:domownik/features/trips/api/trips_provider.dart";
import "package:domownik/features/trips/trips.dart";
import "package:domownik/i18n/strings.g.dart";
import "package:domownik/widgets/app_button.dart";
import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter/widgets.dart";
import "package:flutter_test/flutter_test.dart";
import "package:spot/spot.dart";

import "../../../testing/fake_household.dart";
import "../../../testing/pump_app.dart";

void main() {
  testWidgets("a suggested trip keeps its width on a small phone with large text", (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await withClock(Clock.fixed(DateTime(2026, 12, 20, 9)), () async {
      await pumpApp(
        tester,
        TripsScreen(onBack: () {}, onOpenTrip: (_) {}),
        window: const Size(320, 1500),
        overrides: [
          ...widgetTestOverrides(),
          tripsProvider.overrideWith((ref) => Stream.value(const IListConst([]))),
          tripSuggestionsProvider.overrideWith(
            (ref) => Stream.value(
              [
                CalendarEvent(
                  id: UuidValue.fromString("0193f3a2-0000-7000-8000-000000000001"),
                  title: "Wakacje w Chorwacji",
                  startsAt: DateTime.utc(2027, 1, 10),
                  endsAt: DateTime.utc(2027, 1, 20),
                  allDay: true,
                  createdAt: DateTime.utc(2026),
                ),
              ].lock,
            ),
          ),
        ],
      );
      await tester.pumpAndSettle();
      spotText("10–20 stycznia 2027 · ${t.trips.days(n: 11)}").existsOnce();
      final hint = tester.getRect(find.text(t.trips.suggestions.hint));
      expect(hint.width, greaterThan(200));
      final plan = tester.getRect(find.widgetWithText(AppButton, t.trips.suggestions.plan));
      expect(plan.top, greaterThanOrEqualTo(hint.bottom));
      spot<AppButton>().withChild(spotText(t.trips.suggestions.dismiss)).existsOnce();
    });
  });
}
