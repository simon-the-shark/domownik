// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'google_calendar_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The Google Calendar REST client; overridden in tests.

@ProviderFor(googleCalendarApi)
final googleCalendarApiProvider = GoogleCalendarApiProvider._();

/// The Google Calendar REST client; overridden in tests.

final class GoogleCalendarApiProvider
    extends $FunctionalProvider<GoogleCalendarApi, GoogleCalendarApi, GoogleCalendarApi>
    with $Provider<GoogleCalendarApi> {
  /// The Google Calendar REST client; overridden in tests.
  GoogleCalendarApiProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'googleCalendarApiProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$googleCalendarApiHash();

  @$internal
  @override
  $ProviderElement<GoogleCalendarApi> $createElement($ProviderPointer pointer) => $ProviderElement(pointer);

  @override
  GoogleCalendarApi create(Ref ref) {
    return googleCalendarApi(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GoogleCalendarApi value) {
    return $ProviderOverride(origin: this, providerOverride: $SyncValueProvider<GoogleCalendarApi>(value));
  }
}

String _$googleCalendarApiHash() => r'b227ffda3750d20e5e6b815829db5e9c3234699e';

/// Two-way sync of the calendar with Google, run on this phone for its signed-in person:
/// - their own events (`memberId` = me) with their primary Google calendar, private ones shown to the other person
///   as "zajęty";
/// - the shared "Dom" calendar (events without a person, and every deadline as an all-day event) on the founder's
///   account, shared with the other person's Google account once they connect theirs.
/// Rows made in the app get Google ids derived from their UUIDs, so both phones writing "Dom" meet at the same event.
/// When both sides changed an event, Google wins and the row keeps a note of what was overwritten. A deadline deleted
/// in Google is only marked, waiting for confirmation in the safe. The local database stays the source of the UI;
/// this only runs in the background and never blocks a screen.

@ProviderFor(GoogleCalendar)
final googleCalendarProvider = GoogleCalendarProvider._();

/// Two-way sync of the calendar with Google, run on this phone for its signed-in person:
/// - their own events (`memberId` = me) with their primary Google calendar, private ones shown to the other person
///   as "zajęty";
/// - the shared "Dom" calendar (events without a person, and every deadline as an all-day event) on the founder's
///   account, shared with the other person's Google account once they connect theirs.
/// Rows made in the app get Google ids derived from their UUIDs, so both phones writing "Dom" meet at the same event.
/// When both sides changed an event, Google wins and the row keeps a note of what was overwritten. A deadline deleted
/// in Google is only marked, waiting for confirmation in the safe. The local database stays the source of the UI;
/// this only runs in the background and never blocks a screen.
final class GoogleCalendarProvider extends $AsyncNotifierProvider<GoogleCalendar, GoogleCalendarStatus> {
  /// Two-way sync of the calendar with Google, run on this phone for its signed-in person:
  /// - their own events (`memberId` = me) with their primary Google calendar, private ones shown to the other person
  ///   as "zajęty";
  /// - the shared "Dom" calendar (events without a person, and every deadline as an all-day event) on the founder's
  ///   account, shared with the other person's Google account once they connect theirs.
  /// Rows made in the app get Google ids derived from their UUIDs, so both phones writing "Dom" meet at the same event.
  /// When both sides changed an event, Google wins and the row keeps a note of what was overwritten. A deadline deleted
  /// in Google is only marked, waiting for confirmation in the safe. The local database stays the source of the UI;
  /// this only runs in the background and never blocks a screen.
  GoogleCalendarProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'googleCalendarProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$googleCalendarHash();

  @$internal
  @override
  GoogleCalendar create() => GoogleCalendar();
}

String _$googleCalendarHash() => r'f1fddcdee3b017970251fe384eedd8a924f20ddb';

/// Two-way sync of the calendar with Google, run on this phone for its signed-in person:
/// - their own events (`memberId` = me) with their primary Google calendar, private ones shown to the other person
///   as "zajęty";
/// - the shared "Dom" calendar (events without a person, and every deadline as an all-day event) on the founder's
///   account, shared with the other person's Google account once they connect theirs.
/// Rows made in the app get Google ids derived from their UUIDs, so both phones writing "Dom" meet at the same event.
/// When both sides changed an event, Google wins and the row keeps a note of what was overwritten. A deadline deleted
/// in Google is only marked, waiting for confirmation in the safe. The local database stays the source of the UI;
/// this only runs in the background and never blocks a screen.

abstract class _$GoogleCalendar extends $AsyncNotifier<GoogleCalendarStatus> {
  FutureOr<GoogleCalendarStatus> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<GoogleCalendarStatus>, GoogleCalendarStatus>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<GoogleCalendarStatus>, GoogleCalendarStatus>,
              AsyncValue<GoogleCalendarStatus>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
