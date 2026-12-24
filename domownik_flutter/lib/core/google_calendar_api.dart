import "package:dio/dio.dart";

import "../config/google_calendar_config.dart";

/// A Google Calendar v3 call that failed; [status] 0 means no answer (offline). [reason] is Google's own
/// (`error.errors[0].reason`, e.g. `insufficientPermissions`, `accessNotConfigured`, `rateLimitExceeded`): a 403 means
/// very different things, and only some of them are fixed by signing in again.
class GoogleCalendarException implements Exception {
  const GoogleCalendarException(this.status, [this.message, this.reason]);

  final int status;
  final String? message;
  final String? reason;

  bool get gone => status == 410;
  bool get notFound => status == 404;
  bool get conflict => status == 409;

  /// The token is missing, expired, revoked or lacks the calendar scope: the person has to allow access again.
  bool get unauthorized => status == 401 || (status == 403 && _scopeReasons.contains(reason));

  /// The Google Calendar API is not enabled in the app's Google Cloud project; signing in again does not help.
  bool get apiDisabled => status == 403 && _disabledReasons.contains(reason);

  /// Too many requests; the next sync tries again.
  bool get rateLimited => status == 429 || (status == 403 && _limitReasons.contains(reason));

  /// This account may not touch the calendar or event (e.g. "Dom" not shared with it yet).
  bool get forbidden => status == 403 && !unauthorized && !apiDisabled && !rateLimited;

  /// Only the one event is refused (wrong data, someone else's event); others in the calendar can still be written.
  bool get refusesEvent => status == 400 || (forbidden && reason != "requiredAccessLevel");

  static const _scopeReasons = {"insufficientPermissions", "authError", "ACCESS_TOKEN_SCOPE_INSUFFICIENT"};
  static const _disabledReasons = {"accessNotConfigured", "SERVICE_DISABLED"};
  static const _limitReasons = {"rateLimitExceeded", "userRateLimitExceeded", "quotaExceeded", "dailyLimitExceeded"};

  /// Reads Google's JSON error body (`{"error": {"errors": [{"reason": ...}], "details": [...], "message": ...}}`).
  factory GoogleCalendarException.fromResponse(int status, Object? body, [String? fallbackMessage]) {
    if (body case {"error": final Map<String, Object?> error}) {
      final reason = switch (error) {
        {"errors": [{"reason": final String reason}, ...]} => reason,
        {"details": [{"reason": final String reason}, ...]} => reason,
        _ => null,
      };
      return GoogleCalendarException(status, error["message"] as String? ?? fallbackMessage, reason);
    }
    return GoogleCalendarException(status, fallbackMessage);
  }

  @override
  String toString() => "GoogleCalendarException($status${reason == null ? "" : ", $reason"}): $message";
}

/// One page of `events.list`.
typedef GoogleEventsPage = ({List<Map<String, Object?>> items, String? nextPageToken, String? nextSyncToken});

/// The few Google Calendar REST calls Domownik needs, over dio with the user's OAuth access token
/// (asked again with `refresh` after a 401). JSON in and out; mapping lives in `utils/google_event_mapping.dart`.
class GoogleCalendarApi {
  GoogleCalendarApi({required this.accessToken, Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: baseUrl,
              connectTimeout: GoogleCalendarConfig.requestTimeout,
              receiveTimeout: GoogleCalendarConfig.requestTimeout,
            ),
          );

  static const baseUrl = "https://www.googleapis.com/calendar/v3";
  static const scope = "https://www.googleapis.com/auth/calendar";

  /// The OAuth access token; `refresh` drops a cached one first.
  final Future<String> Function({bool refresh}) accessToken;
  final Dio _dio;

  /// Creates a secondary calendar ("Dom") and returns its id.
  Future<String> createCalendar(String summary, {required String timeZone}) async {
    final json = await _send("POST", "/calendars", data: {"summary": summary, "timeZone": timeZone});
    return json["id"]! as String;
  }

  /// Adds a calendar shared with this account to its calendar list, so it shows in Google too.
  Future<void> subscribe(String calendarId) async {
    try {
      await _send("POST", "/users/me/calendarList", data: {"id": calendarId});
    } on GoogleCalendarException catch (e) {
      if (!e.conflict) rethrow;
    }
  }

  /// Takes a calendar off this account's calendar list. One that isn't on it counts as taken off.
  Future<void> unsubscribe(String calendarId) => _unlessGone("/users/me/calendarList/${_path(calendarId)}");

  /// E-mail addresses with access to [calendarId].
  Future<Set<String>> sharedWith(String calendarId) async {
    final json = await _send("GET", "/calendars/${_path(calendarId)}/acl");
    return {
      for (final rule in (json["items"] as List<Object?>? ?? const []).whereType<Map<String, Object?>>())
        if (rule["scope"] case {"type": "user", "value": final String email}) email.toLowerCase(),
    };
  }

  /// Gives [email] edit rights to [calendarId] (no invitation e-mail).
  Future<void> share(String calendarId, String email) => _send(
    "POST",
    "/calendars/${_path(calendarId)}/acl",
    query: {"sendNotifications": "false"},
    data: {
      "role": "writer",
      "scope": {"type": "user", "value": email},
    },
  );

  /// Takes [email]'s access to [calendarId] away. Someone without it counts as done.
  Future<void> unshare(String calendarId, String email) =>
      _unlessGone("/calendars/${_path(calendarId)}/acl/${_path("user:$email")}");

  /// Changes since [syncToken], or everything from [timeMin] on when there is no token. Series come as one event
  /// with `recurrence` plus their changed occurrences; deleted events come with `status: cancelled`.
  /// Throws [GoogleCalendarException.gone] when the token expired (start over without it).
  Future<GoogleEventsPage> events(
    String calendarId, {
    required DateTime timeMin,
    String? syncToken,
    String? pageToken,
  }) async {
    final json = await _send(
      "GET",
      "/calendars/${_path(calendarId)}/events",
      query: {
        "showDeleted": "true",
        "singleEvents": "false",
        "maxResults": "250",
        "syncToken": ?syncToken,
        if (syncToken == null) "timeMin": timeMin.toUtc().toIso8601String(),
        "pageToken": ?pageToken,
      },
    );
    return (
      items: (json["items"] as List<Object?>? ?? const []).whereType<Map<String, Object?>>().toList(),
      nextPageToken: json["nextPageToken"] as String?,
      nextSyncToken: json["nextSyncToken"] as String?,
    );
  }

  /// Inserts [event] with its own `id`; an existing id (the other phone was first) becomes an update.
  Future<Map<String, Object?>> insert(String calendarId, Map<String, Object?> event) async {
    try {
      return await _send("POST", "/calendars/${_path(calendarId)}/events", data: event);
    } on GoogleCalendarException catch (e) {
      if (!e.conflict) rethrow;
      return update(calendarId, event["id"]! as String, event);
    }
  }

  Future<Map<String, Object?>> update(String calendarId, String eventId, Map<String, Object?> event) =>
      _send("PATCH", "/calendars/${_path(calendarId)}/events/${_path(eventId)}", data: event);

  /// Deletes an event; one that is already gone counts as deleted.
  Future<void> delete(String calendarId, String eventId) =>
      _unlessGone("/calendars/${_path(calendarId)}/events/${_path(eventId)}");

  /// Deletes what is at [path], also when it is not there anymore.
  Future<void> _unlessGone(String path) async {
    try {
      await _send("DELETE", path);
    } on GoogleCalendarException catch (e) {
      if (!e.notFound && !e.gone) rethrow;
    }
  }

  Future<Map<String, Object?>> _send(
    String method,
    String path, {
    Map<String, Object?>? data,
    Map<String, Object?>? query,
    bool retried = false,
  }) async {
    final token = await accessToken(refresh: retried);
    try {
      final response = await _dio.request<Object?>(
        path,
        data: data,
        queryParameters: query,
        options: Options(method: method, headers: {"Authorization": "Bearer $token"}),
      );
      final body = response.data;
      return body is Map<String, Object?> ? body : const {};
    } on DioException catch (e) {
      final status = e.response?.statusCode ?? 0;
      if (status == 401 && !retried) return _send(method, path, data: data, query: query, retried: true);
      throw GoogleCalendarException.fromResponse(status, e.response?.data, e.message);
    }
  }

  static String _path(String id) => Uri.encodeComponent(id);
}
