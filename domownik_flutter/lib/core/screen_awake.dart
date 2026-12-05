import "package:flutter/services.dart";
import "package:wakelock_plus/wakelock_plus.dart";

import "logger.dart";

/// Keeping the screen on (cooking mode). Never fails the caller: a platform without support just logs.
abstract class ScreenAwake {
  static Future<void> keepOn({required bool enabled}) async {
    try {
      await WakelockPlus.toggle(enable: enabled);
    } on MissingPluginException catch (e, stackTrace) {
      appLogger.warning("Wakelock is not available here", e, stackTrace);
    } on PlatformException catch (e, stackTrace) {
      appLogger.warning("Wakelock failed", e, stackTrace);
    }
  }
}
