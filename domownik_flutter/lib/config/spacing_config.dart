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
  static const double avatarLarge = 96;
  static const double icon = 22;
  static const double iconSmall = 18;
  static const double iconBadge = 14;
  static const double tabBar = 64;

  /// Widest single column of content: forms, texts, one-column lists.
  static const double contentMax = 600;

  /// Widest content in two columns or a grid of cards.
  static const double contentWide = 1120;

  /// Room for content from which a screen splits into two columns.
  static const double twoColumnsMin = 840;

  /// Narrowest card in a grid; decides the number of columns.
  static const double cardMin = 320;

  /// Room a screen's title needs next to its buttons, at the normal text size.
  static const double titleMin = 120;

  /// Narrowest module tile, at the normal text size: with a larger one the tiles go one below the other.
  static const double moduleTileMin = 120;

  /// Narrowest row with an amount beside its text, at the normal text size.
  static const double moneyRowMin = 240;

  /// Narrowest table with a label and an amount per person in one row, at the normal text size.
  static const double personTableMin = 300;

  /// The side rail (medium windows) and the side bar (wide ones), see `WindowSize`.
  static const double rail = 88;
  static const double sideBar = 240;
  static const double sideBarRow = 44;

  /// Widest sheet shown as a window in the middle.
  static const double dialog = 560;

  /// Window widths from which `WindowSize` is medium and wide.
  static const double windowMedium = 600;
  static const double windowWide = 1200;

  /// Sheet drag handle.
  static const double sheetHandleWidth = 36;
  static const double sheetHandleHeight = 4;

  /// Person dot next to a calendar event or payer.
  static const double personDot = 8;

  /// A photo shown in the content: the tallest it gets, and the room kept for it while it loads.
  static const double photoMax = 520;
  static const double photoLoading = 220;

  static const double oczkoSmall = 40;
  static const double oczkoLarge = 120;
  static const double hairline = 1;
  static const double checkboxBorder = 2;
  static const double focusBorder = 2;
}

/// Opacities (docs/design/tokens.json → opacity).
abstract class AppOpacity {
  static const pressedOverlay = 0.08;
  static const hoverOverlay = 0.04;
  static const checkedItem = 0.55;
  static const disabled = 0.4;
  static const scrim = 0.4;
  static const oczkoRing = 0.6;
}
