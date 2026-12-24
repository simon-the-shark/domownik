import "dart:convert";

import "package:clock/clock.dart";
import "package:domownik_client/domownik_client.dart";
import "package:serverpod_database/serverpod_database.dart" show Transaction;
import "package:serverpod_offline_sync_client/serverpod_offline_sync_client.dart" show OfflineSyncDatabaseSession;
import "package:shared_preferences/shared_preferences.dart";

import "../config/google_calendar_config.dart";
import "../utils/current_household.dart";
import "../utils/dates.dart";
import "../utils/google_event_mapping.dart";
import "../utils/recurrence.dart";
import "../utils/series_days.dart";
import "../utils/store_changes.dart";
import "google_calendar_api.dart";
import "google_event_writer.dart";
import "logger.dart";

/// Where a synced row lives in Google.
typedef _Place = ({String calendarId, String eventId});

/// A row as it was sent to Google, where to, and when Google changed the event.
typedef _Sent<T> = ({T row, _Place place, DateTime? updated});

/// What one calendar in Google brings: its changed events, and the token to ask for the next ones with.
typedef _Pulled = ({String calendarId, List<GoogleEvent> events, String tokenKey, String? nextToken});

/// A changed day of a series on its way to its place in Google.
typedef _DayToSend = ({
  CalendarEvent day,
  CalendarEvent series,
  String seriesId,
  Map<String, Object?> body,
  _Place place,
  bool pending,
});

/// The phone was disconnected from Google during a run: nothing more is sent or remembered.
class _Disconnected implements Exception {
  const _Disconnected();
}

/// "Dom" was deleted in Google. This person's own calendar was synced all the same.
class HomeCalendarMissingException implements Exception {
  const HomeCalendarMissingException();

  @override
  String toString() => "HomeCalendarMissingException: the shared calendar is not in Google anymore";
}

/// One run of the Google Calendar sync (see `GoogleCalendar`): local database on one side, the REST client on the
/// other.
class GoogleCalendarSync {
  GoogleCalendarSync({
    required this._session,
    required this._write,
    required this._api,
    required this._prefs,
    required this._userId,
    required this._active,
    required this._complete,
    required this._onDeletesHeldBack,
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

  /// Whether a round of our own sync has finished in this run of the app. Until then a row missing here may only not
  /// have arrived yet: a phone restored from a backup remembers what is in Google, but starts with an empty database.
  final bool Function() _complete;

  /// Something that may have been deleted in the app stays in Google until [_complete]; another run has to follow then.
  final void Function() _onDeletesHeldBack;

  /// The connected Google account (null on web, where Google does not tell it).
  final String? email;

  late Household _household;
  late Member _me;

  /// Everyone who is or was in the household, in joining order.
  List<Member> _members = const [];
  String? _home;

  /// "Dom" was deleted in Google: its rows wait here, the rest is synced.
  var _homeMissing = false;
  late final String _mine = email ?? "primary";
  final _overwritten = <OverwrittenDeadline>[];

  /// Pulls Google's changes, then pushes the app's. Returns the deadlines whose change made in the app gave way to one
  /// made in Google (events keep a note about it themselves). Throws [HomeCalendarMissingException] at the end when
  /// there is no "Dom" in Google anymore.
  Future<List<OverwrittenDeadline>> run() async {
    final household = await currentHousehold(_session);
    final members = await Member.db.find(_session, orderBy: (t) => t.joinedAt);
    final me = members.where((member) => member.userId == _userId && member.leftAt == null).firstOrNull;
    if (household == null || me == null) return const [];
    _household = household;
    _me = me;
    _members = members;
    try {
      await _forgetOtherHousehold(household.id!);
      await _prepare();
      final pulled = [await _pull(_mine, apiId: "primary")];
      if (_home case final home?) {
        try {
          pulled.add(await _pull(home));
        } on GoogleCalendarException catch (e) {
          if (!e.notFound) rethrow;
          _missHome();
        }
      }
      await _apply(pulled);
      await _push();
    } on _Disconnected {
      // What was done so far stays in both places, as after any disconnect.
      return _overwritten;
    }
    if (_homeMissing) throw const HomeCalendarMissingException();
    return _overwritten;
  }

  void _missHome() {
    _home = null;
    _homeMissing = true;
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
      await _prefs.remove(GoogleCalendarConfig.homeKey);
      for (final key in _prefs.getKeys().where((key) => key.startsWith(GoogleCalendarConfig.syncTokenKey))) {
        await _prefs.remove(key);
      }
    }
    await _remember(GoogleCalendarConfig.householdKey, household.uuid);
  }

  /// Whose account "Dom" is on. Before the household kept it, "Dom" was always the founder's.
  Member? get _owner => switch (_household) {
    Household(googleCalendarId: null) => null,
    Household(googleCalendarOwnerId: final id?) => _members.where((member) => member.id == id).firstOrNull,
    _ => _members.where((member) => member.slot == MemberSlot.a).firstOrNull,
  };

  /// Whose account a new "Dom" goes on: A's, else B's, else that of whoever joined first. After an owner who left only
  /// someone who has connected Google can take over, so the others don't wait for a phone that never will.
  Member? _host({required bool takesOver}) {
    final present = [
      for (final member in _members)
        if (member.leftAt == null && (!takesOver || member.id == _me.id || member.googleEmail != null)) member,
    ];
    for (final slot in const [MemberSlot.a, MemberSlot.b]) {
      if (present.where((member) => member.slot == slot).firstOrNull case final settler?) return settler;
    }
    return present.firstOrNull;
  }

  /// Creates "Dom" on this person's account and makes it the household's, in place of one whose owner left. That one
  /// stays with them as it was; everything the household has goes to the new one with this push.
  Future<String> _createHome() async {
    final home = await _api.createCalendar(
      GoogleCalendarConfig.homeCalendarName,
      timeZone: GoogleCalendarConfig.timeZone,
    );
    _household = await _write((session, transaction) async {
      if (_household.googleCalendarId != null) {
        for (final deadline in await Deadline.db.find(session, transaction: transaction)) {
          final unsent = deadline.copyWith()
            ..googleEventId = null
            ..googleSyncedAt = null;
          await unsent.storeChanges(session, since: deadline, transaction: transaction);
        }
      }
      return _household
          .copyWith(googleCalendarId: home, googleCalendarOwnerId: _me.id)
          .storeChanges(
            session,
            since: _household,
            transaction: transaction,
            together: const {"googleCalendarId", "googleCalendarOwnerId"},
          );
    });
    return home;
  }

  /// Gives everyone in the household access to "Dom" on this person's account and takes it from those who left.
  Future<void> _shareHome(String home) async {
    final emails = <String>{};
    final gone = <Member>[];
    for (final member in _members) {
      final email = member.googleEmail?.toLowerCase();
      if (email == null || member.id == _me.id) continue;
      member.leftAt == null ? emails.add(email) : gone.add(member);
    }
    if (emails.isEmpty && gone.isEmpty) return;
    final shared = await _api.sharedWith(home);
    for (final email in emails.difference(shared)) {
      await _api.share(home, email);
    }
    for (final member in gone) {
      final email = member.googleEmail!.toLowerCase();
      // Two people on one Google account, or somebody back under a new account.
      if (!emails.contains(email) && email != this.email?.toLowerCase()) await _api.unshare(home, email);
      // Done with it. Someone who comes back brings it again.
      await _write(
        (session, transaction) => member.changeStored(
          session,
          (stored) => stored.leftAt == null ? stored : (stored.copyWith()..googleEmail = null),
          transaction: transaction,
        ),
      );
    }
  }

  /// Takes the "Dom" used so far off this person's calendar list when the household has another one now.
  Future<void> _rememberHome(String home) async {
    final previous = _prefs.getString(GoogleCalendarConfig.homeKey);
    if (previous == home) return;
    if (previous != null) {
      try {
        await _api.unsubscribe(previous);
      } on GoogleCalendarException catch (e) {
        if (!e.forbidden) rethrow;
      }
      await _prefs.remove("${GoogleCalendarConfig.syncTokenKey}$previous");
    }
    await _remember(GoogleCalendarConfig.homeKey, home);
  }

  /// Remembers this person's Google account; creates "Dom" and shares it when it is theirs, else joins it.
  Future<void> _prepare() async {
    final email = this.email;
    if (email != null && _me.googleEmail != email) {
      _me = await _write((session, transaction) {
        return _me.copyWith(googleEmail: email).storeChanges(session, since: _me, transaction: transaction);
      });
    }
    var home = _household.googleCalendarId;
    final abandoned = _owner?.leftAt != null;
    if ((home == null || abandoned) && _host(takesOver: abandoned)?.id == _me.id) {
      final old = home;
      if (old != null && _prefs.getString(GoogleCalendarConfig.homeKey) == null) {
        await _remember(GoogleCalendarConfig.homeKey, old);
      }
      home = await _createHome();
    }
    if (home != null && _owner?.id == _me.id) {
      try {
        await _shareHome(home);
      } on GoogleCalendarException catch (e) {
        if (!e.notFound) rethrow;
        return _missHome();
      }
    } else if (abandoned) {
      // Its owner left: rows of "Dom" wait for whoever takes over.
      home = null;
    } else if (home != null) {
      try {
        await _api.subscribe(home);
      } on GoogleCalendarException catch (e) {
        // Not shared with this account yet: the owner's phone does it after this person's e-mail syncs.
        if (!e.notFound && !e.forbidden) rethrow;
        home = null;
      }
    }
    if (home != null) await _rememberHome(home);
    _home = home;
  }

  /// Reads Google's changes of one calendar.
  Future<_Pulled> _pull(String calendarId, {String? apiId}) async {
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

    return (
      calendarId: calendarId,
      events: [for (final json in items) googleEventFrom(json)],
      tokenKey: tokenKey,
      nextToken: nextToken,
    );
  }

  /// Applies what was [pulled] locally. What is there goes first and what is gone last: an event given to another
  /// calendar in Google is gone from one and new in the other, and its row has to move, not to be deleted.
  Future<void> _apply(List<_Pulled> pulled) async {
    final now = clock.now().toUtc();
    final known = _readKnown();
    _checkActive();
    await _write((session, transaction) async {
      for (final gone in const [false, true]) {
        for (final (:calendarId, :events, tokenKey: _, nextToken: _) in pulled) {
          final writer = GoogleEventWriter(
            session,
            transaction,
            calendarId: calendarId,
            home: calendarId == _home,
            me: _me.id!,
            now: now,
            inGoogle: (id) => known.containsKey(id.uuid),
            onOverwritten: _overwritten.add,
          );
          for (final event in events.where((event) => event.cancelled == gone)) {
            await writer.apply(event);
          }
        }
      }
    });
    for (final (calendarId: _, events: _, :tokenKey, :nextToken) in pulled) {
      if (nextToken != null) await _remember(tokenKey, nextToken);
    }
  }

  /// The calendar a row belongs in on this phone, or null when it is the other person's.
  String? _calendarOf(UuidValue? memberId) => memberId == null ? _home : (memberId == _me.id ? _mine : null);

  /// Whether this person can change [calendarId]: theirs, or the household's "Dom". Not one whose owner left, and not
  /// someone else's own: their phone takes the event out of it.
  bool _reaches(String calendarId) => calendarId == _mine || calendarId == _home;

  /// Sends rows changed in the app and deletes in Google what was deleted in the app.
  Future<void> _push() async {
    final sentEvents = <_Sent<CalendarEvent>>[];
    final sentDeadlines = <_Sent<Deadline>>[];
    try {
      await _sendEvents(sentEvents);
      await _sendDeadlines(sentDeadlines);
    } finally {
      // Also when the run ends half-way: a row moved between calendars must not look deleted in the old one.
      if (sentEvents.isNotEmpty || sentDeadlines.isNotEmpty) await _markSent(sentEvents, sentDeadlines);
    }
    await _deleteGone({
      for (final (:row, :place, updated: _) in sentEvents) row.id!.uuid: place,
      for (final (:row, :place, updated: _) in sentDeadlines) row.id!.uuid: place,
    });
  }

  Future<void> _sendEvents(List<_Sent<CalendarEvent>> sent) async {
    final events = await CalendarEvent.db.find(_session);
    // Where the series sent in this run are now: their days follow them.
    final places = <UuidValue, _Place>{};
    // Series before their days: Google knows a day only once its series has it.
    for (final event in events) {
      _checkActive();
      if (event.recurringEventId != null || event.busyOnly) continue;
      final calendarId = _calendarOf(event.memberId);
      // Someone else's calendar, or "Dom" while it can't be reached.
      if (calendarId == null) continue;
      final previous = event.googleCalendarId;
      // Still in a "Dom" the household doesn't use anymore.
      final leftBehind = calendarId == _home && previous != null && !_reaches(previous);
      if (!leftBehind && !pendingForGoogle(updatedAt: event.updatedAt, syncedAt: event.googleSyncedAt)) continue;
      final old = event.googleEventId;
      final body = eventToGoogle(event.copyWith(googleEventId: previous == calendarId ? old : null));
      final eventId = body["id"]! as String;
      DateTime? updated;
      final done = await _unlessRefused(() async {
        if (previous != null && old != null && _reaches(previous) && (previous != calendarId || old != eventId)) {
          await _api.delete(_apiId(previous), old);
        }
        final known = previous == calendarId && old != null && event.googleSyncedAt != null;
        updated = await _put(_apiId(calendarId), body, known: known);
        return true;
      });
      if (!done) continue;
      final place = (calendarId: calendarId, eventId: eventId);
      places[event.id!] = place;
      sent.add((row: event, place: place, updated: updated));
    }
    await _sendDays(events, places, sent);
  }

  /// Sends the changed days of series. All of them first leave the places they had: a series moved by a day gives each
  /// of its changed days the place of the next one.
  Future<void> _sendDays(
    List<CalendarEvent> events,
    Map<UuidValue, _Place> places,
    List<_Sent<CalendarEvent>> sent,
  ) async {
    final index = SeriesIndex(events);
    final days = [
      for (final event in events)
        if (event.recurringEventId != null && !event.busyOnly)
          if (index.of(event) case final series?) ?_dayToSend(event, series, places[series.id!]),
    ];
    final taken = {for (final day in days) day.place};
    final pending = days.where((day) => day.pending).toList();
    for (final (:day, :series, :seriesId, body: _, :place, pending: _) in pending) {
      _checkActive();
      final (previous, old) = (day.googleCalendarId, day.googleEventId);
      if (previous == null || old == null || !_reaches(previous)) continue;
      final from = (calendarId: previous, eventId: old);
      if (from == place || taken.contains(from)) continue;
      // Still a day of the series: it goes on as planned.
      final planned = previous == place.calendarId ? _plannedDay(series, seriesId, old) : null;
      await _unlessRefused(() async {
        if (planned == null) {
          await _api.delete(_apiId(previous), old);
        } else {
          await _api.update(_apiId(previous), old, {"status": "confirmed", ...planned});
        }
        return true;
      });
    }
    for (final (:day, series: _, seriesId: _, :body, :place, pending: _) in pending) {
      _checkActive();
      DateTime? updated;
      final done = await _unlessRefused(() async {
        try {
          final event = {"status": "confirmed", ...body};
          updated = googleUpdated(await _api.update(_apiId(place.calendarId), place.eventId, event));
          return true;
        } on GoogleCalendarException catch (e) {
          if (e.notFound) return false; // its series is not in Google yet; next sync
          rethrow;
        }
      });
      if (done) sent.add((row: day, place: place, updated: updated));
    }
  }

  /// Where the changed [day] of [series] belongs, which was sent to [sentTo] in this run; null when that is not for
  /// this phone to write.
  _DayToSend? _dayToSend(CalendarEvent day, CalendarEvent series, _Place? sentTo) {
    final calendarId = sentTo?.calendarId ?? series.googleCalendarId ?? _calendarOf(series.memberId);
    // Someone else's calendar, or "Dom" while it can't be reached.
    if (calendarId == null || !_reaches(calendarId)) return null;
    final previous = day.googleCalendarId;
    // A day of another person's own copy of the event.
    if (day.memberId != series.memberId && previous != null && !_reaches(previous)) return null;
    final seriesId = sentTo?.eventId ?? series.googleEventId ?? googleIdOf(series.id!);
    final body = _dayBody(
      day.copyWith(googleEventId: previous == calendarId ? day.googleEventId : null),
      series,
      seriesId,
    );
    return (
      day: day,
      series: series,
      seriesId: seriesId,
      body: body,
      place: (calendarId: calendarId, eventId: body["id"]! as String),
      pending:
          previous != calendarId ||
          day.recurringEventId != seriesId ||
          pendingForGoogle(updatedAt: day.updatedAt, syncedAt: day.googleSyncedAt),
    );
  }

  Map<String, Object?> _dayBody(CalendarEvent day, CalendarEvent series, String seriesId) =>
      eventToGoogle(day.copyWith(recurringEventId: seriesId), seriesAllDay: series.allDay);

  /// The Google body of the day of [series] with the id [eventId] as the series plans it, null when it has no such day
  /// (anymore).
  Map<String, Object?>? _plannedDay(CalendarEvent series, String seriesId, String eventId) {
    final day = eventId.startsWith("${seriesId}_") ? DateTime.tryParse(eventId.substring(seriesId.length + 1)) : null;
    if (day == null) return null;
    for (final planned in expandEvents([series], addDays(dateOnly(day), -1), addDays(dateOnly(day), 2))) {
      final body = _dayBody(planned.copyWith()..googleEventId = null, series, seriesId);
      if (body["id"] == eventId) return body;
    }
    return null;
  }

  Future<void> _sendDeadlines(List<_Sent<Deadline>> sent) async {
    final home = _home;
    if (home == null) return;
    for (final deadline in await Deadline.db.find(_session)) {
      _checkActive();
      if (deadline.deletedInGoogleAt != null) continue;
      if (!pendingForGoogle(updatedAt: deadline.updatedAt, syncedAt: deadline.googleSyncedAt)) continue;
      final body = deadlineToGoogle(deadline);
      DateTime? updated;
      final done = await _unlessRefused(() async {
        final known = deadline.googleEventId != null && deadline.googleSyncedAt != null;
        updated = await _put(home, body, known: known);
        return true;
      });
      if (!done) continue;
      sent.add((row: deadline, place: (calendarId: home, eventId: body["id"]! as String), updated: updated));
    }
  }

  /// Marks what was sent as in sync, by Google's own time of the change: with the next pull it comes back, and has to
  /// be told apart from a change someone made there. A row edited again meanwhile stays pending for the next sync.
  Future<void> _markSent(List<_Sent<CalendarEvent>> events, List<_Sent<Deadline>> deadlines) {
    final now = clock.now().toUtc();
    ({DateTime updatedAt, DateTime syncedAt}) stamps(DateTime? google, {required DateTime? sent, DateTime? current}) {
      final syncedAt = google ?? now;
      if (sent == current) return (updatedAt: syncedAt, syncedAt: syncedAt);
      final edited = current ?? now;
      return (updatedAt: edited.isAfter(syncedAt) ? edited : editedAt(syncedAt), syncedAt: syncedAt);
    }

    return _write((session, transaction) async {
      for (final (row: sent, :place, :updated) in events) {
        final current = await CalendarEvent.db.findById(session, sent.id!, transaction: transaction);
        if (current == null) continue;
        final (:updatedAt, :syncedAt) = stamps(updated, sent: sent.updatedAt, current: current.updatedAt);
        await current
            .copyWith(
              googleEventId: place.eventId,
              googleCalendarId: place.calendarId,
              updatedAt: updatedAt,
              googleSyncedAt: syncedAt,
            )
            .storeChanges(session, since: current, transaction: transaction);
        final oldId = sent.googleEventId ?? googleIdOf(sent.id!);
        if (sent.recurrence == null || sent.recurringEventId != null || oldId == place.eventId) continue;
        // The series has a new id in its new calendar: its days point to it.
        for (final day in await seriesDays(session, sent, transaction: transaction)) {
          await day
              .copyWith(recurringEventId: place.eventId)
              .storeChanges(session, since: day, transaction: transaction);
        }
      }
      for (final (row: sent, :place, :updated) in deadlines) {
        final current = await Deadline.db.findById(session, sent.id!, transaction: transaction);
        if (current == null) continue;
        final (:updatedAt, :syncedAt) = stamps(updated, sent: sent.updatedAt, current: current.updatedAt);
        await current
            .copyWith(googleEventId: place.eventId, updatedAt: updatedAt, googleSyncedAt: syncedAt)
            .storeChanges(session, since: current, transaction: transaction);
      }
    });
  }

  /// Deletes in Google the rows this phone had there, or has just [sent], that are gone locally: they were deleted in
  /// the app, here or on the other phone; also those that live in another calendar now. Remembers what is in Google
  /// now.
  Future<void> _deleteGone(Map<String, _Place> sent) async {
    // Asked before reading the rows: a round that ends in between says nothing about what was read.
    final complete = _complete();
    var heldBack = false;
    final events = await CalendarEvent.db.find(_session);
    final deadlines = await Deadline.db.find(_session);
    // Left the household during this run: its rows may be missing above for that reason alone.
    if (await Household.db.findById(_session, _household.id!) == null) return;

    final home = _home;
    final present = {for (final event in events) event.id!.uuid, for (final deadline in deadlines) deadline.id!.uuid};
    final calendars = {for (final event in events) event.id!.uuid: ?event.googleCalendarId};
    final known = <String, _Place>{
      for (final event in events)
        if ((event.googleCalendarId, event.googleEventId) case (final calendarId?, final eventId?)
            when event.googleSyncedAt != null && (calendarId == _mine || calendarId == home))
          event.id!.uuid: (calendarId: calendarId, eventId: eventId),
      if (home != null)
        for (final deadline in deadlines)
          if (deadline.googleEventId case final eventId? when deadline.googleSyncedAt != null)
            deadline.id!.uuid: (calendarId: home, eventId: eventId),
    };
    for (final MapEntry(key: id, value: place) in {..._readKnown(), ...sent}.entries) {
      _checkActive();
      if (!_reaches(place.calendarId)) {
        // "Dom" can't be reached now: what was deleted from it is deleted there later. In a "Dom" the household doesn't
        // use anymore everything stays.
        if (home == null) known.putIfAbsent(id, () => place);
        continue;
      }
      // Given by the other phone to another calendar: only this one can take it out of its person's own.
      final moved = (calendars[id] ?? place.calendarId) != place.calendarId;
      if (present.contains(id) && !moved) continue;
      if (!present.contains(id) && !complete) {
        known[id] = place;
        heldBack = true;
        continue;
      }
      final deleted = await _unlessRefused(() async {
        await _api.delete(_apiId(place.calendarId), place.eventId);
        return true;
      });
      if (!deleted) known.putIfAbsent(id, () => place);
    }
    await _remember(
      GoogleCalendarConfig.knownKey,
      jsonEncode({
        for (final MapEntry(:key, :value) in known.entries) key: [value.calendarId, value.eventId],
      }),
    );
    if (heldBack) _onDeletesHeldBack();
  }

  /// Writes an event to Google. One [known] to be there is updated: Google's own ids ("abc_R20261208") are refused when
  /// inserted. One that is gone is added again. Returns when Google changed it, by its own clock.
  Future<DateTime?> _put(String apiId, Map<String, Object?> body, {required bool known}) async {
    final event = {...body, "status": "confirmed"};
    if (known) {
      try {
        return googleUpdated(await _api.update(apiId, body["id"]! as String, event));
      } on GoogleCalendarException catch (e) {
        if (!e.notFound) rethrow;
      }
    }
    return googleUpdated(await _api.insert(apiId, event));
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
