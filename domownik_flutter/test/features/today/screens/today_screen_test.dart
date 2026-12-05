import "package:domownik/features/today/today.dart";
import "package:domownik/i18n/strings.g.dart";
import "package:flutter_test/flutter_test.dart";
import "package:spot/spot.dart";

import "../../../testing/pump_app.dart";

void main() {
  testWidgets("opens recipes from their tile", (tester) async {
    var opened = 0;
    await pumpApp(tester, TodayScreen(onOpenRecipes: () => opened++));

    spot<TodayScreen>().spotText(t.today.title).existsOnce();
    await act.tap(spotText(t.today.modules.recipes));
    expect(opened, 1);
  });
}
