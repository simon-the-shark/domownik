import "package:clock/clock.dart";
import "package:domownik/i18n/strings.g.dart";
import "package:domownik/widgets/app_date_picker.dart";
import "package:flutter/widgets.dart";
import "package:flutter_test/flutter_test.dart";
import "package:spot/spot.dart";

import "../testing/pump_app.dart";

void main() {
  testWidgets("moving between months keeps the height; the month name jumps by years", (tester) async {
    await withClock(Clock.fixed(DateTime(2026, 12, 11, 12)), () async {
      DateTime? picked;
      // February 2027 starts on Monday (four weeks), January 2028 on Saturday (six weeks).
      await pumpApp(
        tester,
        SingleChildScrollView(
          child: AppMonthGrid(selected: DateTime(2027, 2, 10), onSelected: (day) => picked = day),
        ),
      );
      final height = tester.getSize(find.byType(AppMonthGrid)).height;
      final d = t.common.dates;

      await act.tap(spot<AppMonthGrid>().spotText("luty 2027"));
      spotText("2027").existsOnce();
      await tester.tap(find.bySemanticsLabel(d.nextYear));
      await tester.pumpAndSettle();
      spotText("2028").existsOnce();
      expect(tester.getSize(find.byType(AppMonthGrid)).height, height);

      await act.tap(spotText("styczeń"));
      spotText("styczeń 2028").existsOnce();
      expect(tester.getSize(find.byType(AppMonthGrid)).height, height);

      await act.tap(spotText("31"));
      expect(picked, DateTime(2028, 1, 31));
    });
  });
}
