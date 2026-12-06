import "package:flutter/services.dart";
import "package:wakelock_plus/wakelock_plus.dart";

import "logger.dart";

/// Keeping the screen on (cooking mode, board mode). Never fails the caller: a platform without support just logs.
abstract class ScreenAwake {
  /// Hides the status and navigation bars (board mode); a swipe from the edge shows them for a moment.
  static Future<void> fullScreen({required bool enabled}) async {
    try {
      await SystemChrome.setEnabledSystemUIMode(enabled ? SystemUiMode.immersiveSticky : SystemUiMode.edgeToEdge);
    } on PlatformException catch (e, stackTrace) {
      appLogger.warning("Full screen failed", e, stackTrace);
    }
  }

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
