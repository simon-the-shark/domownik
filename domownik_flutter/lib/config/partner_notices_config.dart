/// Notices about tasks and requests from the other person.
abstract class PartnerNoticesConfig {
  /// How far back something new is still announced, for a phone that was off for a while.
  static const window = Duration(days: 30);

  /// SharedPreferences keys, followed by the person's member id: since when to tell them, and what they were told.
  static const sinceKey = "partner_notices.since.";
  static const seenKey = "partner_notices.seen.";
}
