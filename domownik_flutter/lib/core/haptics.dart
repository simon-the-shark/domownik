import "dart:async";

import "package:flutter/services.dart";

/// The only way to fire haptics. Wrap user-interaction callbacks with one of these.
/// [enabled] follows the "Haptyka" setting (`providers/settings_provider.dart`).
abstract class AppHaptics {
  /// Off when the person turned vibrations off in the settings.
  static var enabled = true;

  static VoidCallback wrapperLight(VoidCallback callback) => _wrap(HapticFeedback.lightImpact, callback);

  static VoidCallback wrapperMedium(VoidCallback callback) => _wrap(HapticFeedback.mediumImpact, callback);

  static VoidCallback wrapperSelection(VoidCallback callback) => _wrap(HapticFeedback.selectionClick, callback);

  /// Something finished on its own (the kitchen timer), without a tap to answer.
  static void alert() {
    if (enabled) unawaited(HapticFeedback.vibrate());
  }

  static VoidCallback _wrap(Future<void> Function() haptic, VoidCallback callback) => () {
    if (enabled) unawaited(haptic());
    callback();
  };
}
