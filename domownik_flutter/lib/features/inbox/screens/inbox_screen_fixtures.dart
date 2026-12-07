import "package:domownik_client/domownik_client.dart";

final _received = DateTime.utc(2026, 12, 3, 9);

/// Stand-in messages for the loading skeleton.
final inboxScreenFixture = [
  InboxDocument(
    kind: InboxKind.invoice,
    status: InboxStatus.pending,
    sender: "PGE Obrót <efaktura@gkpge.pl>",
    subject: "Faktura VAT za energię elektryczną",
    receivedAt: _received,
    title: "PGE",
    amount: 21450,
    currency: "PLN",
    dueOn: DateTime.utc(2026, 12, 20),
    messageId: "fixture-1",
    createdAt: _received,
  ),
  InboxDocument(
    kind: InboxKind.document,
    status: InboxStatus.pending,
    sender: "Agent ubezpieczeniowy <agent@example.com>",
    subject: "Polisa OC/AC na 2027",
    receivedAt: _received,
    title: "Polisa OC/AC na 2027",
    dueOn: DateTime.utc(2027, 12, 31),
    deadlineType: DeadlineType.carInsurance,
    messageId: "fixture-2",
    createdAt: _received,
  ),
];
