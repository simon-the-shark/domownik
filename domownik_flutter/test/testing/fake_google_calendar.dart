import "package:clock/clock.dart";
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
  DateTime? _updated;

  /// The next `events` call with a sync token answers 410 Gone, as Google does when a token expires.
  var expireToken = false;

  /// Titles of events Google won't take.
  final refused = <String>{};

  void _refuse(Map<String, Object?> event) {
    if (refused.contains(event["summary"])) throw const GoogleCalendarException(400);
  }

  /// Runs at the start of every write, e.g. for an edit in the app while a push is on its way.
  Future<void> Function()? onWrite;

  /// An edit made in Google (by a person, on the web).
  void put(String calendarId, Map<String, Object?> event) {
    final now = clock.now().toUtc();
    final last = _updated;
    _updated = last == null || now.isAfter(last) ? now : last.add(const Duration(milliseconds: 1));
    calendars[calendarId]![event["id"]! as String] = {...event, "updated": _updated!.toIso8601String()};
    _changed.putIfAbsent(calendarId, () => {}).add(event["id"]! as String);
  }

  /// "Dom" deleted in Google.
  void removeCalendar(String calendarId) => calendars.remove(calendarId);

  Map<String, Map<String, Object?>> _calendar(String id) => calendars[id] ?? (throw const GoogleCalendarException(404));

  /// What PATCH does: objects are merged, null clears, lists and values are replaced.
  Map<String, Object?> _merge(Map<String, Object?> event, Map<String, Object?> changes) => {
    ...event,
    for (final MapEntry(:key, :value) in changes.entries)
      key: value is Map<String, Object?>
          ? _merge(switch (event[key]) {
              final Map<String, Object?> old => old,
              _ => const {},
            }, value)
          : value,
  }..removeWhere((_, value) => value == null);

  /// A day of a series no one changed yet ("abc_20261215T090000Z"): Google knows which series and day it is.
  Map<String, Object?>? _dayOfSeries(String calendarId, String eventId) {
    final cut = eventId.lastIndexOf("_");
    if (cut < 0 || !_calendar(calendarId).containsKey(eventId.substring(0, cut))) return null;
    final day = DateTime.parse(eventId.substring(cut + 1));
    return {
      "id": eventId,
      "recurringEventId": eventId.substring(0, cut),
      "originalStartTime": day.isUtc
          ? {"dateTime": day.toIso8601String()}
          : {"date": day.toIso8601String().substring(0, 10)},
    };
  }

  /// Google refuses a time that is both a day and an hour.
  void _checkTimes(Map<String, Object?> event) {
    for (final key in const ["start", "end"]) {
      if (event[key] case {"date": _, "dateTime": _}) throw const GoogleCalendarException(400);
    }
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
  Future<Set<String>> sharedWith(String calendarId) async {
    _calendar(calendarId);
    return acl[calendarId] ?? {};
  }

  @override
  Future<void> share(String calendarId, String email) async => acl.putIfAbsent(calendarId, () => {}).add(email);

  @override
  Future<void> unshare(String calendarId, String email) async => acl[calendarId]?.remove(email.toLowerCase());

  @override
  Future<void> unsubscribe(String calendarId) async => subscribed.remove(calendarId);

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
    final ids = syncToken == null ? _calendar(calendarId).keys.toSet() : (_changed[calendarId] ?? {});
    final items = [for (final id in ids) ?_calendar(calendarId)[id]];
    _changed.remove(calendarId);
    return (items: items, nextPageToken: null, nextSyncToken: "token");
  }

  @override
  Future<Map<String, Object?>> insert(String calendarId, Map<String, Object?> event) async {
    await onWrite?.call();
    _refuse(event);
    final id = event["id"]! as String;
    // Google takes only base32hex ids of new events, though its own have other characters.
    if (!RegExp(r"^[a-v0-9]{5,1024}$").hasMatch(id)) throw const GoogleCalendarException(400);
    _calendar(calendarId);
    final added = _merge(const {}, event);
    _checkTimes(added);
    put(calendarId, added);
    return this.event(calendarId, id)!;
  }

  @override
  Future<Map<String, Object?>> update(String calendarId, String eventId, Map<String, Object?> event) async {
    await onWrite?.call();
    _refuse(event);
    final merged = _merge(_calendar(calendarId)[eventId] ?? _dayOfSeries(calendarId, eventId) ?? const {}, event);
    _checkTimes(merged);
    put(calendarId, merged);
    return this.event(calendarId, eventId)!;
  }

  @override
  Future<void> delete(String calendarId, String eventId) async {
    final event = calendars[calendarId]?[eventId];
    if (event != null && event["status"] != "cancelled") put(calendarId, {...event, "status": "cancelled"});
  }
}
