import "package:domownik/core/google_calendar_api.dart";

/// Google Calendar in memory: calendars of events by id, ACLs, and per calendar the events changed since the last
/// `events` call (what a sync token returns).
class FakeGoogleCalendar extends GoogleCalendarApi {
  FakeGoogleCalendar() : super(accessToken: ({refresh = false}) async => "token");

  final calendars = <String, Map<String, Map<String, Object?>>>{"primary": {}};
  final acl = <String, Set<String>>{};
  final subscribed = <String>{};
  final _changed = <String, Set<String>>{};
  var _created = 0;

  /// The next `events` call with a sync token answers 410 Gone, as Google does when a token expires.
  var expireToken = false;

  /// Titles of events Google won't take.
  final refused = <String>{};

  void _refuse(Map<String, Object?> event) {
    if (refused.contains(event["summary"])) throw const GoogleCalendarException(400);
  }

  /// An edit made in Google (by a person, on the web).
  void put(String calendarId, Map<String, Object?> event) {
    calendars[calendarId]![event["id"]! as String] = event;
    _changed.putIfAbsent(calendarId, () => {}).add(event["id"]! as String);
  }

  Map<String, Object?>? event(String calendarId, String id) => calendars[calendarId]?[id];

  @override
  Future<String> createCalendar(String summary, {required String timeZone}) async {
    final id = "cal${_created++}@group.calendar.google.com";
    calendars[id] = {};
    return id;
  }

  @override
  Future<void> subscribe(String calendarId) async {
    if (!calendars.containsKey(calendarId)) throw const GoogleCalendarException(404);
    subscribed.add(calendarId);
  }

  @override
  Future<Set<String>> sharedWith(String calendarId) async => acl[calendarId] ?? {};

  @override
  Future<void> share(String calendarId, String email) async => acl.putIfAbsent(calendarId, () => {}).add(email);

  @override
  Future<GoogleEventsPage> events(
    String calendarId, {
    required DateTime timeMin,
    String? syncToken,
    String? pageToken,
  }) async {
    if (syncToken != null && expireToken) {
      expireToken = false;
      throw const GoogleCalendarException(410);
    }
    final ids = syncToken == null ? calendars[calendarId]!.keys.toSet() : (_changed[calendarId] ?? {});
    final items = [for (final id in ids) ?calendars[calendarId]![id]];
    _changed.remove(calendarId);
    return (items: items, nextPageToken: null, nextSyncToken: "token");
  }

  @override
  Future<Map<String, Object?>> insert(String calendarId, Map<String, Object?> event) async {
    _refuse(event);
    // Google takes only base32hex ids of new events, though its own have other characters.
    if (!RegExp(r"^[a-v0-9]{5,1024}$").hasMatch(event["id"]! as String)) throw const GoogleCalendarException(400);
    put(calendarId, event);
    return event;
  }

  @override
  Future<Map<String, Object?>> update(String calendarId, String eventId, Map<String, Object?> event) async {
    _refuse(event);
    final merged = {...?calendars[calendarId]![eventId], ...event};
    put(calendarId, merged);
    return merged;
  }

  @override
  Future<void> delete(String calendarId, String eventId) async {
    final event = calendars[calendarId]![eventId];
    if (event != null) put(calendarId, {...event, "status": "cancelled"});
  }
}
