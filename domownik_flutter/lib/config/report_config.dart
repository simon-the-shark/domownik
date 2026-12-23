/// The monthly report.
abstract class ReportConfig {
  /// How many categories and stores the report lists.
  static const topCount = 5;

  /// How many categories go up or down in "what changed".
  static const changesShown = 2;

  /// Dziś shows the card for last month's report during the first days of a month.
  static const todayCardDays = 7;

  /// Medicines expiring within this many days after the month are mentioned.
  static const expiringWithinDays = 30;
}
