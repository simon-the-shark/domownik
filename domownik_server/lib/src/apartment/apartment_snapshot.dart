import "../core/days.dart";
import "../generated/protocol.dart";
import "apartment_texts.dart";
import "tomojdom_api.dart";
import "tomojdom_data.dart";
import "tomojdom_token.dart";

/// The web app of ToMojDom, where resolutions are voted on and announcements read in full.
const tomojdomAppUrl = "https://tomojdom.pl/app/";

/// The day of the month rent is due when ToMojDom shows no coming due to take it from.
const defaultRentDay = 10;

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

/// What the keys of the links of the dues of settlement account [accountKey] start with.
String dueKeyOf(String accountKey) => "due:$accountKey:";

/// Dues to pay that are not past: one deadline each.
typedef ApartmentDue = ({String key, DateTime dueOn, int amount, String? bankAccount});

/// Several dues of one account on the same day are one: they have the same key, and are paid with one transfer.
List<ApartmentDue> duesOf(ApartmentSnapshot snapshot, DateTime now) {
  final today = utcDay(now);
  final dues = <String, ApartmentDue>{};
  for (final account in snapshot.balances) {
    for (final (:amount, :dueOn) in account.dues) {
      if (amount >= 0 || dueOn == null || dueOn.isBefore(today)) continue;
      final key = "${dueKeyOf(account.key)}${dayKey(dueOn)}";
      dues[key] = (key: key, dueOn: dueOn, amount: (dues[key]?.amount ?? 0) - amount, bankAccount: account.bankAccount);
    }
  }
  return dues.values.toList();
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

/// Whether the household owes nothing today (the dues that came have been paid). An answer without any account says
/// nothing about that.
bool isPaidUp(ApartmentSnapshot snapshot) =>
    snapshot.balances.isNotEmpty && snapshot.balances.every((account) => account.balance >= 0);

/// The notes of the deadline made from [due].
String dueNotes(ApartmentDue due) => [
  ApartmentTexts.toPay(formatZloty(due.amount)),
  if (due.bankAccount case final account?) ApartmentTexts.account(formatBankAccount(account)),
  ApartmentTexts.fromTomojdom,
].join("\n");

/// [notes] of a deadline made from [due] with its amount and account as they are now; everything people wrote stays,
/// also when they removed those lines.
String? updatedDueNotes(String? notes, ApartmentDue due) {
  final account = due.bankAccount;
  final updated = notes?.replaceFirst(_toPayText, ApartmentTexts.toPay(formatZloty(due.amount)));
  if (account == null) return updated;
  return updated?.replaceFirst(_accountText, ApartmentTexts.account(formatBankAccount(account)));
}

final _toPayText = RegExp("^${ApartmentTexts.toPay(r"-?[\d\s]+,\d\d zł")}", multiLine: true);
final _accountText = RegExp("^${ApartmentTexts.account(r"\d[\d ]*\d")}", multiLine: true);
