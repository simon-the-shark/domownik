import "package:domownik/features/more/more.dart";
import "package:domownik/i18n/strings.g.dart";
import "package:flutter_test/flutter_test.dart";
import "package:spot/spot.dart";

import "../../../testing/pump_app.dart";

void main() {
  testWidgets("shows the title and opens the modules without a tab", (tester) async {
    final opened = <String>[];
    await pumpApp(
      tester,
      MoreScreen(
        onOpenRecipes: () => opened.add("recipes"),
        onOpenMedicine: () => opened.add("medicine"),
        onOpenDeadlines: () => opened.add("deadlines"),
        onOpenCharges: () => opened.add("charges"),
        onOpenReport: () => opened.add("report"),
      ),
    );

    spot<MoreScreen>().spotText(t.more.title).existsOnce();
    await act.tap(spotText(t.more.modules.medicine));
    await act.tap(spotText(t.more.modules.charges));
    expect(opened, ["medicine", "charges"]);
  });
}
