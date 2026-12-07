import "package:domownik/features/inbox/inbox.dart";
import "package:domownik/i18n/strings.g.dart";
import "package:domownik/providers/inbox_provider.dart";
import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter_test/flutter_test.dart";
import "package:spot/spot.dart";

import "../../../testing/fake_household.dart";
import "../../../testing/pump_app.dart";

void main() {
  final invoice = InboxDocument(
    id: UuidValue.fromString("01900000-0000-7000-8000-00000000f001"),
    messageId: "<a@pge.pl>",
    kind: InboxKind.invoice,
    status: InboxStatus.pending,
    sender: "PGE <efaktura@gkpge.pl>",
    subject: "Faktura 12/2026",
    title: "PGE",
    amount: 123456,
    currency: "PLN",
    dueOn: DateTime.utc(2026, 12, 20),
    receivedAt: DateTime.utc(2026, 12, 1, 10),
    createdAt: DateTime.utc(2026, 12, 1, 10),
  );

  testWidgets("lists pending messages and opens the expense and deadline forms", (tester) async {
    final opened = <String>[];
    await pumpApp(
      tester,
      InboxScreen(
        onBack: () {},
        onExpense: (id) => opened.add("expense $id"),
        onDeadline: (id) => opened.add("deadline $id"),
      ),
      overrides: [
        ...widgetTestOverrides(),
        pendingInboxProvider.overrideWith((ref) => Stream.value([invoice].lock)),
        mailboxProvider.overrideWith(
          (ref) => Future.syncValue(MailboxInfo(address: "dom+ab12@example.com", ownAddresses: [], trustedSenders: [])),
        ),
      ],
    );
    await tester.pump();

    spot<InboxScreen>().spotText(t.inbox.title).existsOnce();
    spotText("dom+ab12@example.com").existsOnce();
    spotText(t.inbox.kinds.invoice).existsAtLeastOnce();
    await act.tap(spotText(t.inbox.saveExpense));
    await act.tap(spotText(t.inbox.saveDeadline));
    expect(opened, ["expense ${invoice.id}", "deadline ${invoice.id}"]);
  });

  testWidgets("says so when nothing is waiting", (tester) async {
    await pumpApp(
      tester,
      InboxScreen(onBack: () {}, onExpense: (_) {}, onDeadline: (_) {}),
      overrides: [
        ...widgetTestOverrides(),
        pendingInboxProvider.overrideWith((ref) => Stream.value(const IListConst([]))),
        mailboxProvider.overrideWith((ref) => Future.value()),
      ],
    );
    await tester.pump();

    spotText(t.inbox.empty).existsOnce();
    spotText(t.inbox.addressMissing).existsOnce();
  });
}
