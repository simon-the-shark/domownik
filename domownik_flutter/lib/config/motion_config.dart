import "package:flutter/widgets.dart";
import "package:motor/motor.dart";

/// Durations and motion presets (docs/design/design-system.md → Ruch).
abstract class MotionConfig {
  /// Check, toggle, press.
  static const snappy = CupertinoMotion.snappy();

  /// Checked item sliding down, bottom sheet, expanding rows.
  static const smooth = CupertinoMotion.smooth();

  /// Scale of a pressed element.
  static const pressedScale = 0.97;

  /// Item added by the other person, snackbar enter.
  static const enter = Duration(milliseconds: 200);

  /// Tick drawn in a checked checkbox.
  static const checkTick = Duration(milliseconds: 150);

  /// Page transition.
  static const page = Duration(milliseconds: 300);

  /// How long the "Cofnij" snackbar stays.
  static const undoVisible = Duration(seconds: 5);

  /// Vertical offset of an item added by the other person, as a fraction of its height.
  static const enterSlide = -0.1;

  /// Horizontal offset of an entering page, as a fraction of its width.
  static const pageSlide = 0.25;

  static const curve = Curves.easeOutCubic;
}
