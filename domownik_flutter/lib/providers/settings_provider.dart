import "package:freezed_annotation/freezed_annotation.dart";
import "package:material_ui/material_ui.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";

import "../i18n/strings.g.dart";

part "settings_provider.freezed.dart";
part "settings_provider.g.dart";

@freezed
abstract class Settings with _$Settings {
  const factory Settings({@Default(ThemeMode.system) ThemeMode themeMode, @Default(AppLocale.pl) AppLocale locale}) =
      _Settings;
}

/// App-wide user preferences. The locale is changed only through [setLocale].
@Riverpod(keepAlive: true)
class SettingsNotifier extends _$SettingsNotifier {
  @override
  Settings build() => Settings(locale: LocaleSettings.currentLocale);

  void setThemeMode(ThemeMode themeMode) => state = state.copyWith(themeMode: themeMode);

  Future<void> setLocale(AppLocale locale) async {
    await LocaleSettings.setLocale(locale);
    state = state.copyWith(locale: locale);
  }
}
