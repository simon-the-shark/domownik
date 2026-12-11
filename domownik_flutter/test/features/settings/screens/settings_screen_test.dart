import "package:domownik/features/settings/settings.dart";
import "package:domownik/i18n/strings.g.dart";
import "package:domownik/providers/settings_provider.dart";
import "package:flutter/widgets.dart";
import "package:flutter_test/flutter_test.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:material_ui/material_ui.dart" show ThemeMode;
import "package:shared_preferences/shared_preferences.dart";
import "package:spot/spot.dart";

import "../../../testing/fake_household.dart";
import "../../../testing/pump_app.dart";

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets("shows the household, connections and board mode; changes the theme", (tester) async {
    final opened = <String>[];
    await pumpApp(
      tester,
      SettingsScreen(
        onBack: () => opened.add("back"),
        onOpenRatios: () => opened.add("ratios"),
        onOpenBoard: () => opened.add("board"),
        connections: const [Text("mail card")],
      ),
      overrides: widgetTestOverrides(),
    );

    spot<SettingsScreen>().spotText(t.settings.title).existsOnce();
    spotText("Dom").existsOnce();
    spotText("mail card").existsOnce();
    // Szymon and Ola settle; there is room to invite more people.
    spotText(t.settings.household.inviteMore(a: "Szymon", b: "Ola")).existsOnce();
    spotText(t.settings.household.newInvite).existsOnce();

    await act.tap(spotText(t.settings.appearance.themeDark));
    final element = tester.element(find.byType(SettingsScreen));
    expect(ProviderScope.containerOf(element).read(settingsProvider).themeMode, ThemeMode.dark);

    await act.tap(spotText(t.settings.household.changeRatio));
    await tester.ensureVisible(find.text(t.settings.board.open));
    await tester.pumpAndSettle();
    await act.tap(spotText(t.settings.board.open));
    expect(opened, ["ratios", "board"]);
  });
}
