import "package:domownik_client/domownik_client.dart";

import "../config/google_calendar_config.dart";
import "dates.dart";

/// A Google event as Domownik reads it.
typedef GoogleEvent = ({
  String id,
  bool cancelled,
  String title,
  String? place,
  String? notes,
  DateTime? startsAt,
  DateTime? endsAt,
  bool allDay,
  String? recurrence,
  String? recurringEventId,
  DateTime? originalStartsAt,
  bool private,
});

final _ownId = RegExp(r"^[0-9a-f]{32}$");

/// The Google event id of a row made in the app: its UUID without dashes (Google allows 0-9 and a-v), so both
/// phones writing the same row reach the same Google event.
String googleIdOf(UuidValue id) => id.uuid.replaceAll("-", "");

/// The row id behind a Google event id made by [googleIdOf], or null for an event created in Google.
UuidValue? rowIdOfGoogleId(String eventId) {
  if (!_ownId.hasMatch(eventId)) return null;
  final hex = eventId;
  return UuidValue.fromString(
    "${hex.substring(0, 8)}-${hex.substring(8, 12)}-${hex.substring(12, 16)}-"
    "${hex.substring(16, 20)}-${hex.substring(20)}",
  );
}

/// A stable row id for an event created in Google, the same on both phones.
UuidValue pulledRowId(String calendarId, String eventId) =>
    const Uuid().v5obj(GoogleCalendarConfig.idNamespace, "$calendarId/$eventId");

/// The id Google gives one occurrence of the series [seriesId] planned at [originalStartsAt].
String instanceId(String seriesId, DateTime originalStartsAt, {required bool allDay}) {
  final utc = originalStartsAt.toUtc();
  String two(int value) => value.toString().padLeft(2, "0");
  final day = "${utc.year}${two(utc.month)}${two(utc.day)}";
  return allDay ? "${seriesId}_$day" : "${seriesId}_${day}T${two(utc.hour)}${two(utc.minute)}${two(utc.second)}Z";
}

String _date(DateTime day) {
  String two(int value) => value.toString().padLeft(2, "0");
  return "${day.year}-${two(day.month)}-${two(day.day)}";
}

Map<String, Object?> _time(DateTime at, {required bool allDay}) => allDay
    ? {"date": _date(at)}
    : {"dateTime": at.toUtc().toIso8601String(), "timeZone": GoogleCalendarConfig.timeZone};

/// The Google body of [event]. All-day ends are exclusive in Google and inclusive in the app.
Map<String, Object?> eventToGoogle(CalendarEvent event) {
  final id = event.id!;
  final seriesId = event.recurringEventId;
  final original = event.originalStartsAt;
  final googleId = seriesId != null && original != null
      ? instanceId(seriesId, original, allDay: event.allDay)
      : event.googleEventId ?? googleIdOf(id);
  if (event.cancelled) return {"id": googleId, "status": "cancelled"};
  final start = event.allDay ? readDay(event.startsAt) : event.startsAt;
  final endsAt = event.endsAt;
  final end = event.allDay ? addDays(readDay(endsAt ?? event.startsAt), 1) : endsAt ?? event.startsAt;
  return {
    "id": googleId,
    "summary": event.title,
    "location": event.place ?? "",
    "description": event.notes ?? "",
    "start": _time(start, allDay: event.allDay),
    "end": _time(end, allDay: event.allDay),
    if (event.recurrence case final lines? when seriesId == null) "recurrence": lines.split("\n"),
  };
}

/// A deadline as the all-day event in "Dom", in its own colour, with reminders.
Map<String, Object?> deadlineToGoogle(Deadline deadline) {
  final day = readDay(deadline.dueOn);
  return {
    "id": deadline.googleEventId ?? googleIdOf(deadline.id!),
    "summary": deadline.title,
    "description": deadline.notes ?? "",
    "start": {"date": _date(day)},
    "end": {"date": _date(addDays(day, 1))},
    "colorId": GoogleCalendarConfig.deadlineColorId,
    "transparency": "transparent",
    "reminders": {
      "useDefault": false,
      "overrides": [
        for (final days in GoogleCalendarConfig.deadlineReminderDays)
          {"method": "popup", "minutes": days * Duration.minutesPerDay - GoogleCalendarConfig.reminderHour * 60},
      ],
    },
  };
}

/// Reads a Google event. Days of all-day events come back as stored days (UTC midnight), times as UTC instants.
GoogleEvent googleEventFrom(Map<String, Object?> json) {
  (DateTime?, bool) time(Object? value) => switch (value) {
    {"date": final String date} => (storeDay(DateTime.parse(date)), true),
    {"dateTime": final String at} => (DateTime.parse(at).toUtc(), false),
    _ => (null, false),
  };
  final (start, allDay) = time(json["start"]);
  var (end, _) = time(json["end"]);
  if (allDay && end != null && start != null) {
    final last = end.subtract(const Duration(days: 1));
    end = last.isAfter(start) ? last : null;
  }
  final (original, _) = time(json["originalStartTime"]);
  final recurrence = (json["recurrence"] as List<Object?>?)?.whereType<String>().join("\n");
  return (
    id: json["id"]! as String,
    cancelled: json["status"] == "cancelled",
    title: json["summary"] as String? ?? "",
    place: _blank(json["location"]),
    notes: _blank(json["description"]),
    startsAt: start,
    endsAt: end,
    allDay: allDay,
    recurrence: recurrence == null || recurrence.isEmpty ? null : recurrence,
    recurringEventId: json["recurringEventId"] as String?,
    originalStartsAt: original,
    private: json["visibility"] == "private" || json["visibility"] == "confidential",
  );
}

String? _blank(Object? value) => value is String && value.trim().isNotEmpty ? value : null;

/// Whether a row changed in the app since it was last in sync with Google.
bool pendingForGoogle({DateTime? updatedAt, DateTime? syncedAt}) =>
    syncedAt == null || (updatedAt != null && updatedAt.isAfter(syncedAt));

/// Which parts of [local] Google is about to overwrite: "title", "time", "place", "notes".
List<String> overwrittenParts(CalendarEvent local, GoogleEvent google) => [
  if (local.title != google.title) "title",
  if (local.startsAt != google.startsAt || local.endsAt != google.endsAt || local.allDay != google.allDay) "time",
  if ((local.place ?? "") != (google.place ?? "")) "place",
  if ((local.notes ?? "") != (google.notes ?? "")) "notes",
];
