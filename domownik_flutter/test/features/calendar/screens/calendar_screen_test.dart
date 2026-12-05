import "package:domownik/features/calendar/calendar.dart";
import "package:domownik/i18n/strings.g.dart";
import "package:flutter_test/flutter_test.dart";
import "package:spot/spot.dart";

import "../../../testing/pump_app.dart";

void main() {
  testWidgets("shows the title", (tester) async {
    await pumpApp(tester, const CalendarScreen());

    spot<CalendarScreen>().spotText(t.calendar.title).existsOnce();
  });
}
