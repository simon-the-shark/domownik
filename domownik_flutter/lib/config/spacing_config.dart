// Used by the base widgets in widgets/ (HANDOFF step 3). Remove this line once something imports it.
// ignore_for_file: unused-files, unused-code
/// Spacing scale (docs/design/tokens.json → spacing). Use with `Gap(AppSpacing.md)` and `EdgeInsets`.
abstract class AppSpacing {
  static const double xxs = 2;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 48;
}

/// Corner radii (docs/design/tokens.json → radius). Drawn as superellipses, see `AppShapes`.
abstract class AppRadius {
  static const double xs = 6;
  static const double sm = 10;
  static const double md = 16;
  static const double lg = 22;
  static const double xl = 30;
  static const double full = 999;
}

/// Fixed sizes (docs/design/tokens.json → size).
abstract class AppSizes {
  static const double tap = 48;
  static const double row = 52;
  static const double button = 48;
  static const double buttonSmall = 34;
  static const double avatar = 28;
  static const double avatarSmall = 20;
  static const double icon = 22;
  static const double iconSmall = 18;
  static const double iconBadge = 14;
  static const double tabBar = 64;
  static const double contentMax = 600;

  /// Width above which the screen margin grows to [AppSpacing.xxl].
  static const double tabletBreakpoint = 600;

  /// Sheet drag handle.
  static const double sheetHandleWidth = 36;
  static const double sheetHandleHeight = 4;

  /// Floating camera button in the tab shell.
  static const double cameraButton = 56;

  /// Person dot next to a calendar event or payer.
  static const double personDot = 8;

  static const double oczkoSmall = 40;
  static const double oczkoLarge = 120;
  static const double hairline = 1;
  static const double checkboxBorder = 2;
  static const double focusBorder = 2;
}

/// Opacities (docs/design/tokens.json → opacity).
abstract class AppOpacity {
  static const pressedOverlay = 0.08;
  static const checkedItem = 0.55;
  static const disabled = 0.4;
  static const scrim = 0.4;
  static const oczkoRing = 0.6;
}
