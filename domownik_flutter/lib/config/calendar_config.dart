/// Calendar and task list tuning.
abstract class CalendarConfig {
  /// Series are unfolded this many days before the shown range, so a long occurrence started earlier still shows.
  static const expandBefore = 31;

  /// Checked tasks leave the list at once; the "Done" section keeps those from this long ago, to uncheck by mistake.
  static const doneTasksKept = Duration(days: 7);
}
