/// Google Calendar sync (providers/google_calendar_provider.dart).
abstract class GoogleCalendarConfig {
  /// Time zone of new Google events and of the "Dom" calendar.
  static const timeZone = "Europe/Warsaw";

  /// Name of the shared calendar created on the account of the founder (or whoever takes over after them).
  static const homeCalendarName = "Dom";

  /// The first sync reads events from this long ago on.
  static const history = Duration(days: 60);

  /// Local edits wait this long before going to Google, so a burst of edits is one sync.
  static const pushDelay = Duration(seconds: 4);

  /// While the app is open, Google is asked for changes this often.
  static const pullInterval = Duration(minutes: 5);

  /// How long Google may take to connect and to answer. Without a limit one call that hangs stops every later sync.
  static const requestTimeout = Duration(seconds: 30);

  /// How long a Google access token is reused before asking for a new one (Google's last an hour).
  static const accessTokenLifetime = Duration(minutes: 50);

  /// Google colour of deadlines in "Dom" ("5" is banana), so they stand apart from timed events.
  static const deadlineColorId = "5";

  /// Popup reminders of a deadline in Google: days before, at [reminderHour] the day before.
  static const deadlineReminderDays = [7, 1];
  static const reminderHour = 9;

  /// UUID v5 namespace for rows made from events created in Google (the URL namespace of RFC 4122).
  static const idNamespace = "6ba7b811-9dad-11d1-80b4-00c04fd430c8";

  /// Shared preferences keys, all starting with [keyPrefix] (disconnecting removes them together).
  static const keyPrefix = "google.calendar.";
  static const enabledKey = "${keyPrefix}enabled";
  static const emailKey = "${keyPrefix}email";
  static const syncTokenKey = "${keyPrefix}syncToken.";

  /// The app user (auth user id) who connected Google on this phone.
  static const userKey = "${keyPrefix}user";

  /// The household [knownKey] and the sync tokens belong to.
  static const householdKey = "${keyPrefix}household";

  /// The "Dom" this phone used last, to take it off the person's calendar list once the household has a new one.
  static const homeKey = "${keyPrefix}home";

  /// Rows this phone has in Google ({row id: [calendar, event]}), to notice rows deleted in the app.
  static const knownKey = "${keyPrefix}known";
}
