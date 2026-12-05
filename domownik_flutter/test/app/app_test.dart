import "package:domownik/app/app.dart";
import "package:domownik/i18n/strings.g.dart";
import "package:domownik/routes/router.dart";
import "package:domownik/widgets/tab_shell.dart";
import "package:flutter_test/flutter_test.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:spot/spot.dart";

void main() {
  testWidgets("opens on the Today tab and switches tabs", (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: TranslationProvider(child: App(router: createRouter())),
      ),
    );
    await tester.pumpAndSettle();

    spot<TabShell>().existsOnce();
    spotText(t.today.title).existsAtLeastOnce();

    await act.tap(spotText(t.common.tabs.more));
    await tester.pumpAndSettle();
    spotText(t.more.appearance).existsOnce();
  });
}
