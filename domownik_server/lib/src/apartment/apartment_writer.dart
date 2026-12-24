import "package:serverpod/serverpod.dart";
import "package:serverpod_offline_sync_server/serverpod_offline_sync_server.dart";

import "../core/days.dart";
import "../core/household_access.dart";
import "../core/store_changes.dart";
import "../generated/protocol.dart";
import "apartment_snapshot.dart";
import "apartment_texts.dart";
import "tomojdom_data.dart";
import "tomojdom_meeting.dart";
import "tomojdom_token.dart";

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

/// The key of the rent's link.
const _rentKey = "charge";

/// Removes what ToMojDom wrote only for the apartment screen (balances, ledger, notices). Rent, deadlines and meetings
/// stay: they are the household's own rows now, and the meetings can be edited. Their links stay, too, so connecting
/// again follows the same rows instead of making a second rent. Only a rent deleted by hand is made anew then.
Future<void> clearApartment(Session session, TomojdomAccount account) async {
  final space = account.spaceUuid;
  final writer = await householdWriter(session, space);
  // Nobody is left: the links went when the last person did (HouseholdEndpoint.leave).
  if (writer == null) return;
  await session.db.transactionForUser(writer, (transaction) async {
    await _releaseMeetings(session, space, transaction);
    await _forgetDeletedRent(session, space, transaction);
    // The writer may be in other households, too; without the space the rows of all of them would go.
    await ApartmentBalance.db.deleteWhere(session, where: (t) => t.spaceEquals(space), transaction: transaction);
    await ApartmentEntry.db.deleteWhere(session, where: (t) => t.spaceEquals(space), transaction: transaction);
    await ApartmentNotice.db.deleteWhere(session, where: (t) => t.spaceEquals(space), transaction: transaction);
  }, spaceId: space);
}

Future<void> _forgetDeletedRent(Session session, UuidValue space, Transaction transaction) async {
  final link = await TomojdomLink.db.findFirstRow(
    session,
    where: (t) => t.spaceUuid.equals(space) & t.key.equals(_rentKey),
    transaction: transaction,
  );
  if (link == null) return;
  final rent = await RecurringCharge.db.findById(session, link.rowId, transaction: transaction);
  if (rent == null) await TomojdomLink.db.deleteRow(session, link, transaction: transaction);
}

/// Makes the meetings ordinary events: nobody updates them any more, so people may.
Future<void> _releaseMeetings(Session session, UuidValue space, Transaction transaction) async {
  final links = await TomojdomLink.db.find(
    session,
    where: (t) => t.spaceUuid.equals(space) & t.key.like("$meetingKeyPrefix%"),
    transaction: transaction,
  );
  if (links.isEmpty) return;
  final events = await CalendarEvent.db.find(
    session,
    where: (t) => t.id.inSet({for (final link in links) link.rowId}) & t.spaceEquals(space),
    transaction: transaction,
  );
  for (final event in events) {
    final released = releasedMeeting(event);
    if (released.changedColumns(event).isEmpty) continue;
    await released
        .copyWith(updatedAt: DateTime.now().toUtc())
        .storeChanges(session, since: event, transaction: transaction);
  }
}

/// One [writeApartment], inside its transaction.
///
/// Three kinds of rows: the apartment screen's own (balances, ledger, notices) are kept the same as the portal, the
/// household's (the rent, deadlines) are created once and then only followed, as people edit them, and meetings, which
/// people only read or delete, keep the portal's title, time and place.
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
    if (links[_rentKey] case final id?) {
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
    await _link(_rentKey, charge.id!);
  }

  /// Each coming due as a deadline in the safe (and so in "Dom").
  Future<void> _writeDues() async {
    for (final due in duesOf(snapshot, now)) {
      if (links[due.key] case final id?) {
        final deadline = await Deadline.db.findById(session, id, transaction: transaction);
        if (deadline == null || deadline.doneAt != null) continue;
        final notes = updatedDueNotes(deadline.notes, due);
        if (notes == null || deadline.notes == notes) continue;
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
          notes: dueNotes(due),
          updatedAt: now,
          createdAt: now,
        ),
        transaction: transaction,
      );
      await _link(due.key, deadline.id!);
    }
  }

  /// Marks the dues that came as done: those of the accounts read, not of a community followed before.
  Future<void> _closePaidDues() async {
    final read = {for (final account in snapshot.balances) dueKeyOf(account.key)};
    final dueIds = {
      for (final MapEntry(:key, :value) in links.entries)
        if (read.any(key.startsWith)) value,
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
      final key = "$meetingKeyPrefix${meeting.key}";
      if (links[key] case final id?) {
        final event =
            await CalendarEvent.db.findById(session, id, transaction: transaction) ??
            await _restoredMeeting(key, startsAt);
        if (event == null || event.deletedAt != null) continue;
        final updated = meetingEvent(meeting, startsAt: startsAt, onto: event);
        if (updated.changedColumns(event).isEmpty) continue;
        await updated.copyWith(updatedAt: now).storeChanges(session, since: event, transaction: transaction);
        continue;
      }
      final event = await CalendarEvent.db.insertRow(
        session,
        meetingEvent(
          meeting,
          startsAt: startsAt,
          onto: CalendarEvent(
            title: ApartmentTexts.meeting,
            startsAt: startsAt,
            allDay: false,
            updatedAt: now,
            createdAt: now,
          ),
        ),
        transaction: transaction,
      );
      await _link(key, event.id!);
    }
  }

  /// The meeting deleted in the app and brought back with "Cofnij": that makes a new row, which the link of [key] then
  /// follows. Null when it stays deleted.
  Future<CalendarEvent?> _restoredMeeting(String key, DateTime startsAt) async {
    final sameTime = await CalendarEvent.db.find(
      session,
      where: (t) => t.spaceEquals(space) & t.startsAt.equals(startsAt),
      transaction: transaction,
    );
    final event = sameTime
        .where((event) => isMarkedMeeting(event) && !links.containsValue(event.id) && event.deletedAt == null)
        .firstOrNull;
    if (event == null) return null;
    links[key] = event.id!;
    await TomojdomLink.db.updateWhere(
      session,
      where: (t) => t.spaceUuid.equals(space) & t.key.equals(key),
      columnValues: (t) => [t.rowId(event.id!)],
      transaction: transaction,
    );
    return event;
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
