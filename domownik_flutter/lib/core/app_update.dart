import "dart:async";

import "package:flutter/foundation.dart";
import "package:flutter/services.dart";
import "package:flutter/widgets.dart";
import "package:in_app_update/in_app_update.dart";

import "logger.dart";
import "windows_update.dart";

/// In-app updates: Google Play on Android, [WindowsUpdate] on Windows. On iOS and macOS TestFlight does it.
///
/// Android, flexible flow: on start, when Play has a newer build, it asks the user and downloads it in the background while
/// the app keeps working. The downloaded build is installed the next time the app goes to the background, so nobody
/// loses a half-filled form; one still waiting from an earlier run is installed right away. Never fails the caller:
/// a build not installed from Play (debug, sideloaded APK) just logs.
abstract class AppUpdate {
  static var _downloaded = false;
  static AppLifecycleListener? _lifecycle;

  static bool get _supported => kReleaseMode && !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  static Future<void> start() async {
    if (kReleaseMode && !kIsWeb && defaultTargetPlatform == TargetPlatform.windows) return WindowsUpdate.start();
    if (!_supported) return;
    try {
      final info = await InAppUpdate.checkForUpdate();
      if (info.installStatus == InstallStatus.downloaded) {
        await InAppUpdate.completeFlexibleUpdate();
        return;
      }
      if (info.updateAvailability != UpdateAvailability.updateAvailable || !info.flexibleUpdateAllowed) return;
      _lifecycle ??= AppLifecycleListener(onHide: () => unawaited(_install()));
      final result = await InAppUpdate.startFlexibleUpdate();
      _downloaded = result == AppUpdateResult.success;
    } on PlatformException catch (e, stackTrace) {
      appLogger.warning("In-app update is not available", e, stackTrace);
    }
  }

  static Future<void> _install() async {
    if (!_downloaded) return;
    _downloaded = false;
    try {
      await InAppUpdate.completeFlexibleUpdate();
    } on PlatformException catch (e, stackTrace) {
      appLogger.warning("Could not install the downloaded update", e, stackTrace);
    }
  }
}
