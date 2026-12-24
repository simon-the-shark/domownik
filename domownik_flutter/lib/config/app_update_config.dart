/// In-app updates on Windows (core/windows_update.dart). The other stores update the app themselves.
abstract class AppUpdateConfig {
  /// The list of versions, attached to every GitHub release by `.github/workflows/deploy_windows.yaml`.
  static const windowsFeedUrl = "https://github.com/simon-the-shark/domownik/releases/latest/download/appcast.xml";

  /// How often to look for a new version, also while the app stays open.
  static const checkInterval = Duration(hours: 6);
}
