import "package:domownik/providers/inbox_provider.dart";
import "package:domownik_client/domownik_client.dart";
import "package:flutter_test/flutter_test.dart";

import "../testing/fake_household.dart";

void main() {
  test("undo brings a dismissed message back", () async {
    final fake = await FakeHousehold.create();
    final actions = fake.container().read(inboxActionsProvider.notifier);
    final document = await InboxDocument.db.insertRow(fake.session, _document());

    await actions.setStatus(document, InboxStatus.dismissed);
    expect((await InboxDocument.db.find(fake.session)).single.status, InboxStatus.dismissed);
    await actions.setStatus(document, InboxStatus.pending);
    expect((await InboxDocument.db.find(fake.session)).single.status, InboxStatus.pending);
  });
}

InboxDocument _document() => InboxDocument(
  messageId: "<a@pge.pl>",
  kind: InboxKind.invoice,
  status: InboxStatus.pending,
  sender: "PGE",
  subject: "Faktura",
  receivedAt: DateTime.utc(2026, 12),
  createdAt: DateTime.utc(2026, 12),
);
