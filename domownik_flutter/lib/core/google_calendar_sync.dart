import "dart:convert";

import "package:clock/clock.dart";
import "package:domownik_client/domownik_client.dart";
import "package:serverpod_database/serverpod_database.dart" show Transaction;
import "package:serverpod_offline_sync_client/serverpod_offline_sync_client.dart" show OfflineSyncDatabaseSession;
import "package:shared_preferences/shared_preferences.dart";

import "../config/google_calendar_config.dart";
import "../utils/current_household.dart";
import "../utils/google_event_mapping.dart";
import "../utils/store_changes.dart";
import "google_calendar_api.dart";
import "google_event_writer.dart";
import "logger.dart";

/// Where a synced row lives in Google.
typedef _Place = ({String calendarId, String eventId});

/// The phone was disconnected from Google during a run: nothing more is sent or remembered.
class _Disconnected implements Exception {
  const _Disconnected();
}

/// One run of the Google Calendar sync (see `GoogleCalendar`): local database on one side, the REST client on the other.
class GoogleCalendarSync {
  GoogleCalendarSync({
    required this._session,
    required this._write,
    required this._api,
    required this._prefs,
    required this._userId,
    required this._active,
    required this.email,
  });

  final OfflineSyncDatabaseSession _session;

  /// Runs a transaction in the household's shared space.
  final Future<R> Function<R>(Future<R> Function(OfflineSyncDatabaseSession session, Transaction transaction) action)
  _write;
  final GoogleCalendarApi _api;
  final SharedPreferences _prefs;
  final UuidValue? _userId;

  /// Whether this phone is still connected to Google.
  final bool Function() _active;

  /// The connected Google account (null on web, where Google does not tell it).
  final String? email;

  late Household _household;
  late Member _me;

  /// Everyone else in the household now: the founder shares "Dom" with each of them.
  List<Member> _others = const [];
  String? _home;
  late final String _mine = email ?? "primary";
  final _overwritten = <OverwrittenDeadline>[];

  /// Pulls Google's changes, then pushes the app's. Returns the deadlines whose change made in the app gave way to one
  /// made in Google (events keep a note about it themselves).
  Future<List<OverwrittenDeadline>> run() async {
    final household = await currentHousehold(_session);
    final members = await Member.db.find(_session, where: (t) => t.leftAt.equals(null));
    final me = members.where((member) => member.userId == _userId).firstOrNull;
    if (household == null || me == null) return const [];
    _household = household;
    _me = me;
    _others = members.where((member) => member.userId != _userId).toList();
    try {
      await _forgetOtherHousehold(household.id!);
      await _prepare();
      await _pull(_mine, apiId: "primary");
      if (_home case final home?) await _pull(home);
      await _push();
    } on _Disconnected {
      // What was done so far stays in both places, as after any disconnect.
    }
    return _overwritten;
  }

  void _checkActive() {
    if (!_active()) throw const _Disconnected();
  }

  Future<void> _remember(String key, String value) async {
    _checkActive();
    await _prefs.setString(key, value);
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
    await _remember(GoogleCalendarConfig.householdKey, household.uuid);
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
    _checkActive();
    await _write((session, transaction) async {
      final writer = GoogleEventWriter(
        session,
        transaction,
        calendarId: calendarId,
        home: home,
        me: _me.id!,
        now: now,
        onOverwritten: _overwritten.add,
      );
      for (final json in items) {
        await writer.apply(googleEventFrom(json));
      }
    });
    if (nextToken != null) await _remember(tokenKey, nextToken);
  }

  /// The calendar a row belongs in on this phone, or null when it is the other person's.
  String? _calendarOf(UuidValue? memberId) => memberId == null ? _home : (memberId == _me.id ? _mine : null);

  /// Sends rows changed in the app and deletes in Google what was deleted in the app.
  Future<void> _push() async {
    final events = await CalendarEvent.db.find(_session);
    final deadlines = await Deadline.db.find(_session);
    final seriesById = {for (final event in events) event.googleEventId ?? googleIdOf(event.id!): event};
    final sentEvents = <(CalendarEvent, _Place)>[];
    final sentDeadlines = <(Deadline, _Place)>[];

    for (final event in events) {
      _checkActive();
      if (event.busyOnly || !pendingForGoogle(updatedAt: event.updatedAt, syncedAt: event.googleSyncedAt)) continue;
      final series = event.recurringEventId == null ? null : seriesById[event.recurringEventId];
      final calendarId = series?.googleCalendarId ?? _calendarOf(event.memberId);
      if (calendarId == null) continue;
      final previous = event.googleCalendarId;
      final body = eventToGoogle(event.copyWith(googleEventId: previous == calendarId ? event.googleEventId : null));
      final eventId = body["id"]! as String;
      final sent = await _unlessRefused(() async {
        if (previous != null && previous != calendarId && event.googleEventId != null) {
          await _api.delete(_apiId(previous), event.googleEventId!);
        }
        if (event.recurringEventId != null) {
          try {
            await _api.update(_apiId(calendarId), eventId, {"status": "confirmed", ...body});
          } on GoogleCalendarException catch (e) {
            if (e.notFound) return false; // its series is not in Google yet; next sync
            rethrow;
          }
        } else {
          final known = previous == calendarId && event.googleEventId != null && event.googleSyncedAt != null;
          await _put(_apiId(calendarId), body, known: known);
        }
        return true;
      });
      if (sent) sentEvents.add((event, (calendarId: calendarId, eventId: eventId)));
    }

    final home = _home;
    if (home != null) {
      for (final deadline in deadlines) {
        _checkActive();
        if (deadline.deletedInGoogleAt != null) continue;
        if (!pendingForGoogle(updatedAt: deadline.updatedAt, syncedAt: deadline.googleSyncedAt)) continue;
        final body = deadlineToGoogle(deadline);
        final sent = await _unlessRefused(() async {
          final known = deadline.googleEventId != null && deadline.googleSyncedAt != null;
          await _put(home, body, known: known);
          return true;
        });
        if (sent) sentDeadlines.add((deadline, (calendarId: home, eventId: body["id"]! as String)));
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
    if (await Household.db.findById(_session, _household.id!) == null) return;

    // Rows this phone had in Google that are gone locally were deleted in the app (here or on the other phone).
    final present = {for (final event in events) event.id!.uuid, for (final deadline in deadlines) deadline.id!.uuid};
    for (final MapEntry(key: id, value: place) in _readKnown().entries) {
      _checkActive();
      if (!present.contains(id)) await _api.delete(_apiId(place.calendarId), place.eventId);
    }
    final known = <String, _Place>{
      for (final event in await CalendarEvent.db.find(_session))
        if ((event.googleCalendarId, event.googleEventId) case (final calendarId?, final eventId?)
            when event.googleSyncedAt != null && (calendarId == _mine || calendarId == home))
          event.id!.uuid: (calendarId: calendarId, eventId: eventId),
      if (home != null)
        for (final deadline in await Deadline.db.find(_session))
          if (deadline.googleEventId case final eventId? when deadline.googleSyncedAt != null)
            deadline.id!.uuid: (calendarId: home, eventId: eventId),
    };
    await _remember(
      GoogleCalendarConfig.knownKey,
      jsonEncode({
        for (final MapEntry(:key, :value) in known.entries) key: [value.calendarId, value.eventId],
      }),
    );
  }

  /// Writes an event to Google. One [known] to be there is updated: Google's own ids ("abc_R20261208") are refused when
  /// inserted. One that is gone is added again.
  Future<void> _put(String apiId, Map<String, Object?> body, {required bool known}) async {
    final event = {...body, "status": "confirmed"};
    if (known) {
      try {
        await _api.update(apiId, body["id"]! as String, event);
        return;
      } on GoogleCalendarException catch (e) {
        if (!e.notFound) rethrow;
      }
    }
    await _api.insert(apiId, event);
  }

  /// Runs [send] for one row. False when Google refuses this very row (an event of someone else's, data it won't take):
  /// it stays pending, and the rows after it still go. Other failures end the run.
  Future<bool> _unlessRefused(Future<bool> Function() send) async {
    try {
      return await send();
    } on GoogleCalendarException catch (e, stackTrace) {
      if (!e.refusesEvent) rethrow;
      appLogger.warning("Google refused an event (${e.status}, ${e.reason})", null, stackTrace);
      return false;
    }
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
