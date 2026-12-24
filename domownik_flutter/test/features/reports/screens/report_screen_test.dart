import "dart:async";

import "package:domownik/features/reports/api/month_report_provider.dart";
import "package:domownik/features/reports/reports.dart";
import "package:domownik/features/reports/screens/report_screen_fixtures.dart";
import "package:domownik/i18n/strings.g.dart";
import "package:domownik/utils/money.dart";
import "package:flutter/widgets.dart";
import "package:flutter_test/flutter_test.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:skeletonizer/skeletonizer.dart";
import "package:spot/spot.dart";

import "../../../testing/fake_household.dart";
import "../../../testing/pump_app.dart";

void main() {
  testWidgets("shows the total, the split, the settlement and opens it", (tester) async {
    usePhoneSize(tester);
    var opened = 0;
    final report = reportFixture("2026-11");
    await pumpApp(
      tester,
      ReportScreen(month: "2026-11", onBack: () {}, onMonth: (_) {}, onOpenSettlement: () => opened++),
      overrides: [...widgetTestOverrides(), monthReportProvider("2026-11").overrideWith((ref) => Stream.value(report))],
    );
    await tester.pump();

    spotText(t.reports.total).existsOnce();
    spotText(formatMoney(report.total)).existsOnce();
    spotText(t.reports.split.personal(name: "Ola")).existsOnce();
    await tester.scrollUntilVisible(find.text(t.reports.settlement.openButton), 200);
    spotText(t.reports.settlement.transfer(from: "Ola", to: "Szymon", amount: formatMoney(report.balanceA)))
        .existsOnce();
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -300));
    await tester.pump();
    await tester.tap(find.text(t.reports.settlement.openButton));
    expect(opened, 1);
  });

  testWidgets("keeps the report on screen while it is worked out again", (tester) async {
    usePhoneSize(tester);
    final report = reportFixture("2026-11");
    await pumpApp(
      tester,
      ReportScreen(month: "2026-11", onBack: () {}, onMonth: (_) {}, onOpenSettlement: () {}),
      overrides: [
        ...widgetTestOverrides(),
        monthReportProvider("2026-11").overrideWith((ref) async* {
          // The second answer never comes: an expense changed and the report is not ready yet.
          if (ref.watch(_expensesChanged)) await Completer<void>().future;
          yield report;
        }),
      ],
    );
    await tester.pump();
    final container = ProviderScope.containerOf(tester.element(find.byType(ReportScreen)));

    container.read(_expensesChanged.notifier).change();
    await tester.pump();
    await tester.pump();

    expect(container.read(monthReportProvider("2026-11")), isA<AsyncLoading<Object?>>());
    spotText(formatMoney(report.total)).existsOnce();
    expect(find.byType(SliverSkeletonizer), findsNothing);
  });
}

final _expensesChanged = NotifierProvider<_ExpensesChanged, bool>(_ExpensesChanged.new);

class _ExpensesChanged extends Notifier<bool> {
  @override
  bool build() => false;

  void change() => state = true;
}
