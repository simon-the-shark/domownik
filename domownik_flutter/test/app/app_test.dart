import "package:domownik/app/app.dart";
import "package:domownik/i18n/strings.g.dart";
import "package:domownik/routes/router.dart";
import "package:flutter_test/flutter_test.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:spot/spot.dart";

void main() {
  testWidgets("renders the root route", (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: TranslationProvider(child: App(router: createRouter())),
      ),
    );
    await tester.pumpAndSettle();

    spot<App>().existsOnce();
  });
}
