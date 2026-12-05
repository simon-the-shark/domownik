import "package:clock/clock.dart";
import "package:domownik/features/today/today.dart";
import "package:domownik/i18n/strings.g.dart";
import "package:domownik/providers/active_deadlines_provider.dart";
import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter_test/flutter_test.dart";
import "package:spot/spot.dart";

import "../../../testing/fake_household.dart";
import "../../../testing/pump_app.dart";

void main() {
  testWidgets("shows the next deadline and opens modules", (tester) async {
    usePhoneSize(tester);
    var recipes = 0;
    var deadlines = 0;
    await withClock(Clock.fixed(DateTime(2026, 12, 5, 9)), () async {
      await pumpApp(
        tester,
        TodayScreen(onOpenRecipes: () => recipes++, onOpenDeadlines: () => deadlines++),
        overrides: [
          ...widgetTestOverrides(),
          activeDeadlinesProvider.overrideWith(
            (ref) => Stream.value(
              [
                Deadline(
                  title: "Przegląd auta",
                  type: DeadlineType.carInspection,
                  dueOn: DateTime.utc(2026, 12, 8),
                  repeat: DeadlineRepeat.yearly,
                  createdAt: DateTime.utc(2026),
                ),
              ].lock,
            ),
          ),
        ],
      );
      await tester.pump();

      spot<TodayScreen>().spotText(t.today.title).existsOnce();
      spotText("Przegląd auta · 8 grudnia").existsOnce();
      spotText(t.common.inDays(n: 3)).existsOnce();
      await act.tap(spotText(t.today.modules.recipes));
      await act.tap(spotText(t.today.modules.deadlines));
      expect((recipes, deadlines), (1, 1));
    });
  });
}
