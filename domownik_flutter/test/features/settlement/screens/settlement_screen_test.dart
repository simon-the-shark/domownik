import "package:clock/clock.dart";
import "package:domownik/features/settlement/settlement.dart";
import "package:domownik/i18n/strings.g.dart";
import "package:domownik/providers/month_expenses_provider.dart";
import "package:domownik/utils/money.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter_test/flutter_test.dart";
import "package:spot/spot.dart";

import "../../../testing/fake_household.dart";
import "../../../testing/pump_app.dart";

void main() {
  testWidgets("an empty month is settled and can be browsed", (tester) async {
    usePhoneSize(tester);
    final months = <String>[];
    await withClock(Clock.fixed(DateTime(2026, 12, 5, 9)), () async {
      await pumpApp(
        tester,
        SettlementScreen(month: "2026-11", onBack: () {}, onMonth: months.add, onOpenReport: () {}),
        overrides: [
          ...widgetTestOverrides(),
          monthExpensesProvider("2026-11").overrideWith((ref) => Stream.value(const IListConst([]))),
        ],
      );
      await tester.pump();

      spotText(t.settlement.settled).existsOnce();
      spotText(formatMoney(0)).existsAtLeastOnce();
      spotText(t.settlement.steps.title).existsOnce();
      spotText(t.settlement.approve).existsOnce();
      spotText(t.settlement.approval.waiting(name: "Ola")).existsOnce();
      await tester.tap(find.bySemanticsLabel(t.common.dates.nextMonth).first);
      expect(months, ["2026-12"]);
    });
  });
}
