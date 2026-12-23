import "package:flutter/widgets.dart";

import "../config/spacing_config.dart";

/// How much room the window has. Decides the navigation (tab bar, side rail, side bar) and how sheets open. What fits
/// inside a screen depends on the screen's own width instead: see `AppScreen` and `SliverCards`.
enum WindowSize {
  /// A phone held upright, or a narrow window.
  compact,

  /// A tablet, a phone on its side, half of a desktop screen.
  medium,

  /// A desktop window or a big tablet on its side.
  wide;

  static WindowSize of(double width) => switch (width) {
    >= AppSizes.windowWide => wide,
    >= AppSizes.windowMedium => medium,
    _ => compact,
  };
}

extension WindowSizeX on BuildContext {
  WindowSize get windowSize => WindowSize.of(MediaQuery.sizeOf(this).width);
}
