import "package:serverpod/serverpod.dart";
import "package:serverpod_offline_sync_server/serverpod_offline_sync_server.dart";

import "../generated/protocol.dart";
import "apartment_texts.dart";
import "tomojdom_api.dart";

/// The web app of ToMojDom, where resolutions are voted on and announcements read in full.
const tomojdomAppUrl = "https://tomojdom.pl/app/";

/// The day of the month rent is due when ToMojDom shows no coming due to take it from.
const defaultRentDay = 10;

/// How long a meeting is planned in the calendar (ToMojDom gives only the start).
const meetingLength = Duration(hours: 2);

/// Ledger years read on every sync: the current one and the one before.
const ledgerYears = 2;

/// Everything one sync read from ToMojDom for one community. A null list means that part could not be read (the
/// community does not offer it), so the rows from it stay as they are.
typedef ApartmentSnapshot = ({
  String community,
  List<TomojdomAccountBalance> balances,
  List<TomojdomCurrentCharge> currentCharges,
  Map<int, List<TomojdomLedgerMonth>> ledger,
  List<TomojdomMeeting>? meetings,
  List<TomojdomResolution>? resolutions,
  List<TomojdomAnnouncement>? announcements,
});

/// Reads the community's data. Balances, charges and the ledger must come; meetings, resolutions and announcements
/// are only there for owners in a community (not for tenants), so their failure is not one of the sync.
Future<ApartmentSnapshot> readApartment(TomojdomApi api, TomojdomToken token, TomojdomCommunity community) async {
  final currentYear = community.currentYear ?? DateTime.now().year;
  final years = [
    for (var year = currentYear; year > currentYear - ledgerYears; year--)
      if (community.firstYear == null || year >= community.firstYear!) year,
  ];
  Future<T?> optional<T>(Future<T> Function() read) async {
    try {
      return await read();
    } on TomojdomApiException catch (error) {
      if (error.reason == ApartmentError.sessionExpired && error.detail != "403") rethrow;
      return null;
    }
  }

  return (
    community: community.name,
    balances: await api.balances(token, community.id),
    currentCharges: await api.currentCharges(token, community.id),
    ledger: {for (final year in years) year: await api.ledger(token, community.id, year)},
    meetings: await optional(() => api.meetings(token, community.id)),
    resolutions: await optional(() => api.resolutions(token, community.id)),
    announcements: await optional(() => api.announcements(token, community.id)),
  );
}

// --- What the snapshot becomes (pure, tested) -------------------------------------------------------------------------

List<ApartmentBalance> balancesOf(ApartmentSnapshot snapshot, DateTime now) => [
  for (final account in snapshot.balances)
    ApartmentBalance(
      accountKey: account.key,
      community: snapshot.community,
      bankAccount: account.bankAccount,
      titles: account.titles.isEmpty ? null : account.titles.join(", "),
      balance: account.balance,
      upcoming: account.upcoming,
      lastPaymentOn: account.lastPaymentOn,
      lastStatementOn: account.lastStatementOn,
      syncedAt: now,
    ),
];

/// The charge notice in force: the latest one that already applies (or the earliest when all are ahead).
TomojdomCurrentCharge? chargeInForce(List<TomojdomCurrentCharge> charges, DateTime now) {
  final sorted = [...charges]
    ..sort((a, b) => (a.validFrom ?? DateTime.utc(0)).compareTo(b.validFrom ?? DateTime.utc(0)));
  final applying = sorted.where((charge) => charge.validFrom == null || !charge.validFrom!.isAfter(now));
  return applying.lastOrNull ?? sorted.firstOrNull;
}

DateTime _monthStart(DateTime day) => DateTime.utc(day.year, day.month);

/// Ledger lines and the parts of the current charge, keyed so a sync updates rows instead of adding new ones.
List<ApartmentEntry> entriesOf(ApartmentSnapshot snapshot, DateTime now) {
  final entries = <ApartmentEntry>[];
  final current = chargeInForce(snapshot.currentCharges, now);
  if (current != null) {
    final month = _monthStart(current.validFrom ?? now);
    for (final (index, part) in current.parts.indexed) {
      entries.add(
        ApartmentEntry(
          kind: ApartmentEntryKind.currentCharge,
          month: month,
          title: part.name,
          amount: -part.amount,
          key: "current|$index",
        ),
      );
    }
  }
  for (final MapEntry(key: year, value: months) in snapshot.ledger.entries) {
    for (final month in months) {
      final start = month.month == null ? DateTime.utc(year) : _monthStart(month.month!);
      final id = month.month == null ? "$year-00" : "${start.year}-${start.month.toString().padLeft(2, "0")}";
      ApartmentEntry entry(
        ApartmentEntryKind kind,
        String key,
        String title,
        int amount, {
        DateTime? on,
        String? note,
      }) => ApartmentEntry(
        kind: kind,
        month: start,
        title: title,
        amount: amount,
        entryOn: on,
        note: note,
        key: "$id|$key",
      );
      if (month.opening != 0) {
        entries.add(entry(ApartmentEntryKind.opening, "opening", ApartmentTexts.opening, -month.opening));
      }
      for (final (i, line) in month.charges.indexed) {
        entries.add(entry(ApartmentEntryKind.charge, "charge|$i", line.title, -line.amount, note: line.note));
      }
      for (final (i, line) in month.interest.indexed) {
        entries.add(
          entry(ApartmentEntryKind.interest, "interest|$i", ApartmentTexts.interest, -line.amount, on: line.to),
        );
      }
      for (final (i, line) in month.payments.indexed) {
        entries.add(entry(ApartmentEntryKind.payment, "payment|$i", ApartmentTexts.payment, line.amount, on: line.on));
      }
      if (month.other != 0) entries.add(entry(ApartmentEntryKind.other, "other", ApartmentTexts.other, -month.other));
      for (final (i, line) in month.settlements.indexed) {
        entries.add(entry(ApartmentEntryKind.settlement, "settlement|$i", line.title, line.balance));
      }
    }
  }
  return entries;
}

/// The notices of the kinds the snapshot could read.
List<ApartmentNotice> noticesOf(ApartmentSnapshot snapshot, DateTime now) => [
  for (final resolution in snapshot.resolutions ?? const <TomojdomResolution>[])
    ApartmentNotice(
      kind: ApartmentNoticeKind.resolution,
      title: resolution.title,
      link: tomojdomAppUrl,
      key: "resolution|${resolution.key}",
      createdAt: now,
    ),
  for (final announcement in snapshot.announcements ?? const <TomojdomAnnouncement>[])
    ApartmentNotice(
      kind: ApartmentNoticeKind.announcement,
      title: announcement.title,
      body: announcement.body,
      at: announcement.on,
      link: announcement.link ?? tomojdomAppUrl,
      key: "announcement|${announcement.key}",
      createdAt: now,
    ),
  for (final meeting in snapshot.meetings ?? const <TomojdomMeeting>[])
    ApartmentNotice(
      kind: ApartmentNoticeKind.meeting,
      title: meeting.title.isEmpty ? ApartmentTexts.meeting : meeting.title,
      body: meeting.place,
      at: meeting.startsAt,
      link: meeting.link ?? tomojdomAppUrl,
      key: "meeting|${meeting.key}",
      createdAt: now,
    ),
];

/// Kinds of notices the snapshot could read; notices of the others stay as they are.
Set<ApartmentNoticeKind> readNoticeKinds(ApartmentSnapshot snapshot) => {
  if (snapshot.resolutions != null) ApartmentNoticeKind.resolution,
  if (snapshot.announcements != null) ApartmentNoticeKind.announcement,
  if (snapshot.meetings != null) ApartmentNoticeKind.meeting,
};

/// Dues to pay that are not past: one deadline each.
typedef ApartmentDue = ({String key, DateTime dueOn, int amount, String? bankAccount});

List<ApartmentDue> duesOf(ApartmentSnapshot snapshot, DateTime now) {
  final today = DateTime.utc(now.year, now.month, now.day);
  return [
    for (final account in snapshot.balances)
      for (final due in account.dues)
        if (due.amount < 0 && due.dueOn != null && !due.dueOn!.isBefore(today))
          (
            key: "due:${account.key}:${due.dueOn!.toIso8601String().substring(0, 10)}",
            dueOn: due.dueOn!,
            amount: -due.amount,
            bankAccount: account.bankAccount,
          ),
  ];
}

/// The monthly rent: the total of the charge in force and the day it is due on.
({int amount, int day})? rentOf(ApartmentSnapshot snapshot, DateTime now) {
  final current = chargeInForce(snapshot.currentCharges, now);
  if (current == null) return null;
  final amount = current.parts.fold(0, (sum, part) => sum + part.amount);
  if (amount <= 0) return null;
  final dues = duesOf(snapshot, now)..sort((a, b) => a.dueOn.compareTo(b.dueOn));
  return (amount: amount, day: dues.firstOrNull?.dueOn.day ?? defaultRentDay);
}

/// Whether the household owes nothing today (the dues that came have been paid).
bool isPaidUp(ApartmentSnapshot snapshot) => snapshot.balances.every((account) => account.balance >= 0);

String dueNotes(ApartmentDue due) => [
  ApartmentTexts.toPay(formatZloty(due.amount)),
  if (due.bankAccount case final account?) ApartmentTexts.account(formatBankAccount(account)),
  ApartmentTexts.fromTomojdom,
].join("\n");

// --- Writing it into the household --------------------------------------------------------------------------------

/// Writes [snapshot] into the household space of [account], as its owner (or another member who can write).
Future<void> writeApartment(Session session, TomojdomAccount account, ApartmentSnapshot snapshot) async {
  final space = account.spaceUuid;
  final members = await session.offlineSync.spaces.members(space);
  final writers = [
    for (final MapEntry(:key, :value) in members.entries)
      if (value == OfflineSyncSpaceRole.readWrite) key,
  ];
  if (writers.isEmpty) throw const TomojdomApiException(ApartmentError.notMember);
  final writer = writers.contains(account.ownerUserId) ? account.ownerUserId : writers.first;
  final now = DateTime.now().toUtc();
  final links = {
    for (final link in await TomojdomLink.db.find(session, where: (t) => t.spaceUuid.equals(space))) link.key: link,
  };
  final newLinks = <TomojdomLink>[];
  TomojdomLink link(String key, UuidValue rowId) =>
      TomojdomLink(spaceUuid: space, key: key, rowId: rowId, createdAt: now);

  final db = session.db as OfflineSyncDatabase;
  await db.transactionForUser(writer, (transaction) async {
    // Balances, by account.
    final balances = {
      for (final row in await ApartmentBalance.db.find(session, transaction: transaction)) row.accountKey: row,
    };
    final wanted = balancesOf(snapshot, now);
    for (final balance in wanted) {
      final existing = balances.remove(balance.accountKey);
      if (existing == null) {
        await ApartmentBalance.db.insertRow(session, balance, transaction: transaction);
      } else {
        await ApartmentBalance.db.updateRow(session, balance.copyWith(id: existing.id), transaction: transaction);
      }
    }
    if (balances.isNotEmpty) {
      await ApartmentBalance.db.delete(session, balances.values.toList(), transaction: transaction);
    }

    // Ledger lines of the years read, and the current charge.
    final years = snapshot.ledger.keys.toSet();
    final entries = {
      for (final row in await ApartmentEntry.db.find(session, transaction: transaction))
        if (row.kind == ApartmentEntryKind.currentCharge || years.contains(row.month.year)) row.key: row,
    };
    for (final entry in entriesOf(snapshot, now)) {
      final existing = entries.remove(entry.key);
      if (existing == null) {
        await ApartmentEntry.db.insertRow(session, entry, transaction: transaction);
      } else if (_entryChanged(existing, entry)) {
        await ApartmentEntry.db.updateRow(session, entry.copyWith(id: existing.id), transaction: transaction);
      }
    }
    if (entries.isNotEmpty) await ApartmentEntry.db.delete(session, entries.values.toList(), transaction: transaction);

    // Notices of the kinds read; a notice keeps the time it first came (that is what makes it "new").
    final kinds = readNoticeKinds(snapshot);
    final notices = {
      for (final row in await ApartmentNotice.db.find(session, transaction: transaction))
        if (kinds.contains(row.kind)) row.key: row,
    };
    for (final notice in noticesOf(snapshot, now)) {
      final existing = notices.remove(notice.key);
      if (existing == null) {
        await ApartmentNotice.db.insertRow(session, notice, transaction: transaction);
      } else if (existing.title != notice.title ||
          existing.body != notice.body ||
          existing.at != notice.at ||
          existing.link != notice.link) {
        await ApartmentNotice.db.updateRow(
          session,
          notice.copyWith(id: existing.id, createdAt: existing.createdAt),
          transaction: transaction,
        );
      }
    }
    if (notices.isNotEmpty) await ApartmentNotice.db.delete(session, notices.values.toList(), transaction: transaction);

    // The rent as a recurring charge: created once, then only its amount follows the community's rates.
    final rent = rentOf(snapshot, now);
    if (rent != null) {
      final linked = links["charge"];
      if (linked == null) {
        final me = await Member.db.findFirstRow(
          session,
          where: (t) => t.userId.equals(writer),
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
        newLinks.add(link("charge", charge.id!));
      } else {
        final charge = await RecurringCharge.db.findById(session, linked.rowId, transaction: transaction);
        if (charge != null && charge.amount != rent.amount) {
          await RecurringCharge.db.updateRow(session, charge.copyWith(amount: rent.amount), transaction: transaction);
        }
      }
    }

    // Each coming due as a deadline in the safe (and so in "Dom"); a paid one is marked done.
    for (final due in duesOf(snapshot, now)) {
      final notes = dueNotes(due);
      final linked = links[due.key];
      if (linked == null) {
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
        newLinks.add(link(due.key, deadline.id!));
      } else {
        final deadline = await Deadline.db.findById(session, linked.rowId, transaction: transaction);
        if (deadline != null && deadline.doneAt == null && deadline.notes != notes) {
          await Deadline.db.updateRow(
            session,
            deadline.copyWith(notes: notes, updatedAt: now),
            transaction: transaction,
          );
        }
      }
    }
    if (isPaidUp(snapshot)) {
      final today = DateTime.utc(now.year, now.month, now.day);
      final dueIds = [
        for (final link in links.values)
          if (link.key.startsWith("due:")) link.rowId,
      ];
      if (dueIds.isNotEmpty) {
        final open = await Deadline.db.find(
          session,
          where: (t) => t.id.inSet(dueIds.toSet()) & t.doneAt.equals(null),
          transaction: transaction,
        );
        for (final deadline in open.where((deadline) => !deadline.dueOn.isAfter(today))) {
          await Deadline.db.updateRow(
            session,
            deadline.copyWith(doneAt: now, updatedAt: now),
            transaction: transaction,
          );
        }
      }
    }

    // Meetings in the "Dom" calendar.
    for (final meeting in snapshot.meetings ?? const <TomojdomMeeting>[]) {
      final startsAt = meeting.startsAt;
      if (startsAt == null || startsAt.isBefore(now)) continue;
      final key = "meeting:${meeting.key}";
      final title = meeting.title.isEmpty ? ApartmentTexts.meeting : meeting.title;
      final linked = links[key];
      if (linked == null) {
        final event = await CalendarEvent.db.insertRow(
          session,
          CalendarEvent(
            title: title,
            startsAt: startsAt,
            endsAt: startsAt.add(meetingLength),
            allDay: false,
            place: meeting.place,
            notes: [?meeting.link, ApartmentTexts.fromTomojdom].join("\n"),
            updatedAt: now,
            createdAt: now,
          ),
          transaction: transaction,
        );
        newLinks.add(link(key, event.id!));
      } else {
        final event = await CalendarEvent.db.findById(session, linked.rowId, transaction: transaction);
        if (event != null && event.deletedAt == null && event.startsAt != startsAt) {
          await CalendarEvent.db.updateRow(
            session,
            event.copyWith(startsAt: startsAt, endsAt: startsAt.add(meetingLength), updatedAt: now),
            transaction: transaction,
          );
        }
      }
    }
  }, spaceId: space);
  if (newLinks.isNotEmpty) await TomojdomLink.db.insert(session, newLinks);
}

/// Removes what ToMojDom wrote only for the apartment screen (balances, ledger, notices) and the links. Rent,
/// deadlines and meetings stay: they are the household's own rows now.
Future<void> clearApartment(Session session, TomojdomAccount account) async {
  final space = account.spaceUuid;
  await TomojdomLink.db.deleteWhere(session, where: (t) => t.spaceUuid.equals(space));
  final members = await session.offlineSync.spaces.members(space);
  final writer = members.entries.where((e) => e.value == OfflineSyncSpaceRole.readWrite).firstOrNull?.key;
  if (writer == null) return;
  final db = session.db as OfflineSyncDatabase;
  await db.transactionForUser(writer, (transaction) async {
    await ApartmentBalance.db.delete(
      session,
      await ApartmentBalance.db.find(session, transaction: transaction),
      transaction: transaction,
    );
    await ApartmentEntry.db.delete(
      session,
      await ApartmentEntry.db.find(session, transaction: transaction),
      transaction: transaction,
    );
    await ApartmentNotice.db.delete(
      session,
      await ApartmentNotice.db.find(session, transaction: transaction),
      transaction: transaction,
    );
  }, spaceId: space);
}

bool _entryChanged(ApartmentEntry a, ApartmentEntry b) =>
    a.kind != b.kind ||
    a.month != b.month ||
    a.title != b.title ||
    a.amount != b.amount ||
    a.entryOn != b.entryOn ||
    a.note != b.note;
