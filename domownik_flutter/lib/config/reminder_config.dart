/// When reminders come (spec: deadlines 30, 7 and 1 day before; prescriptions 30 and 7; expiry 30).
abstract class ReminderConfig {
  /// Local hour of every reminder.
  static const hour = 9;

  static const deadlineDaysBefore = [30, 7, 1];
  static const prescriptionDaysBefore = [30, 7];

  /// Days before the next purchase of a diabetes supply (and on the day).
  static const purchaseDaysBefore = 3;
  static const expiryDaysBefore = 30;

  /// iOS keeps at most 64 pending notifications; the soonest ones are scheduled.
  static const maxScheduled = 60;
}
