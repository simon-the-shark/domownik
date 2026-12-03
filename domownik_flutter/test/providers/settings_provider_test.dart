import "package:domownik/providers/settings_provider.dart";
import "package:flutter_test/flutter_test.dart";
import "package:material_ui/material_ui.dart";

import "../testing/create_container.dart";

void main() {
  test("follows the system theme by default", () {
    final container = createContainer();

    expect(container.read(settingsProvider).themeMode, ThemeMode.system);
  });

  test("setThemeMode updates the theme mode", () {
    final container = createContainer();

    container.read(settingsProvider.notifier).setThemeMode(ThemeMode.dark);

    expect(container.read(settingsProvider).themeMode, ThemeMode.dark);
  });
}
