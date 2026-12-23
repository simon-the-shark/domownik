import "package:domownik/i18n/strings.g.dart";
import "package:domownik/providers/settings_provider.dart";
import "package:flutter_test/flutter_test.dart";
import "package:material_ui/material_ui.dart";
import "package:shared_preferences/shared_preferences.dart";

import "../testing/create_container.dart";

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test("follows the system theme and the phone's language by default", () {
    final container = createContainer();

    expect(container.read(settingsProvider).themeMode, ThemeMode.system);
    expect(container.read(settingsProvider).followDevice, isTrue);
  });

  test("setThemeMode updates the theme mode and stores it", () async {
    final container = createContainer();

    await container.read(settingsProvider.notifier).setThemeMode(ThemeMode.dark);

    expect(container.read(settingsProvider).themeMode, ThemeMode.dark);
    expect((await loadStoredSettings()).themeMode, ThemeMode.dark);
  });

  test("the packing list filter is off by default and stored once turned on", () async {
    final container = createContainer();
    expect((await loadStoredSettings()).packingOnlyLeft, isFalse);

    await container.read(settingsProvider.notifier).setPackingOnlyLeft(enabled: true);

    expect(container.read(settingsProvider).packingOnlyLeft, isTrue);
    expect((await loadStoredSettings()).packingOnlyLeft, isTrue);
  });

  test("a language picked by hand is stored; null goes back to the phone", () async {
    final container = createContainer();
    final notifier = container.read(settingsProvider.notifier);

    await notifier.setLocale(AppLocale.en);
    expect(container.read(settingsProvider), isA<Settings>().having((s) => s.followDevice, "followDevice", isFalse));
    expect((await loadStoredSettings()).locale, AppLocale.en);

    await notifier.setLocale(null);
    expect(container.read(settingsProvider).followDevice, isTrue);
    expect((await loadStoredSettings()).followDevice, isTrue);
    await LocaleSettings.setLocale(AppLocale.pl);
  });
}
