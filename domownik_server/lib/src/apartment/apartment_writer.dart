import "package:serverpod/serverpod.dart";
import "package:serverpod_offline_sync_server/serverpod_offline_sync_server.dart";

import "../core/days.dart";
import "../core/household_access.dart";
import "../core/store_changes.dart";
import "../generated/protocol.dart";
import "apartment_snapshot.dart";
import "apartment_texts.dart";
import "tomojdom_data.dart";
import "tomojdom_token.dart";

/// How long a meeting is planned in the calendar (ToMojDom gives only the start).
const meetingLength = Duration(hours: 2);

/// Writes [snapshot] into the household space of [account], as its owner (or another member who can write).
Future<void> writeApartment(Session session, TomojdomAccount account, ApartmentSnapshot snapshot) async {
  final space = account.spaceUuid;
  final writer = await householdWriter(session, space, preferred: account.ownerUserId);
  if (writer == null) throw const TomojdomApiException(ApartmentError.notMember);
  await session.db.transactionForUser(writer, (transaction) async {
    final links = await TomojdomLink.db.find(
      session,
      where: (t) => t.spaceUuid.equals(space),
      transaction: transaction,
    );
    await _ApartmentWriter(
      session,
      transaction,
      space: space,
      writer: writer,
      snapshot: snapshot,
      links: {for (final link in links) link.key: link.rowId},
    ).write();
  }, spaceId: space);
}

/// Removes what ToMojDom wrote only for the apartment screen (balances, ledger, notices) and the links. Rent,
/// deadlines and meetings stay: they are the household's own rows now.
Future<void> clearApartment(Session session, TomojdomAccount account) async {
  final space = account.spaceUuid;
  final writer = await householdWriter(session, space);
  if (writer == null) {
    await TomojdomLink.db.deleteWhere(session, where: (t) => t.spaceUuid.equals(space));
    return;
  }
  await session.db.transactionForUser(writer, (transaction) async {
    await TomojdomLink.db.deleteWhere(session, where: (t) => t.spaceUuid.equals(space), transaction: transaction);
    // The writer may be in other households, too; without the space the rows of all of them would go.
    await ApartmentBalance.db.deleteWhere(session, where: (t) => t.spaceEquals(space), transaction: transaction);
    await ApartmentEntry.db.deleteWhere(session, where: (t) => t.spaceEquals(space), transaction: transaction);
    await ApartmentNotice.db.deleteWhere(session, where: (t) => t.spaceEquals(space), transaction: transaction);
  }, spaceId: space);
}

/// One [writeApartment], inside its transaction.
///
/// Two kinds of rows: the apartment screen's own (balances, ledger, notices) are kept the same as the portal, and the
/// household's (the rent, deadlines, meetings) are created once and then only followed, as people edit them.
/// [links] (key → row id) tell which of the latter were already created.
class _ApartmentWriter {
  _ApartmentWriter(
    this.session,
    this.transaction, {
    required this.space,
    required this.writer,
    required this.snapshot,
    required this.links,
  });

  final Session session;
  final Transaction transaction;
  final UuidValue space;
  final UuidValue writer;
  final ApartmentSnapshot snapshot;
  final Map<String, UuidValue> links;
  final now = DateTime.now().toUtc();

  /// Reads cover every household the writer is in, so each one of rows of a whole table names the [space].
  Future<void> write() async {
    await _writeBalances();
    await _writeLedger();
    await _writeNotices();
    await _writeRent();
    await _writeDues();
    if (isPaidUp(snapshot)) await _closePaidDues();
    await _writeMeetings();
  }

  Future<void> _writeBalances() async => _mirror(
    stored: await ApartmentBalance.db.find(session, where: (t) => t.spaceEquals(space), transaction: transaction),
    wanted: balancesOf(snapshot, now),
    keyOf: (row) => row.accountKey,
    onto: (wanted, stored) => wanted.copyWith(id: stored.id),
  );

  /// The ledger of the years read, and the current charge.
  Future<void> _writeLedger() async {
    final years = snapshot.ledger.keys.toSet();
    final stored = await ApartmentEntry.db.find(session, where: (t) => t.spaceEquals(space), transaction: transaction);
    await _mirror(
      stored: [
        for (final row in stored)
          if (row.kind == ApartmentEntryKind.currentCharge || years.contains(row.month.year)) row,
      ],
      wanted: entriesOf(snapshot, now),
      keyOf: (row) => row.key,
      onto: (wanted, stored) => wanted.copyWith(id: stored.id),
    );
  }

  /// Notices of the kinds read; a notice keeps the time it first came (that is what makes it "new").
  Future<void> _writeNotices() async {
    final kinds = readNoticeKinds(snapshot);
    final stored = await ApartmentNotice.db.find(session, where: (t) => t.spaceEquals(space), transaction: transaction);
    await _mirror(
      stored: [
        for (final row in stored)
          if (kinds.contains(row.kind)) row,
      ],
      wanted: noticesOf(snapshot, now),
      keyOf: (row) => row.key,
      onto: (wanted, stored) => wanted.copyWith(id: stored.id, createdAt: stored.createdAt),
    );
  }

  /// The rent as a recurring charge: created once, then only its amount follows the community's rates.
  Future<void> _writeRent() async {
    final rent = rentOf(snapshot, now);
    if (rent == null) return;
    const key = "charge";
    if (links[key] case final id?) {
      final charge = await RecurringCharge.db.findById(session, id, transaction: transaction);
      if (charge == null) return;
      await charge.copyWith(amount: rent.amount).storeChanges(session, since: charge, transaction: transaction);
      return;
    }
    final me = await Member.db.findFirstRow(
      session,
      where: (t) => t.userId.equals(writer) & t.spaceEquals(space),
      transaction: transaction,
    );
    final charge = await RecurringCharge.db.insertRow(
      session,
      RecurringCharge(
        title: ApartmentTexts.rent,
        amount: rent.amount,
        dayOfMonth: rent.day,
        category: ExpenseCategory.bills,
        // Only A and B settle the expenses; rent set up by anyone else is paid from the joint account.
        payerId: me?.slot == MemberSlot.other ? null : me?.id,
        split: SplitKind.household,
        variable: false,
        active: true,
        createdAt: now,
      ),
      transaction: transaction,
    );
    await _link(key, charge.id!);
  }

  /// Each coming due as a deadline in the safe (and so in "Dom").
  Future<void> _writeDues() async {
    for (final due in duesOf(snapshot, now)) {
      final notes = dueNotes(due);
      if (links[due.key] case final id?) {
        final deadline = await Deadline.db.findById(session, id, transaction: transaction);
        if (deadline == null || deadline.doneAt != null || deadline.notes == notes) continue;
        await deadline
            .copyWith(notes: notes, updatedAt: now)
            .storeChanges(session, since: deadline, transaction: transaction);
        continue;
      }
      final deadline = await Deadline.db.insertRow(
        session,
        Deadline(
          title: ApartmentTexts.due,
          type: DeadlineType.invoice,
          dueOn: due.dueOn,
          repeat: DeadlineRepeat.once,
          notes: notes,
          updatedAt: now,
          createdAt: now,
        ),
        transaction: transaction,
      );
      await _link(due.key, deadline.id!);
    }
  }

  /// Marks the dues that came as done.
  Future<void> _closePaidDues() async {
    final dueIds = {
      for (final MapEntry(:key, :value) in links.entries)
        if (key.startsWith(dueKeyPrefix)) value,
    };
    if (dueIds.isEmpty) return;
    final open = await Deadline.db.find(
      session,
      where: (t) => t.id.inSet(dueIds) & t.doneAt.equals(null),
      transaction: transaction,
    );
    final today = utcDay(now);
    for (final deadline in open.where((deadline) => !deadline.dueOn.isAfter(today))) {
      await deadline
          .copyWith(doneAt: now, updatedAt: now)
          .storeChanges(session, since: deadline, transaction: transaction);
    }
  }

  /// Meetings in the "Dom" calendar.
  Future<void> _writeMeetings() async {
    for (final meeting in snapshot.meetings ?? const <TomojdomMeeting>[]) {
      final startsAt = meeting.startsAt;
      if (startsAt == null || startsAt.isBefore(now)) continue;
      final endsAt = startsAt.add(meetingLength);
      final key = "meeting:${meeting.key}";
      if (links[key] case final id?) {
        final event = await CalendarEvent.db.findById(session, id, transaction: transaction);
        if (event == null || event.deletedAt != null || event.startsAt == startsAt) continue;
        await event
            .copyWith(startsAt: startsAt, endsAt: endsAt, updatedAt: now)
            .storeChanges(session, since: event, transaction: transaction);
        continue;
      }
      final event = await CalendarEvent.db.insertRow(
        session,
        CalendarEvent(
          title: meeting.title.isEmpty ? ApartmentTexts.meeting : meeting.title,
          startsAt: startsAt,
          endsAt: endsAt,
          allDay: false,
          place: meeting.place,
          notes: [?meeting.link, ApartmentTexts.fromTomojdom].join("\n"),
          updatedAt: now,
          createdAt: now,
        ),
        transaction: transaction,
      );
      await _link(key, event.id!);
    }
  }

  /// Remembers the row made for [key]. In the same transaction as the row: one without the other would make a second
  /// row on the next sync.
  Future<void> _link(String key, UuidValue rowId) async {
    links[key] = rowId;
    await TomojdomLink.db.insertRow(
      session,
      TomojdomLink(spaceUuid: space, key: key, rowId: rowId, createdAt: now),
      transaction: transaction,
    );
  }

  /// Makes the [stored] rows the same as the [wanted] ones, matched by [keyOf]; [onto] gives a wanted row the
  /// identity of the stored one.
  Future<void> _mirror<T extends TableRow<UuidValue?>>({
    required List<T> stored,
    required List<T> wanted,
    required String Function(T row) keyOf,
    required T Function(T wanted, T stored) onto,
  }) async {
    final plan = planMirror(stored: stored, wanted: wanted, keyOf: keyOf);
    if (plan.insert.isNotEmpty) await session.db.insert<T>(plan.insert, transaction: transaction);
    for (final (:wanted, :stored) in plan.update) {
      await onto(wanted, stored).storeChanges(session, since: stored, transaction: transaction);
    }
    if (plan.delete.isNotEmpty) await session.db.delete<T>(plan.delete, transaction: transaction);
  }
}

/// What makes [stored] rows the same as the [wanted] ones, matched by [keyOf]. A key counts once: the portal can list
/// the same thing twice, and a second stored row with a key (left by an earlier error) goes away.
({List<T> insert, List<({T wanted, T stored})> update, List<T> delete}) planMirror<T>({
  required List<T> stored,
  required List<T> wanted,
  required String Function(T row) keyOf,
}) {
  final byKey = <String, T>{};
  final delete = <T>[];
  for (final row in stored) {
    if (byKey.containsKey(keyOf(row))) {
      delete.add(row);
    } else {
      byKey[keyOf(row)] = row;
    }
  }
  final insert = <T>[];
  final update = <({T wanted, T stored})>[];
  final seen = <String>{};
  for (final row in wanted) {
    final key = keyOf(row);
    if (!seen.add(key)) continue;
    final existing = byKey.remove(key);
    if (existing == null) {
      insert.add(row);
    } else {
      update.add((wanted: row, stored: existing));
    }
  }
  return (insert: insert, update: update, delete: [...delete, ...byKey.values]);
}
