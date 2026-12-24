import "package:domownik/core/link_opener.dart";
import "package:domownik/i18n/strings.g.dart";
import "package:domownik/widgets/app_button.dart";
import "package:domownik/widgets/open_link.dart";
import "package:flutter/widgets.dart";
import "package:flutter_test/flutter_test.dart";

import "../testing/pump_app.dart";

void main() {
  for (final works in [true, false]) {
    testWidgets(works ? "opens the page" : "says so when nothing can open the page", (tester) async {
      final opened = <Uri>[];
      await pumpApp(
        tester,
        Builder(
          builder: (context) => AppButton(label: "link", onPressed: () => openLink(context, "example.com/ciasto")),
        ),
        overrides: [
          linkOpenerProvider.overrideWithValue((uri) async {
            opened.add(uri);
            return works;
          }),
        ],
      );
      await tester.tap(find.text("link"));
      await tester.pump();
      await tester.pump();

      expect(opened, [Uri.parse("https://example.com/ciasto")]);
      expect(find.text(t.common.openLinkFailed), works ? findsNothing : findsOneWidget);
      await tester.pumpAndSettle(const Duration(seconds: 10));
    });
  }
}
