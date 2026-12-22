import "package:domownik_client/domownik_client.dart";
import "package:serverpod_database/serverpod_database.dart";

import "../i18n/strings.g.dart";
import "../utils/dates.dart";
import "../utils/google_event_mapping.dart";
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
  final void Function(OverwrittenDeadline deadline) _onOverwritten;

  /// Stores [google] as an event or, in "Dom", as a deadline; a cancelled one is taken away.
  Future<void> apply(GoogleEvent google) async {
    final ownId = rowIdOfGoogleId(google.id);
    if (_home && ownId != null) {
      final deadline = await Deadline.db.findById(_session, ownId, transaction: _transaction);
      if (deadline != null) {
        await _applyDeadline(deadline, google);
        return;
      }
    }
    var row = ownId == null ? null : await CalendarEvent.db.findById(_session, ownId, transaction: _transaction);
    row ??= await CalendarEvent.db.findFirstRow(
      _session,
      where: (t) => t.googleEventId.equals(google.id),
      transaction: _transaction,
    );
    final rowId = row?.id ?? ownId ?? pulledRowId(_calendarId, google.id);
    row ??= await CalendarEvent.db.findById(_session, rowId, transaction: _transaction);

    if (google.cancelled && google.recurringEventId == null) {
      if (row != null) await CalendarEvent.db.deleteRow(_session, row, transaction: _transaction);
      return;
    }
    final startsAt = google.startsAt;
    if (!google.cancelled && startsAt == null) return;

    // An all-day event added by hand to "Dom" in Google goes to the safe as an "other" deadline to fill in.
    if (_home && row == null && google.allDay && google.recurrence == null && google.recurringEventId == null) {
      final existing = await Deadline.db.findById(_session, rowId, transaction: _transaction);
      if (existing == null) {
        await Deadline.db.insertRow(
          _session,
          Deadline(
            id: rowId,
            title: google.title,
            type: DeadlineType.other,
            dueOn: startsAt!,
            repeat: DeadlineRepeat.once,
            notes: google.notes,
            googleEventId: google.id,
            updatedAt: _now,
            googleSyncedAt: _now,
            createdAt: _now,
          ),
          transaction: _transaction,
        );
      } else {
        await _applyDeadline(existing, google);
      }
      return;
    }

    final hidden = google.private && !_home;
    final note = row != null && pendingForGoogle(updatedAt: row.updatedAt, syncedAt: row.googleSyncedAt)
        ? overwrittenParts(row, google)
        : const <String>[];
    final seriesStart = google.originalStartsAt;
    final updated = CalendarEvent(
      id: rowId,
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
      updatedAt: _now,
      googleSyncedAt: _now,
      conflictNote: note.isEmpty ? row?.conflictNote : t.calendar.google.overwritten(parts: _partNames(note)),
      createdAt: row?.createdAt ?? _now,
    );
    if (row == null) {
      await CalendarEvent.db.insertRow(_session, updated, transaction: _transaction);
    } else {
      await updated.storeChanges(_session, since: row, transaction: _transaction);
    }
  }

  Future<void> _applyDeadline(Deadline deadline, GoogleEvent google) async {
    if (google.cancelled) {
      if (deadline.deletedInGoogleAt == null) {
        await deadline
            .copyWith(deletedInGoogleAt: _now, googleSyncedAt: _now, updatedAt: _now)
            .storeChanges(_session, since: deadline, transaction: _transaction);
      }
      return;
    }
    final day = google.startsAt;
    if (day == null) return;
    final pending = pendingForGoogle(updatedAt: deadline.updatedAt, syncedAt: deadline.googleSyncedAt);
    if (pending && (deadline.title != google.title || deadline.dueOn != day)) {
      _onOverwritten((title: google.title, previousTitle: deadline.title, previousDay: readDay(deadline.dueOn)));
    }
    await deadline
        .copyWith(
          title: google.title,
          dueOn: day,
          notes: google.notes ?? deadline.notes,
          googleEventId: google.id,
          updatedAt: _now,
          googleSyncedAt: _now,
        )
        .storeChanges(_session, since: deadline, transaction: _transaction);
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
