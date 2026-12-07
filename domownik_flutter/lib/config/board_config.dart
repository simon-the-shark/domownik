/// The Today screen on a tablet and in board mode.
abstract class BoardConfig {
  /// From this width the board puts the calendar next to the overview instead of below it.
  static const sideBySideWidth = 840;

  /// How often the board's clock is redrawn.
  static const clockTick = Duration(seconds: 20);

  /// Overview : calendar width in board mode.
  static const overviewFlex = 3;
  static const calendarFlex = 2;
}
