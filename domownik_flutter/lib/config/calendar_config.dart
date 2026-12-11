/// Calendar and task list tuning.
abstract class CalendarConfig {
  /// Series are unfolded this many days before the shown range, so a long occurrence started earlier still shows.
  static const expandBefore = 31;

  /// Checked tasks leave the list at once; the "Done" section keeps those from this long ago, to uncheck by mistake.
  static const doneTasksKept = Duration(days: 7);

  /// Height of one day in the month view; entries that don't fit are clipped.
  static const monthCellHeight = 88.0;

  /// Entries listed in a day of the month view; more turn the last line into "+n".
  static const monthCellEntries = 3;

  /// Fling speed (logical px/s) that flips the month view to the previous/next month.
  static const monthSwipeVelocity = 300.0;

  /// Days after today listed on Dziś under "Najbliższy tydzień".
  static const upcomingDays = 7;
}
