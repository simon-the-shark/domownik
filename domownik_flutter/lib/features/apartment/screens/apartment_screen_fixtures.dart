import "package:domownik_client/domownik_client.dart";

final _synced = DateTime.utc(2026, 12, 11, 9);

/// Stand-in data for the loading skeleton.
final apartmentBalancesFixture = [
  ApartmentBalance(
    accountKey: "1",
    community: "Wspólnota Mieszkaniowa",
    bankAccount: "12345678901234567890123456",
    titles: "eksploatacja, fundusz remontowy",
    balance: -41250,
    upcoming: -41250,
    lastPaymentOn: DateTime.utc(2026, 11, 10),
    syncedAt: _synced,
  ),
];

final apartmentEntriesFixture = [
  ApartmentEntry(
    kind: ApartmentEntryKind.currentCharge,
    month: DateTime.utc(2026),
    title: "Eksploatacja",
    amount: -25000,
    key: "current|0",
  ),
  ApartmentEntry(
    kind: ApartmentEntryKind.currentCharge,
    month: DateTime.utc(2026),
    title: "Fundusz remontowy",
    amount: -16250,
    key: "current|1",
  ),
  ApartmentEntry(
    kind: ApartmentEntryKind.charge,
    month: DateTime.utc(2026, 11),
    title: "Naliczenie 11/2026",
    amount: -41250,
    key: "2026-11|charge|0",
  ),
  ApartmentEntry(
    kind: ApartmentEntryKind.payment,
    month: DateTime.utc(2026, 11),
    title: "Wpłata",
    amount: 41250,
    entryOn: DateTime.utc(2026, 11, 10),
    key: "2026-11|payment|0",
  ),
];

final apartmentNoticesFixture = [
  ApartmentNotice(
    kind: ApartmentNoticeKind.announcement,
    title: "Przegląd instalacji gazowej",
    body: "W piątek od 9:00 do 15:00.",
    at: DateTime.utc(2026, 12, 5),
    key: "announcement|fixture",
    createdAt: _synced,
  ),
];
