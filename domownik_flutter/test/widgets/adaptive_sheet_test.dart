import "package:domownik/config/spacing_config.dart";
import "package:domownik/i18n/strings.g.dart";
import "package:domownik/widgets/app_sheet.dart";
import "package:domownik/widgets/app_text_field.dart";
import "package:flutter/services.dart";
import "package:flutter/widgets.dart";
import "package:flutter_test/flutter_test.dart";
import "package:spot/spot.dart";

import "../testing/pump_app.dart";

void main() {
  Future<void> open(WidgetTester tester, Size window) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    await pumpApp(
      tester,
      Builder(
        builder: (context) => GestureDetector(
          onTap: () => showAppSheet<void>(
            context,
            title: "Nowy wydatek",
            builder: (_) => AppTextField(controller: controller, label: "Co"),
          ),
          child: const Text("otwórz"),
        ),
      ),
      window: window,
    );
    await act.tap(spotText("otwórz"));
    await tester.pumpAndSettle();
  }

  testWidgets("on a phone a sheet comes from the bottom edge, without a close button", (tester) async {
    await open(tester, const Size(390, 844));
    expect(tester.getRect(find.byType(AppSheet)).bottom, 844);
    expect(find.bySemanticsLabel(t.common.close), findsNothing);
  });

  testWidgets("on a desktop it opens in the middle and its button closes it", (tester) async {
    await open(tester, const Size(1440, 900));
    final sheet = tester.getRect(find.byType(AppSheet));
    expect(sheet.width, AppSizes.dialog);
    expect(sheet.center.dx, 720);
    expect(sheet.center.dy, moreOrLessEquals(450, epsilon: 1));

    await tester.tap(find.bySemanticsLabel(t.common.close));
    await tester.pumpAndSettle();
    spot<AppSheet>().doesNotExist();
  });

  testWidgets("Escape closes it, also while typing in a field", (tester) async {
    for (final focusField in [false, true]) {
      await open(tester, const Size(1440, 900));
      if (focusField) {
        await tester.tap(find.byType(EditableText));
        await tester.pump();
      }
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.byType(AppSheet), findsNothing, reason: "focusField: $focusField");
    }
  });
}
