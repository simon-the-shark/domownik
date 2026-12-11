import "package:domownik/config/about_config.dart";
import "package:domownik/features/settings/settings.dart";
import "package:domownik/i18n/strings.g.dart";
import "package:domownik/providers/app_version_provider.dart";
import "package:domownik/providers/settings_provider.dart";
import "package:flutter/widgets.dart";
import "package:flutter_test/flutter_test.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:material_ui/material_ui.dart" show ThemeMode;
import "package:shared_preferences/shared_preferences.dart";
import "package:spot/spot.dart";

import "../../../testing/fake_household.dart";
import "../../../testing/pump_app.dart";

final _version = appVersionProvider.overrideWith((ref) => Future.syncValue((version: "0.1.2", build: "3")));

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
        onOpenLicenses: () => opened.add("licenses"),
        onOpenLogs: () => opened.add("logs"),
        connections: const [Text("mail card")],
      ),
      overrides: [...widgetTestOverrides(), _version],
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

  testWidgets("the version opens the logs after enough taps; the card opens about with the licenses", (tester) async {
    final opened = <String>[];
    await pumpApp(
      tester,
      SettingsScreen(
        onBack: () {},
        onOpenRatios: () {},
        onOpenBoard: () {},
        onOpenLicenses: () => opened.add("licenses"),
        onOpenLogs: () => opened.add("logs"),
      ),
      overrides: [...widgetTestOverrides(), _version],
    );
    final version = find.text(t.settings.about.short(version: "0.1.2", build: "3"));
    await tester.scrollUntilVisible(version, 200);
    await tester.pumpAndSettle();

    for (var i = 1; i < AboutConfig.tapsToLogs; i++) {
      await tester.tap(version);
      await tester.pump();
    }
    expect(opened, isEmpty);
    await tester.tap(version);
    await tester.pump();
    expect(opened, ["logs"]);

    await tester.tap(find.text(t.settings.about.hint));
    await tester.pumpAndSettle();
    spotText(t.settings.about.versionLabel(version: "0.1.2", build: "3")).existsOnce();
    await act.tap(spotText(t.settings.about.licenses));
    await tester.pumpAndSettle();
    expect(opened, ["logs", "licenses"]);
    // The countdown hint's timer.
    await tester.pump(AboutConfig.tapPause);
  });
}
