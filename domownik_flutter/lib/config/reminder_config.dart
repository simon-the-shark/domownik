/// When reminders come (spec: deadlines 30, 7 and 1 day before; prescriptions 30 and 7; expiry 30).
abstract class ReminderConfig {
  /// Local hour of every reminder.
  static const hour = 9;

  static const deadlineDaysBefore = [30, 7, 1];

  /// What can be picked per deadline type.
  static const deadlineDayOptions = [60, 30, 14, 7, 3, 1, 0];
  static const prescriptionDaysBefore = [30, 7];

  /// Days before the next purchase of a diabetes supply (and on the day).
  static const purchaseDaysBefore = 3;
  static const expiryDaysBefore = 30;

  /// iOS keeps at most 64 pending notifications; the soonest ones are scheduled.
  static const maxScheduled = 60;

  /// Months of the medicine cabinet review (spec: twice a year, e.g. before winter), on their first day.
  static const reviewMonths = [4, 10];

  /// The Friday reminder before a Sunday with closed shops: only with at least this many items on the list.
  static const fullListItems = 5;

  /// Local hour of that Friday reminder (after work, before the weekend).
  static const shoppingHour = 16;
}
