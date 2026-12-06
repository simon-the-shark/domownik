import "package:clock/clock.dart";
import "package:domownik/features/today/today.dart";
import "package:domownik/i18n/strings.g.dart";
import "package:flutter/widgets.dart";
import "package:flutter_test/flutter_test.dart";
import "package:spot/spot.dart";

import "../../../testing/fake_household.dart";
import "../../../testing/pump_app.dart";

void main() {
  testWidgets("shows the clock, the calendar next to the overview on a landscape tablet, and exits", (tester) async {
    var exits = 0;
    await withClock(Clock.fixed(DateTime(2026, 12, 7, 18, 5)), () async {
      await pumpApp(
        tester,
        BoardScreen(
          onExit: () => exits++,
          onOpenRecipes: () {},
          onOpenDeadlines: () {},
          onOpenMedicine: () {},
          onOpenShopping: () {},
          onOpenSettlement: () {},
          onOpenReport: () {},
          calendarSlot: const Text("calendar slot"),
        ),
        overrides: widgetTestOverrides(),
      );
      tester.view
        ..physicalSize = const Size(2732, 2048)
        ..devicePixelRatio = 2;
      await tester.pump();
    });

    spotText("18:05").existsOnce();
    spotText("calendar slot").existsOnce();
    spotText(t.today.modules.recipes).existsOnce();
    await tester.tap(find.bySemanticsLabel(t.today.board.exit));
    expect(exits, 1);
  });
}
