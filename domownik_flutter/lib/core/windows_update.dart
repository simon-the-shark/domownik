import "dart:async";
import "dart:ui";

import "package:auto_updater/auto_updater.dart";
import "package:flutter/services.dart";

import "../config/app_update_config.dart";
import "logger.dart";

/// Updates of the Windows app: WinSparkle looks for a new version among the GitHub releases, asks the person, downloads
/// the installer and checks its signature against the key in `windows/runner/Runner.rc`. The installer closes what is
/// left of the app and opens the new version (`windows/installer/domownik.iss`).
class WindowsUpdate with UpdaterListener {
  WindowsUpdate._();

  static final _listener = WindowsUpdate._();

  static Future<void> start() async {
    try {
      autoUpdater.addListener(_listener);
      await autoUpdater.setScheduledCheckInterval(AppUpdateConfig.checkInterval.inSeconds);
      await autoUpdater.setFeedURL(AppUpdateConfig.windowsFeedUrl);
    } on Object catch (error, stackTrace) {
      // A missing library is an Error, and no update is worth an app that does not start.
      appLogger.warning("Updates are not available", error, stackTrace);
    }
  }

  /// The installer is running and waits for the app to close.
  @override
  void onUpdaterBeforeQuitForUpdate(AppcastItem? appcastItem) =>
      unawaited(ServicesBinding.instance.exitApplication(AppExitType.required));

  @override
  void onUpdaterError(UpdaterError? error) => appLogger.warning("Could not update the app: ${error?.message}");

  @override
  void onUpdaterCheckingForUpdate(Appcast? appcast) {}

  @override
  void onUpdaterUpdateAvailable(AppcastItem? appcastItem) => appLogger.info("A new version is available");

  @override
  void onUpdaterUpdateNotAvailable(UpdaterError? error) {}

  @override
  void onUpdaterUpdateDownloaded(AppcastItem? appcastItem) {}
}
