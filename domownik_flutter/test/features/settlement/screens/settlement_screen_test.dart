import "package:clock/clock.dart";
import "package:domownik/features/settlement/settlement.dart";
import "package:domownik/i18n/strings.g.dart";
import "package:domownik/providers/month_expenses_provider.dart";
import "package:domownik/providers/month_settlement_provider.dart";
import "package:domownik/providers/settlement_correction_provider.dart";
import "package:domownik/utils/dates.dart";
import "package:domownik/utils/money.dart";
import "package:domownik/widgets/app_button.dart";
import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter/widgets.dart";
import "package:flutter_test/flutter_test.dart";
import "package:spot/spot.dart";

import "../../../testing/fake_household.dart";
import "../../../testing/pump_app.dart";

void main() {
  final a = fixtureHouseholdState().me!.id;

  Expense expense(int id, String title, int amount) => Expense(
    id: UuidValue.fromString("0190d3a0-0000-7000-8000-00000000000$id"),
    title: title,
    store: title,
    amount: amount,
    currency: "PLN",
    category: ExpenseCategory.groceries,
    spentOn: DateTime.utc(2026, 11, 2),
    payerId: a,
    split: SplitKind.household,
    shareA: 0,
    shareB: amount,
    createdAt: DateTime.utc(2026, 11, 2),
  );

  /// The screen on 5 December.
  Future<void> run(
    WidgetTester tester,
    Future<void> Function() body, {
    String month = "2026-11",
    List<Expense> expenses = const [],
    Settlement? settlement,
    ValueChanged<String>? onMonth,
    double textScale = 1,
    Size? window,
  }) => withClock(Clock.fixed(DateTime(2026, 12, 5, 9)), () async {
    await pumpApp(
      tester,
      MediaQuery.withClampedTextScaling(
        minScaleFactor: textScale,
        maxScaleFactor: textScale,
        child: SettlementScreen(month: month, onBack: () {}, onMonth: onMonth ?? (_) {}, onOpenReport: () {}),
      ),
      window: window,
      overrides: [
        ...widgetTestOverrides(),
        monthExpensesProvider(month).overrideWith((ref) => Stream.value(expenses.lock)),
        monthSettlementProvider(month).overrideWith((ref) => Stream.value(settlement)),
        settlementCorrectionProvider(month).overrideWith((ref) => Stream.value(0)),
      ],
    );
    await tester.pump();
    await tester.pump();
    await body();
  });

  Settlement closed(int balanceA, {DateTime? transferredAt}) => Settlement(
    month: "2026-11",
    balanceA: balanceA,
    ratioA: 6000,
    closedAt: DateTime.utc(2026, 12, 2),
    transferredAt: transferredAt,
  );

  testWidgets("an empty month is settled and can be browsed", (tester) async {
    final months = <String>[];
    await run(tester, onMonth: months.add, () async {
      spotText(t.settlement.settled).existsOnce();
      spotText(formatMoney(0)).existsAtLeastOnce();
      spotText(t.settlement.steps.title).existsOnce();
      spotText(t.settlement.approve).existsOnce();
      spotText(t.settlement.approval.waiting(name: "Ola")).existsOnce();
      await tester.tap(find.bySemanticsLabel(t.common.dates.nextMonth).first);
      expect(months, ["2026-12"]);
    });
  });

  testWidgets("a month that has not ended says from when it can be approved", (tester) async {
    await run(tester, month: "2026-12", () async {
      spotText(t.settlement.approval.notYet(day: formatDay(DateTime(2027)))).existsOnce();
      spotText(t.settlement.approval.waiting(name: "Ola")).doesNotExist();
      final approve = tester.widget<AppButton>(find.widgetWithText(AppButton, t.settlement.approve));
      expect(approve.onPressed, isNull);
    });
  });

  testWidgets("a month already paid can't be reopened until the transfer is unmarked", (tester) async {
    final expenses = [expense(1, "Lidl", 5000)];
    await run(tester, expenses: expenses, settlement: closed(5000, transferredAt: DateTime.utc(2026, 12, 3)), () async {
      expect(find.text(t.settlement.unmarkTransferred, skipOffstage: false), findsOneWidget);
      expect(find.text(t.settlement.reopen, skipOffstage: false), findsNothing);
    });
    await tester.pumpWidget(const SizedBox.shrink());
    await run(tester, expenses: expenses, settlement: closed(5000), () async {
      expect(find.text(t.settlement.reopen, skipOffstage: false), findsOneWidget);
    });
  });

  testWidgets("the duplicate warning opens both copies", (tester) async {
    await run(
      tester,
      expenses: [expense(1, "Lidl", 5000), expense(2, "Lidl", 5000), expense(3, "Biedronka", 700)],
      () async {
        await act.tap(spotText(t.settlement.review(n: 1)));
        await tester.pumpAndSettle();
        spotText(t.settlement.reviewTitle).existsOnce();
        expect(find.text("Lidl"), findsNWidgets(2));
        expect(find.text("Biedronka"), findsNothing);
      },
    );
  });

  for (final (size, scale) in [(const Size(390, 844), 1.0), (const Size(320, 640), 2.0)]) {
    testWidgets("amounts of the table stay in one line at ${size.width} px, text × $scale", (tester) async {
      await run(tester, expenses: [expense(1, "Meble", 4925696)], window: size, textScale: scale, () async {
        await tester.scrollUntilVisible(find.text(t.settlement.steps.balance), 200);
        final amounts = find.text("+49 256,96 zł".replaceAll(" ", "\u00a0").replaceFirst("\u00a0zł", " zł"));
        expect(amounts, findsWidgets);
        for (final element in amounts.evaluate()) {
          final text = tester.renderObject<RenderBox>(find.byElementPredicate((e) => e == element));
          expect(text.size.width, greaterThan(text.size.height * 2));
        }
        expect(tester.takeException(), isNull);
      });
    });
  }
}
