import "package:freezed_annotation/freezed_annotation.dart";

part "google_calendar_status.freezed.dart";

/// Why the last Google Calendar sync did not finish.
enum GoogleSyncError {
  /// Google wants the person to allow access again.
  authorization,

  /// The Google Calendar API is off in the app's Google Cloud project (whoever runs the server has to enable it).
  apiDisabled,

  /// No internet or Google did not answer; the next sync tries again.
  offline,

  /// "Dom" was deleted in Google: the person's own calendar is in sync, the shared one is not.
  homeMissing,

  /// Anything else; details are in the log.
  failed,
}

/// This phone's Google Calendar connection.
@freezed
abstract class GoogleCalendarStatus with _$GoogleCalendarStatus {
  const factory GoogleCalendarStatus({
    /// Google client ids are configured in `.env`.
    @Default(false) bool available,
    @Default(false) bool enabled,
    String? email,
    @Default(false) bool syncing,
    DateTime? lastSyncAt,
    GoogleSyncError? error,
  }) = _GoogleCalendarStatus;
}
