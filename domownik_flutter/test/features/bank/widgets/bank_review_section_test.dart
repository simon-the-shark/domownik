import "package:domownik/features/bank/bank.dart";
import "package:domownik/features/inbox/inbox.dart";
import "package:domownik/i18n/strings.g.dart";
import "package:domownik/providers/bank_transactions_provider.dart";
import "package:domownik/providers/inbox_provider.dart";
import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter_test/flutter_test.dart";
import "package:spot/spot.dart";

import "../../../testing/fake_household.dart";
import "../../../testing/pump_app.dart";

void main() {
  final card = BankTransaction(
    id: UuidValue.fromString("01900000-0000-7000-8000-00000000b001"),
    status: InboxStatus.pending,
    externalKey: "k1",
    accountLabel: "mBank •• 2874",
    amount: 4599,
    currency: "PLN",
    bookedOn: DateTime.utc(2026, 12, 5),
    counterparty: "Biedronka",
    description: "Płatność kartą",
    category: ExpenseCategory.groceries,
    createdAt: DateTime.utc(2026, 12, 6),
  );

  Future<List<String>> pump(WidgetTester tester, IList<BankTransaction> payments) async {
    final opened = <String>[];
    await pumpApp(
      tester,
      InboxScreen(
        onBack: () {},
        onExpense: (_) {},
        onDeadline: (_) {},
        bankPayments: BankReviewSection(onExpense: opened.add),
      ),
      overrides: [
        ...widgetTestOverrides(),
        pendingInboxProvider.overrideWith((ref) => Stream.value(const IListConst([]))),
        mailboxProvider.overrideWith((ref) => Future.value()),
        pendingBankTransactionsProvider.overrideWith((ref) => Stream.value(payments)),
      ],
    );
    await tester.pump();
    return opened;
  }

  testWidgets("shows bank payments in Do przejrzenia and opens the expense form", (tester) async {
    final opened = await pump(tester, [card].lock);

    spotText(t.bank.review.title(n: 1)).existsOnce();
    spotText("Biedronka").existsOnce();
    spotText("Płatność kartą").existsOnce();
    spotText("mBank •• 2874").existsAtLeastOnce();
    await act.tap(spotText(t.bank.review.saveExpense));
    expect(opened, [card.id!.uuid]);
  });

  testWidgets("nothing from the bank shows no section", (tester) async {
    await pump(tester, const IListConst([]));
    spotText(t.bank.review.title(n: 1)).doesNotExist();
    spotText(t.inbox.empty).existsOnce();
  });
}
