import "dart:async";

import "package:clock/clock.dart";
import "package:flutter/widgets.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";
import "package:shared_preferences/shared_preferences.dart";

import "../config/google_calendar_config.dart";
import "../core/google_account.dart";
import "../core/google_calendar_api.dart";
import "../core/google_calendar_sync.dart";
import "../core/google_event_writer.dart";
import "../core/logger.dart";
import "../core/notifications.dart";
import "../i18n/strings.g.dart";
import "../models/google_calendar_status.dart";
import "../utils/dates.dart";
import "auth_provider.dart";
import "household_provider.dart";
import "sync_session_provider.dart";
import "sync_status_provider.dart";

part "google_calendar_provider.g.dart";

/// The Google Calendar REST client; overridden in tests.
@Riverpod(keepAlive: true)
GoogleCalendarApi googleCalendarApi(Ref ref) => GoogleCalendarApi(accessToken: GoogleAccount.accessToken);

/// Two-way sync of the calendar with Google, run on this phone for its signed-in person:
/// - their own events (`memberId` = me) with their primary Google calendar, private ones shown to the others
///   as "zajęty";
/// - the shared "Dom" calendar (events without a person, and every deadline as an all-day event) on the founder's
///   account, shared with everyone else's Google account once they connect theirs.
/// Rows made in the app get Google ids derived from their UUIDs, so both phones writing "Dom" meet at the same event.
/// When both sides changed an event, Google wins and the row keeps a note of what was overwritten. A deadline deleted
/// in Google is only marked, waiting for confirmation in the safe. The local database stays the source of the UI;
/// this only runs in the background and never blocks a screen.
@Riverpod(keepAlive: true)
class GoogleCalendar extends _$GoogleCalendar {
  Timer? _pushTimer;
  Timer? _pullTimer;
  AppLifecycleListener? _lifecycle;
  Future<void>? _running;
  var _again = false;

  /// The last run left something in Google that may have been deleted in the app, until our own sync has caught up.
  var _deletesHeldBack = false;

  /// Changes when the phone is disconnected, so a sync still running then stops.
  var _connection = 0;

  @override
  Future<GoogleCalendarStatus> build() async {
    final userId = ref.watch(authProvider.select((auth) => auth?.authUserId))?.uuid;
    ref.listen(syncStatusProvider, (_, status) {
      if (status != SyncStatus.synced || !_deletesHeldBack) return;
      _deletesHeldBack = false;
      schedule();
    });
    ref.onDispose(() {
      _pushTimer?.cancel();
      _pullTimer?.cancel();
      _lifecycle?.dispose();
      _lifecycle = null;
    });
    final prefs = await SharedPreferences.getInstance();
    var enabled = GoogleAccount.available && (prefs.getBool(GoogleCalendarConfig.enabledKey) ?? false);
    // The connection belongs to the person who made it. Someone else signing in on this phone starts without it:
    // the remembered events would otherwise be deleted from the first person's Google as "gone locally".
    final owner = prefs.getString(GoogleCalendarConfig.userKey);
    if (enabled && userId != null && owner != userId) {
      if (owner == null) {
        await prefs.setString(GoogleCalendarConfig.userKey, userId);
      } else {
        await _forget(prefs);
        enabled = false;
      }
    }
    enabled = enabled && userId != null;
    if (enabled) _startTimers();
    return GoogleCalendarStatus(
      available: GoogleAccount.available,
      enabled: enabled,
      email: enabled ? prefs.getString(GoogleCalendarConfig.emailKey) : null,
    );
  }

  /// Connects this phone's person to Google (asks for the account and calendar access) and runs the first sync.
  Future<void> connect() async {
    final userId = ref.read(authProvider)?.authUserId;
    if (userId == null) return;
    final email = await GoogleAccount.connect();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(GoogleCalendarConfig.enabledKey, true);
    await prefs.setString(GoogleCalendarConfig.userKey, userId.uuid);
    if (email != null) await prefs.setString(GoogleCalendarConfig.emailKey, email);
    state = AsyncData((state.value ?? const GoogleCalendarStatus()).copyWith(enabled: true, email: email, error: null));
    _startTimers();
    await sync();
  }

  /// Stops syncing on this phone. Events stay in both places.
  Future<void> disconnect() async {
    _connection++;
    _pushTimer?.cancel();
    _pullTimer?.cancel();
    await _forget(await SharedPreferences.getInstance());
    state = AsyncData(
      (state.value ?? const GoogleCalendarStatus()).copyWith(enabled: false, email: null, error: null, syncing: false),
    );
  }

  /// Drops everything this phone remembers about the connection and signs out of Google.
  Future<void> _forget(SharedPreferences prefs) async {
    for (final key in prefs.getKeys().where((key) => key.startsWith(GoogleCalendarConfig.keyPrefix))) {
      await prefs.remove(key);
    }
    try {
      await GoogleAccount.disconnect();
    } on Exception catch (error, stackTrace) {
      appLogger.warning("Could not sign out of Google", error, stackTrace);
    }
  }

  /// A sync shortly after local edits (several edits in a row become one).
  void schedule() {
    if (state.value?.enabled != true) return;
    _pushTimer?.cancel();
    _pushTimer = Timer(GoogleCalendarConfig.pushDelay, () => unawaited(sync()));
  }

  /// Pulls Google's changes and pushes the app's. Never throws: a failure shows in [GoogleCalendarStatus.error].
  Future<void> sync() async {
    final status = await future;
    if (!status.enabled) return;
    if (_running case final running?) {
      _again = true;
      return running;
    }
    final run = _syncSafely(status);
    _running = run;
    try {
      await run;
    } finally {
      _running = null;
    }
    if (_again) {
      _again = false;
      await sync();
    }
  }

  /// Another run follows once our own sync has finished a round, soon when it did during this run.
  void _holdDeletesBack() {
    if (!ref.mounted) return;
    if (ref.read(syncStatusProvider) == SyncStatus.synced) return schedule();
    _deletesHeldBack = true;
  }

  void _startTimers() {
    _pullTimer?.cancel();
    _pullTimer = Timer.periodic(GoogleCalendarConfig.pullInterval, (_) => unawaited(sync()));
    _lifecycle ??= AppLifecycleListener(onResume: () => unawaited(sync()));
  }

  Future<void> _syncSafely(GoogleCalendarStatus status) async {
    final connection = _connection;
    state = AsyncData(status.copyWith(syncing: true));
    GoogleSyncError? error;
    try {
      final overwritten = await runGoogleCalendarSync(
        ref,
        ref.read(googleCalendarApiProvider),
        email: status.email,
        active: () => ref.mounted && connection == _connection,
        onDeletesHeldBack: _holdDeletesBack,
      );
      final notifications = ref.read(appNotificationsProvider);
      final google = t.calendar.google;
      for (final deadline in overwritten) {
        await notifications.showNow(
          google.deadlineOverwritten(title: deadline.title),
          google.deadlineBefore(title: deadline.previousTitle, day: formatDay(deadline.previousDay)),
        );
      }
    } on GoogleCalendarException catch (e, stackTrace) {
      appLogger.warning("Google Calendar sync stopped: $e", e, stackTrace);
      error = switch (e) {
        GoogleCalendarException(unauthorized: true) => GoogleSyncError.authorization,
        GoogleCalendarException(apiDisabled: true) => GoogleSyncError.apiDisabled,
        GoogleCalendarException(status: 0) => GoogleSyncError.offline,
        _ => GoogleSyncError.failed,
      };
    } on HomeCalendarMissingException catch (e, stackTrace) {
      appLogger.warning("Google Calendar synced without the shared calendar", e, stackTrace);
      error = GoogleSyncError.homeMissing;
    } on Exception catch (e, stackTrace) {
      appLogger.warning("Google Calendar sync failed", e, stackTrace);
      error = GoogleSyncError.failed;
    }
    // Disconnected (or connected anew) meanwhile: this run says nothing about the connection there is now.
    if (!ref.mounted || connection != _connection) return;
    final current = state.value ?? status;
    state = AsyncData(
      current.copyWith(syncing: false, error: error, lastSyncAt: error == null ? clock.now() : current.lastSyncAt),
    );
  }
}

/// One run of the sync for the signed-in person with [api], stopped as soon as [active] says this phone isn't connected
/// anymore. Returns the deadlines whose change made in the app gave way to one made in Google. [onDeletesHeldBack] is
/// called when something has to be deleted in Google by a later run, after our own sync has finished a round.
Future<List<OverwrittenDeadline>> runGoogleCalendarSync(
  Ref ref,
  GoogleCalendarApi api, {
  required String? email,
  required bool Function() active,
  required void Function() onDeletesHeldBack,
}) async => GoogleCalendarSync(
  session: await ref.read(syncSessionProvider.future),
  write: <R>(action) => writeInHousehold<R>(ref, action),
  api: api,
  prefs: await SharedPreferences.getInstance(),
  userId: ref.read(authProvider)?.authUserId,
  active: active,
  complete: () => ref.read(syncStatusProvider) == SyncStatus.synced,
  onDeletesHeldBack: onDeletesHeldBack,
  email: email,
).run();
