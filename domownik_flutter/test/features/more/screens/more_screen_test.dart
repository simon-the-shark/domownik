import "package:domownik/features/more/more.dart";
import "package:domownik/i18n/strings.g.dart";
import "package:flutter_test/flutter_test.dart";
import "package:spot/spot.dart";

import "../../../testing/fake_household.dart";
import "../../../testing/pump_app.dart";

void main() {
  testWidgets("opens the modules, the inbox and the settings", (tester) async {
    final opened = <String>[];
    await pumpApp(
      tester,
      MoreScreen(
        onOpenRecipes: () => opened.add("recipes"),
        onOpenMedicine: () => opened.add("medicine"),
        onOpenTrips: () => opened.add("trips"),
        onOpenNotes: () => opened.add("notes"),
        onOpenDeadlines: () => opened.add("deadlines"),
        onOpenCharges: () => opened.add("charges"),
        onOpenApartment: () => opened.add("apartment"),
        onOpenReport: () => opened.add("report"),
        onOpenInbox: () => opened.add("inbox"),
        onOpenSettings: () => opened.add("settings"),
      ),
      overrides: widgetTestOverrides(),
    );

    spot<MoreScreen>().spotText(t.more.title).existsOnce();
    await act.tap(spotText(t.more.modules.medicine));
    await act.tap(spotText(t.more.modules.charges));
    await act.tap(spotText(t.more.modules.notes));
    await act.tap(spotText(t.more.modules.apartment));
    await act.tap(spotText(t.more.modules.inbox));
    await act.tap(spotText(t.more.modules.settings));
    expect(opened, ["medicine", "charges", "notes", "apartment", "inbox", "settings"]);
  });
}
