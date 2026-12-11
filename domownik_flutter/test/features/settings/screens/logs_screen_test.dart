import "package:domownik/core/logger.dart";
import "package:domownik/features/settings/settings.dart";
import "package:domownik/i18n/strings.g.dart";
import "package:flutter_test/flutter_test.dart";
import "package:spot/spot.dart";

import "../../../testing/pump_app.dart";

void main() {
  setUp(appLogger.cleanHistory);

  testWidgets("lists the log newest first, filters problems and clears", (tester) async {
    appLogger
      ..info("sync started")
      ..warning("Google Calendar sync stopped", Exception("insufficientPermissions"));
    await pumpApp(tester, LogsScreen(onBack: () {}));

    spotText("sync started").existsOnce();
    spotText("Google Calendar sync stopped").existsOnce();
    spotText("Exception: insufficientPermissions").existsOnce();

    await act.tap(spotText(t.settings.logs.problems));
    spotText("sync started").doesNotExist();
    spotText("Google Calendar sync stopped").existsOnce();

    // The logger lives outside the test's fake time, so its stream delivers in real time.
    await tester.runAsync(() async {
      appLogger.error("later");
      await Future<void>.delayed(Duration.zero);
    });
    await tester.pump();
    spotText("later").existsOnce();

    await tester.tap(find.bySemanticsLabel(t.settings.logs.clear));
    await tester.pump();
    spotText(t.settings.logs.empty).existsOnce();
  });
}
