import "package:freezed_annotation/freezed_annotation.dart";
import "package:material_ui/material_ui.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";
import "package:shared_preferences/shared_preferences.dart";

import "../core/haptics.dart";
import "../i18n/strings.g.dart";

part "settings_provider.freezed.dart";
part "settings_provider.g.dart";

@freezed
abstract class Settings with _$Settings {
  const factory Settings({
    @Default(ThemeMode.system) ThemeMode themeMode,
    @Default(AppLocale.pl) AppLocale locale,

    /// False once the language was picked by hand; the phone's language is used until then.
    @Default(true) bool followDevice,

    /// Light vibrations on taps; some people find them annoying.
    @Default(true) bool haptics,

    /// Photos may go to the assistant on the server (Gemini) to fill the forms.
    @Default(true) bool assistant,

    /// The "Zadania" home-screen widget lists tasks without a due date too.
    @Default(true) bool widgetUndatedTasks,

    /// Packing lists show only the lines still to pack.
    @Default(false) bool packingOnlyLeft,
  }) = _Settings;
}

const _themeKey = "settings.theme";
const _localeKey = "settings.locale";
const _hapticsKey = "settings.haptics";
// The name from when the assistant ran on the phone: whoever turned it off keeps it off.
const _assistantKey = "settings.aiReview";
const _widgetUndatedTasksKey = "settings.widgetUndatedTasks";
const _packingOnlyLeftKey = "settings.packingOnlyLeft";

/// What was stored on this phone, read once in `app/bootstrap.dart` before the first frame (applies the language
/// too). Without a stored language the phone's language stays.
Future<Settings> loadStoredSettings() async {
  final prefs = await SharedPreferences.getInstance();
  final theme = ThemeMode.values.asNameMap()[prefs.getString(_themeKey)] ?? ThemeMode.system;
  final locale = AppLocale.values.asNameMap()[prefs.getString(_localeKey)];
  if (locale != null) await LocaleSettings.setLocale(locale);
  final haptics = prefs.getBool(_hapticsKey) ?? true;
  AppHaptics.enabled = haptics;
  return Settings(
    themeMode: theme,
    locale: LocaleSettings.currentLocale,
    followDevice: locale == null,
    haptics: haptics,
    assistant: prefs.getBool(_assistantKey) ?? true,
    widgetUndatedTasks: prefs.getBool(_widgetUndatedTasksKey) ?? true,
    packingOnlyLeft: prefs.getBool(_packingOnlyLeftKey) ?? false,
  );
}

/// The settings [loadStoredSettings] read; overridden in bootstrap, defaults in tests.
@Riverpod(keepAlive: true)
Settings storedSettings(Ref ref) => Settings(locale: LocaleSettings.currentLocale);

/// App-wide user preferences, kept on this phone. The locale is changed only through [setLocale].
@Riverpod(keepAlive: true)
class SettingsNotifier extends _$SettingsNotifier {
  @override
  Settings build() => ref.read(storedSettingsProvider);

  Future<void> setThemeMode(ThemeMode themeMode) async {
    state = state.copyWith(themeMode: themeMode);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_themeKey, themeMode.name);
  }

  Future<void> setHaptics({required bool enabled}) async {
    AppHaptics.enabled = enabled;
    state = state.copyWith(haptics: enabled);
    await _storeFlag(_hapticsKey, enabled);
  }

  Future<void> setAssistant({required bool enabled}) async {
    state = state.copyWith(assistant: enabled);
    await _storeFlag(_assistantKey, enabled);
  }

  Future<void> setWidgetUndatedTasks({required bool enabled}) async {
    state = state.copyWith(widgetUndatedTasks: enabled);
    await _storeFlag(_widgetUndatedTasksKey, enabled);
  }

  Future<void> setPackingOnlyLeft({required bool enabled}) async {
    state = state.copyWith(packingOnlyLeft: enabled);
    await _storeFlag(_packingOnlyLeftKey, enabled);
  }

  Future<void> _storeFlag(String key, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, value);
  }

  /// A language picked by hand; null goes back to the phone's language.
  Future<void> setLocale(AppLocale? locale) async {
    final prefs = await SharedPreferences.getInstance();
    if (locale == null) {
      await prefs.remove(_localeKey);
      final device = await LocaleSettings.useDeviceLocale();
      state = state.copyWith(locale: device, followDevice: true);
      return;
    }
    await LocaleSettings.setLocale(locale);
    await prefs.setString(_localeKey, locale.name);
    state = state.copyWith(locale: locale, followDevice: false);
  }
}
