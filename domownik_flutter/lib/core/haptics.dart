// Scaffolding from AGENTS.md, used by the first features. Remove this line once something imports it.
// ignore_for_file: unused-files, unused-code
import "dart:async";

import "package:flutter/services.dart";

/// The only way to fire haptics. Wrap user-interaction callbacks with one of these.
abstract class AppHaptics {
  static VoidCallback wrapperLight(VoidCallback callback) => _wrap(HapticFeedback.lightImpact, callback);

  static VoidCallback wrapperMedium(VoidCallback callback) => _wrap(HapticFeedback.mediumImpact, callback);

  static VoidCallback wrapperSelection(VoidCallback callback) => _wrap(HapticFeedback.selectionClick, callback);

  static VoidCallback _wrap(Future<void> Function() haptic, VoidCallback callback) => () {
    unawaited(haptic());
    callback();
  };
}
