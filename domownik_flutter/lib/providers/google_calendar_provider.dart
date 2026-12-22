import "dart:async";
import "dart:convert";

import "package:clock/clock.dart";
import "package:domownik_client/domownik_client.dart";
import "package:flutter/widgets.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";
import "package:serverpod_database/serverpod_database.dart" show Transaction;
import "package:serverpod_offline_sync_client/serverpod_offline_sync_client.dart" show OfflineSyncDatabaseSession;
import "package:shared_preferences/shared_preferences.dart";

import "../config/google_calendar_config.dart";
import "../core/google_account.dart";
import "../core/google_calendar_api.dart";
import "../core/logger.dart";
import "../i18n/strings.g.dart";
import "../models/google_calendar_status.dart";
import "../utils/google_event_mapping.dart";
import "../utils/store_changes.dart";
import "auth_provider.dart";
import "household_provider.dart";
import "sync_session_provider.dart";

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

  @override
  Future<GoogleCalendarStatus> build() async {
    final userId = ref.watch(authProvider.select((auth) => auth?.authUserId))?.uuid;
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
    _pushTimer?.cancel();
    _pullTimer?.cancel();
    await _forget(await SharedPreferences.getInstance());
    state = AsyncData((state.value ?? const GoogleCalendarStatus()).copyWith(enabled: false, email: null, error: null));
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

  void _startTimers() {
    _pullTimer?.cancel();
    _pullTimer = Timer.periodic(GoogleCalendarConfig.pullInterval, (_) => unawaited(sync()));
    _lifecycle ??= AppLifecycleListener(onResume: () => unawaited(sync()));
  }

  Future<void> _syncSafely(GoogleCalendarStatus status) async {
    state = AsyncData(status.copyWith(syncing: true));
    GoogleSyncError? error;
    try {
      await GoogleCalendarSync(ref, ref.read(googleCalendarApiProvider), email: status.email).run();
    } on GoogleCalendarException catch (e, stackTrace) {
      appLogger.warning("Google Calendar sync stopped: $e", e, stackTrace);
      error = switch (e) {
        GoogleCalendarException(unauthorized: true) => GoogleSyncError.authorization,
        GoogleCalendarException(apiDisabled: true) => GoogleSyncError.apiDisabled,
        GoogleCalendarException(status: 0) => GoogleSyncError.offline,
        _ => GoogleSyncError.failed,
      };
    } on Exception catch (e, stackTrace) {
      appLogger.warning("Google Calendar sync failed", e, stackTrace);
      error = GoogleSyncError.failed;
    }
    if (!ref.mounted) return;
    final current = state.value ?? status;
    state = AsyncData(
      current.copyWith(syncing: false, error: error, lastSyncAt: error == null ? clock.now() : current.lastSyncAt),
    );
  }
}

/// Where a synced row lives in Google.
typedef _Place = ({String calendarId, String eventId});

/// One run of the sync. Separate from the notifier so tests can drive it with a fake API and a real local database.
class GoogleCalendarSync {
  GoogleCalendarSync(this._ref, this._api, {required this.email});

  final Ref _ref;
  final GoogleCalendarApi _api;

  /// The connected Google account (null on web, where Google does not tell it).
  final String? email;

  late final SharedPreferences _prefs;
  late Household _household;
  late Member _me;

  /// Everyone else in the household now: the founder shares "Dom" with each of them.
  List<Member> _others = const [];
  String? _home;
  late final String _mine;

  Future<void> run() async {
    _prefs = await SharedPreferences.getInstance();
    final session = await _ref.read(syncSessionProvider.future);
    final household = await Household.db.findFirstRow(session, orderBy: (t) => t.createdAt);
    final userId = _ref.read(authProvider)?.authUserId;
    final members = await Member.db.find(session, where: (t) => t.leftAt.equals(null));
    final me = members.where((member) => member.userId == userId).firstOrNull;
    if (household == null || me == null) return;
    _household = household;
    _me = me;
    _others = members.where((member) => member.userId != userId).toList();
    _mine = email ?? "primary";
    await _forgetOtherHousehold(household.id!);

    await _prepare();
    await _pull(_mine, apiId: "primary");
    if (_home case final home?) await _pull(home);
    await _push();
  }

  /// After moving to another household, the previous one's rows are missing here because this person left, not because
  /// they were deleted: forgets them, so they stay in Google (the others still use that "Dom"). Reads the calendars
  /// from the start, too, as their events are not in this household yet.
  Future<void> _forgetOtherHousehold(UuidValue household) async {
    final previous = _prefs.getString(GoogleCalendarConfig.householdKey);
    if (previous == household.uuid) return;
    if (previous != null) {
      await _prefs.remove(GoogleCalendarConfig.knownKey);
      for (final key in _prefs.getKeys().where((key) => key.startsWith(GoogleCalendarConfig.syncTokenKey))) {
        await _prefs.remove(key);
      }
    }
    await _prefs.setString(GoogleCalendarConfig.householdKey, household.uuid);
  }

  /// Remembers this person's Google account, creates "Dom" on the founder's account and shares it.
  Future<void> _prepare() async {
    final email = this.email;
    if (email != null && _me.googleEmail != email) {
      _me = await _write((session, transaction) {
        return _me.copyWith(googleEmail: email).storeChanges(session, since: _me, transaction: transaction);
      });
    }
    var home = _household.googleCalendarId;
    if (_me.slot == MemberSlot.a) {
      if (home == null) {
        home = await _api.createCalendar(
          GoogleCalendarConfig.homeCalendarName,
          timeZone: GoogleCalendarConfig.timeZone,
        );
        final calendarId = home;
        _household = await _write(
          (session, transaction) => _household
              .copyWith(googleCalendarId: calendarId)
              .storeChanges(session, since: _household, transaction: transaction),
        );
      }
      final emails = {
        for (final other in _others)
          if (other.googleEmail case final email?) email.toLowerCase(),
      };
      if (emails.isNotEmpty) {
        final shared = await _api.sharedWith(home);
        for (final email in emails.difference(shared)) {
          await _api.share(home, email);
        }
      }
    } else if (home != null) {
      try {
        await _api.subscribe(home);
      } on GoogleCalendarException catch (e) {
        // Not shared with this account yet: the founder's phone does it after this person's e-mail syncs.
        if (!e.notFound && !e.forbidden) rethrow;
        home = null;
      }
    }
    _home = home;
  }

  Future<R> _write<R>(Future<R> Function(OfflineSyncDatabaseSession session, Transaction transaction) action) =>
      writeInHousehold(_ref, action);

  /// Reads Google's changes of one calendar and applies them locally.
  Future<void> _pull(String calendarId, {String? apiId}) async {
    final tokenKey = "${GoogleCalendarConfig.syncTokenKey}$calendarId";
    var token = _prefs.getString(tokenKey);
    final items = <Map<String, Object?>>[];
    String? nextToken;
    String? page;
    while (true) {
      final GoogleEventsPage result;
      try {
        result = await _api.events(
          apiId ?? calendarId,
          syncToken: token,
          timeMin: clock.now().subtract(GoogleCalendarConfig.history),
          pageToken: page,
        );
      } on GoogleCalendarException catch (e) {
        if (!e.gone || token == null) rethrow;
        // The sync token expired: read everything again.
        token = null;
        items.clear();
        page = null;
        continue;
      }
      items.addAll(result.items);
      page = result.nextPageToken;
      nextToken = result.nextSyncToken;
      if (page == null) break;
    }

    final now = clock.now().toUtc();
    final home = calendarId == _home;
    await _write((session, transaction) async {
      for (final json in items) {
        await _apply(session, transaction, googleEventFrom(json), calendarId: calendarId, home: home, now: now);
      }
    });
    if (nextToken != null) await _prefs.setString(tokenKey, nextToken);
  }

  Future<void> _apply(
    OfflineSyncDatabaseSession session,
    Transaction transaction,
    GoogleEvent google, {
    required String calendarId,
    required bool home,
    required DateTime now,
  }) async {
    final ownId = rowIdOfGoogleId(google.id);
    if (home && ownId != null) {
      final deadline = await Deadline.db.findById(session, ownId, transaction: transaction);
      if (deadline != null) {
        await _applyDeadline(session, transaction, deadline, google, now: now);
        return;
      }
    }
    var row = ownId == null ? null : await CalendarEvent.db.findById(session, ownId, transaction: transaction);
    row ??= await CalendarEvent.db.findFirstRow(
      session,
      where: (t) => t.googleEventId.equals(google.id),
      transaction: transaction,
    );
    final rowId = row?.id ?? ownId ?? pulledRowId(calendarId, google.id);
    row ??= await CalendarEvent.db.findById(session, rowId, transaction: transaction);

    if (google.cancelled && google.recurringEventId == null) {
      if (row != null) await CalendarEvent.db.deleteRow(session, row, transaction: transaction);
      return;
    }
    final startsAt = google.startsAt;
    if (!google.cancelled && startsAt == null) return;

    // An all-day event added by hand to "Dom" in Google goes to the safe as an "other" deadline to fill in.
    if (home && row == null && google.allDay && google.recurrence == null && google.recurringEventId == null) {
      final existing = await Deadline.db.findById(session, rowId, transaction: transaction);
      if (existing == null) {
        await Deadline.db.insertRow(
          session,
          Deadline(
            id: rowId,
            title: google.title,
            type: DeadlineType.other,
            dueOn: startsAt!,
            repeat: DeadlineRepeat.once,
            notes: google.notes,
            googleEventId: google.id,
            updatedAt: now,
            googleSyncedAt: now,
            createdAt: now,
          ),
          transaction: transaction,
        );
      } else {
        await _applyDeadline(session, transaction, existing, google, now: now);
      }
      return;
    }

    final hidden = google.private && !home;
    final note = row != null && pendingForGoogle(updatedAt: row.updatedAt, syncedAt: row.googleSyncedAt)
        ? overwrittenParts(row, google)
        : const <String>[];
    final seriesStart = google.originalStartsAt;
    final updated = CalendarEvent(
      id: rowId,
      title: hidden ? "" : google.title,
      startsAt: startsAt ?? seriesStart ?? now,
      endsAt: google.endsAt,
      allDay: google.allDay,
      place: hidden ? null : google.place,
      notes: hidden ? null : google.notes,
      memberId: home ? null : _me.id,
      googleEventId: google.id,
      googleCalendarId: calendarId,
      recurrence: google.recurrence,
      recurringEventId: google.recurringEventId,
      originalStartsAt: seriesStart,
      cancelled: google.cancelled,
      busyOnly: hidden,
      updatedAt: now,
      googleSyncedAt: now,
      conflictNote: note.isEmpty ? row?.conflictNote : t.calendar.google.overwritten(parts: _partNames(note)),
      createdAt: row?.createdAt ?? now,
    );
    if (row == null) {
      await CalendarEvent.db.insertRow(session, updated, transaction: transaction);
    } else {
      await updated.storeChanges(session, since: row, transaction: transaction);
    }
  }

  Future<void> _applyDeadline(
    OfflineSyncDatabaseSession session,
    Transaction transaction,
    Deadline deadline,
    GoogleEvent google, {
    required DateTime now,
  }) async {
    if (google.cancelled) {
      if (deadline.deletedInGoogleAt == null) {
        await deadline
            .copyWith(deletedInGoogleAt: now, googleSyncedAt: now, updatedAt: now)
            .storeChanges(session, since: deadline, transaction: transaction);
      }
      return;
    }
    final day = google.startsAt;
    if (day == null) return;
    await deadline
        .copyWith(
          title: google.title,
          dueOn: day,
          notes: google.notes ?? deadline.notes,
          googleEventId: google.id,
          updatedAt: now,
          googleSyncedAt: now,
        )
        .storeChanges(session, since: deadline, transaction: transaction);
  }

  String _partNames(List<String> parts) {
    final names = t.calendar.google.parts;
    return parts
        .map(
          (part) => switch (part) {
            "title" => names.title,
            "time" => names.time,
            "place" => names.place,
            _ => names.notes,
          },
        )
        .join(", ");
  }

  /// The calendar a row belongs in on this phone, or null when it is the other person's.
  String? _calendarOf(UuidValue? memberId) => memberId == null ? _home : (memberId == _me.id ? _mine : null);

  /// Sends rows changed in the app and deletes in Google what was deleted in the app.
  Future<void> _push() async {
    final session = await _ref.read(syncSessionProvider.future);
    final events = await CalendarEvent.db.find(session);
    final deadlines = await Deadline.db.find(session);
    final seriesById = {for (final event in events) event.googleEventId ?? googleIdOf(event.id!): event};
    final sentEvents = <(CalendarEvent, _Place)>[];
    final sentDeadlines = <(Deadline, _Place)>[];

    for (final event in events) {
      if (event.busyOnly || !pendingForGoogle(updatedAt: event.updatedAt, syncedAt: event.googleSyncedAt)) continue;
      final series = event.recurringEventId == null ? null : seriesById[event.recurringEventId];
      final calendarId = series?.googleCalendarId ?? _calendarOf(event.memberId);
      if (calendarId == null) continue;
      final previous = event.googleCalendarId;
      if (previous != null && previous != calendarId && event.googleEventId != null) {
        await _api.delete(_apiId(previous), event.googleEventId!);
      }
      final body = eventToGoogle(event.copyWith(googleEventId: previous == calendarId ? event.googleEventId : null));
      final eventId = body["id"]! as String;
      if (event.recurringEventId != null) {
        try {
          await _api.update(_apiId(calendarId), eventId, body);
        } on GoogleCalendarException catch (e) {
          if (e.notFound) continue; // its series is not in Google yet; next sync
          rethrow;
        }
      } else {
        await _api.insert(_apiId(calendarId), {...body, "status": "confirmed"});
      }
      sentEvents.add((event, (calendarId: calendarId, eventId: eventId)));
    }

    final home = _home;
    if (home != null) {
      for (final deadline in deadlines) {
        if (deadline.deletedInGoogleAt != null) continue;
        if (!pendingForGoogle(updatedAt: deadline.updatedAt, syncedAt: deadline.googleSyncedAt)) continue;
        final body = deadlineToGoogle(deadline);
        await _api.insert(home, {...body, "status": "confirmed"});
        sentDeadlines.add((deadline, (calendarId: home, eventId: body["id"]! as String)));
      }
    }

    // Marks what was sent, unless it was edited again meanwhile (then it stays pending for the next sync).
    final now = clock.now().toUtc();
    if (sentEvents.isNotEmpty || sentDeadlines.isNotEmpty) {
      await _write((session, transaction) async {
        for (final (sent, place) in sentEvents) {
          final current = await CalendarEvent.db.findById(session, sent.id!, transaction: transaction);
          if (current == null) continue;
          final unchanged = current.updatedAt == sent.updatedAt;
          await current
              .copyWith(
                googleEventId: place.eventId,
                googleCalendarId: place.calendarId,
                updatedAt: unchanged ? now : current.updatedAt,
                googleSyncedAt: unchanged ? now : current.googleSyncedAt,
              )
              .storeChanges(session, since: current, transaction: transaction);
        }
        for (final (sent, place) in sentDeadlines) {
          final current = await Deadline.db.findById(session, sent.id!, transaction: transaction);
          if (current == null) continue;
          final unchanged = current.updatedAt == sent.updatedAt;
          await current
              .copyWith(
                googleEventId: place.eventId,
                updatedAt: unchanged ? now : current.updatedAt,
                googleSyncedAt: unchanged ? now : current.googleSyncedAt,
              )
              .storeChanges(session, since: current, transaction: transaction);
        }
      });
    }

    // Left the household during this run: its rows may be missing above for that reason alone.
    if (await Household.db.findById(session, _household.id!) == null) return;

    // Rows this phone had in Google that are gone locally were deleted in the app (here or on the other phone).
    final present = {for (final event in events) event.id!.uuid, for (final deadline in deadlines) deadline.id!.uuid};
    for (final MapEntry(key: id, value: place) in _readKnown().entries) {
      if (!present.contains(id)) await _api.delete(_apiId(place.calendarId), place.eventId);
    }
    final known = <String, _Place>{
      for (final event in await CalendarEvent.db.find(session))
        if ((event.googleCalendarId, event.googleEventId) case (final calendarId?, final eventId?)
            when event.googleSyncedAt != null && (calendarId == _mine || calendarId == home))
          event.id!.uuid: (calendarId: calendarId, eventId: eventId),
      if (home != null)
        for (final deadline in await Deadline.db.find(session))
          if (deadline.googleEventId case final eventId? when deadline.googleSyncedAt != null)
            deadline.id!.uuid: (calendarId: home, eventId: eventId),
    };
    await _prefs.setString(
      GoogleCalendarConfig.knownKey,
      jsonEncode({
        for (final MapEntry(:key, :value) in known.entries) key: [value.calendarId, value.eventId],
      }),
    );
  }

  String _apiId(String calendarId) => calendarId == _mine ? "primary" : calendarId;

  Map<String, _Place> _readKnown() {
    final raw = _prefs.getString(GoogleCalendarConfig.knownKey);
    if (raw == null) return {};
    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, Object?>) return {};
    return {
      for (final MapEntry(:key, :value) in decoded.entries)
        if (value case [final String calendarId, final String eventId]) key: (calendarId: calendarId, eventId: eventId),
    };
  }
}
