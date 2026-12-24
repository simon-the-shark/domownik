import "package:domownik_client/domownik_client.dart";
import "package:serverpod_database/serverpod_database.dart";
import "package:serverpod_offline_sync_client/serverpod_offline_sync_client.dart" show IncludeTombstonedRows;

import "../i18n/strings.g.dart";
import "../utils/dates.dart";
import "../utils/google_event_mapping.dart";
import "../utils/recurrence.dart";
import "../utils/series_days.dart";
import "../utils/store_changes.dart";

/// A deadline changed both in the app and in Google: Google's version stayed, and this is what the app had.
typedef OverwrittenDeadline = ({String title, String previousTitle, DateTime previousDay});

/// Applies what Google sent for one calendar to the local rows, in one transaction.
class GoogleEventWriter {
  GoogleEventWriter(
    this._session,
    this._transaction, {
    required this._calendarId,
    required this._home,
    required this._me,
    required this._now,
    required this._inGoogle,
    required this._onOverwritten,
  });

  final DatabaseSession _session;
  final Transaction _transaction;
  final String _calendarId;

  /// Whether the calendar is the shared "Dom".
  final bool _home;

  /// This phone's person, whose events the other calendar holds.
  final UuidValue _me;
  final DateTime _now;

  /// Whether this phone has the row with this id in Google already: when it is missing here, it was deleted in the app.
  final bool Function(UuidValue rowId) _inGoogle;
  final void Function(OverwrittenDeadline deadline) _onOverwritten;

  /// Stores [google] as an event or, in "Dom", as a deadline; a cancelled one is taken away.
  Future<void> apply(GoogleEvent google) async {
    final ownId = rowIdOfGoogleId(google.id);
    final pulledId = pulledRowId(_calendarId, google.id);
    if (_home) {
      for (final id in [?ownId, pulledId]) {
        final deadline = await Deadline.db.findById(_session, id, transaction: _transaction);
        if (deadline != null) return _applyDeadline(deadline, google);
      }
    }
    final (:row, :newId) = await _rowOf(google, ownId, pulledId);
    if (row != null) {
      final pending = pendingForGoogle(updatedAt: row.updatedAt, syncedAt: row.googleSyncedAt);
      if (pending && knownFromGoogle(google, syncedAt: row.googleSyncedAt)) return;
    }

    if (google.cancelled && google.recurringEventId == null) {
      if (row != null && _livesHere(row)) {
        // The changed days of a series go with it; Google doesn't tell about them.
        final days = row.recurrence == null
            ? const <CalendarEvent>[]
            : await seriesDays(_session, row, transaction: _transaction);
        await CalendarEvent.db.delete(_session, [...days, row], transaction: _transaction);
      }
      return;
    }
    final startsAt = google.startsAt;
    if (!google.cancelled && startsAt == null) return;

    if (row == null) {
      // Made in the app on another phone: its row comes with our own sync. One made here from Google would only have
      // what Google knows and could win over it (a deadline without its category, person and repeating).
      if (_home && ownId != null && !await _putBack(google, ownId)) return;
      if (newId == null || _inGoogle(newId)) return;
      if (await _asPlanned(google)) return;
      // An all-day event added by hand to "Dom" in Google goes to the safe as an "other" deadline to fill in. One of
      // several days is no deadline.
      final single = google.allDay && google.endsAt == null;
      if (_home && single && google.recurrence == null && google.recurringEventId == null) {
        await _insertDeadline(pulledId, google);
        return;
      }
    }

    final stamp = google.updated ?? _now;
    final hidden = google.private && !_home;
    final note = row != null && pendingForGoogle(updatedAt: row.updatedAt, syncedAt: row.googleSyncedAt)
        ? overwrittenParts(row, google)
        : const <String>[];
    final seriesStart = google.originalStartsAt;
    final updated = google.cancelled && row != null
        // Google tells little more about a day that is off than that it is.
        ? row.copyWith(cancelled: true, updatedAt: stamp, googleSyncedAt: stamp)
        : CalendarEvent(
            id: row?.id ?? newId,
            title: hidden ? "" : google.title,
            startsAt: startsAt ?? seriesStart ?? _now,
            endsAt: google.endsAt,
            allDay: google.allDay,
            place: hidden ? null : google.place,
            notes: hidden ? null : google.notes,
            memberId: _home ? null : _me,
            googleEventId: google.id,
            googleCalendarId: _calendarId,
            recurrence: google.recurrence,
            recurringEventId: google.recurringEventId,
            originalStartsAt: seriesStart,
            cancelled: google.cancelled,
            busyOnly: hidden,
            updatedAt: stamp,
            googleSyncedAt: stamp,
            conflictNote: note.isEmpty ? row?.conflictNote : t.calendar.google.overwritten(parts: _partNames(note)),
            createdAt: row?.createdAt ?? _now,
          );
    if (row == null) {
      await CalendarEvent.db.insertRow(_session, updated, transaction: _transaction);
    } else if (_differs(row, updated, syncedAt: row.googleSyncedAt, updatedAt: row.updatedAt)) {
      await updated.storeChanges(_session, since: row, transaction: _transaction);
    }
  }

  /// The row [google] is about: the one in this calendar, or one moved here in Google from another calendar. The other
  /// calendar's row stays as it is when this is only a copy of that event: the same invitation in two people's
  /// calendars has one Google id. Without a row, `newId` is the id for one (null when another calendar's rows have
  /// both).
  Future<({CalendarEvent? row, UuidValue? newId})> _rowOf(
    GoogleEvent google,
    UuidValue? ownId,
    UuidValue pulledId,
  ) async {
    final rows = await CalendarEvent.db.find(
      _session,
      where: (t) => t.googleEventId.equals(google.id) | t.id.inSet({?ownId, pulledId}),
      transaction: _transaction,
    );
    bool isHere(CalendarEvent row) => row.googleCalendarId == null
        ? row.memberId == (_home ? null : _me)
        : !google.cancelled && !google.guest && (_home || row.memberId == null || row.memberId == _me);
    final row = rows.where((row) => row.googleCalendarId == _calendarId).firstOrNull ?? rows.where(isHere).firstOrNull;
    final used = {for (final row in rows) row.id};
    return (row: row, newId: [?ownId, pulledId].where((id) => !used.contains(id)).firstOrNull);
  }

  /// Whether [google] is a day of a series that is just as the series plans it: put back after a changed day moved on.
  /// It needs no row of its own, which would not follow the series anymore.
  Future<bool> _asPlanned(GoogleEvent google) async {
    final original = google.originalStartsAt;
    if (google.cancelled || google.recurringEventId == null || original == null) return false;
    final series = await CalendarEvent.db.findFirstRow(
      _session,
      where: (t) => t.googleEventId.equals(google.recurringEventId) & t.googleCalendarId.equals(_calendarId),
      transaction: _transaction,
    );
    if (series == null || series.recurrence == null) return false;
    return expandEvents([series], addDays(dateOnly(original), -1), addDays(dateOnly(original), 2)).any(
      (day) =>
          day.originalStartsAt!.isAtSameMomentAs(original) &&
          day.allDay == google.allDay &&
          day.startsAt == google.startsAt &&
          day.endsAt == google.endsAt &&
          day.title == google.title &&
          day.place == google.place &&
          day.notes == google.notes,
    );
  }

  /// Whether [google] was in the app with the id [rowId], was deleted, and has changed in Google since: someone put it
  /// back there. One deleted here a moment ago is as it was and stays deleted.
  Future<bool> _putBack(GoogleEvent google, UuidValue rowId) async {
    final row = await CalendarEvent.db.findFirstRow(
      _session,
      where: (t) => t.id.equals(rowId) & t.includeHiddenRows,
      transaction: _transaction,
    );
    final syncedAt = row?.googleSyncedAt;
    return syncedAt != null && !knownFromGoogle(google, syncedAt: syncedAt);
  }

  /// Whether [row] is in this calendar and stays there: one moved in the app to another calendar is deleted here by the
  /// app itself. One never sent yet can't have been deleted in Google.
  bool _livesHere(CalendarEvent row) =>
      row.googleSyncedAt != null && row.googleCalendarId == _calendarId && row.memberId == (_home ? null : _me);

  /// Whether Google brings something new: values, or an answer to an edit that waited. Without it nothing is written,
  /// so a push coming back does not touch what the other phone may be changing.
  bool _differs<T extends TableRow<UuidValue?>>(
    T row,
    T updated, {
    required DateTime? syncedAt,
    required DateTime? updatedAt,
  }) =>
      pendingForGoogle(updatedAt: updatedAt, syncedAt: syncedAt) ||
      !row.sameValuesAs(updated, except: const {"updatedAt", "googleSyncedAt"});

  Future<void> _insertDeadline(UuidValue id, GoogleEvent google) => Deadline.db.insertRow(
    _session,
    Deadline(
      id: id,
      title: google.title,
      type: DeadlineType.other,
      dueOn: google.startsAt!,
      repeat: DeadlineRepeat.once,
      notes: google.notes,
      googleEventId: google.id,
      updatedAt: google.updated ?? _now,
      googleSyncedAt: google.updated ?? _now,
      createdAt: _now,
    ),
    transaction: _transaction,
  );

  Future<void> _applyDeadline(Deadline deadline, GoogleEvent google) async {
    final pending = pendingForGoogle(updatedAt: deadline.updatedAt, syncedAt: deadline.googleSyncedAt);
    if (pending && knownFromGoogle(google, syncedAt: deadline.googleSyncedAt)) return;
    final stamp = google.updated ?? _now;
    if (google.cancelled) {
      // Never sent yet: Google still has the one deleted in the app before it was put back.
      if (deadline.googleSyncedAt != null && deadline.deletedInGoogleAt == null) {
        await deadline
            .copyWith(deletedInGoogleAt: _now, googleSyncedAt: stamp, updatedAt: stamp)
            .storeChanges(_session, since: deadline, transaction: _transaction);
      }
      return;
    }
    final startsAt = google.startsAt;
    if (startsAt == null) return;
    final day = google.allDay ? startsAt : storeDay(dateOnly(startsAt));
    if (pending && (deadline.title != google.title || deadline.dueOn != day)) {
      _onOverwritten((title: google.title, previousTitle: deadline.title, previousDay: readDay(deadline.dueOn)));
    }
    // Back in Google, so nothing is left to confirm.
    final updated =
        deadline.copyWith(
            title: google.title,
            dueOn: day,
            googleEventId: google.id,
            updatedAt: stamp,
            googleSyncedAt: stamp,
          )
          ..notes = google.notes
          ..deletedInGoogleAt = null;
    if (_differs(deadline, updated, syncedAt: deadline.googleSyncedAt, updatedAt: deadline.updatedAt)) {
      await updated.storeChanges(_session, since: deadline, transaction: _transaction);
    }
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
}
