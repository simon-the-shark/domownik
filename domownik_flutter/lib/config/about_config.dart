/// Settings → about: the version card, its hidden log viewer and the licenses.
abstract class AboutConfig {
  /// Taps on the version number that open the app's logs.
  static const tapsToLogs = 15;

  /// From this many taps on, a hint counts down the remaining ones.
  static const tapsHintFrom = 10;

  /// A pause this long between taps starts the count over.
  static const tapPause = Duration(seconds: 2);

  /// The newest entries the log viewer shows (Talker keeps up to 1000).
  static const maxLogEntries = 500;
}
