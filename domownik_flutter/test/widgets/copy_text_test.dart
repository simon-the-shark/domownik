import "package:domownik/i18n/strings.g.dart";
import "package:domownik/widgets/app_button.dart";
import "package:domownik/widgets/app_text_field.dart";
import "package:domownik/widgets/copy_text.dart";
import "package:domownik/widgets/undo_snackbar.dart";
import "package:flutter/services.dart";
import "package:flutter/widgets.dart";
import "package:flutter_test/flutter_test.dart";
import "package:spot/spot.dart";

import "../testing/pump_app.dart";

void main() {
  testWidgets("copyText copies and says so", (tester) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == "Clipboard.setData") {
        copied = (call.arguments as Map<Object?, Object?>)["text"] as String?;
      }
      return null;
    });
    addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
    await pumpApp(
      tester,
      Builder(
        builder: (context) => AppButton(label: "Kopiuj", onPressed: () => copyText(context, "ABC123")),
      ),
    );
    await act.tap(spot<AppButton>());
    await tester.pump();
    expect(copied, "ABC123");
    spotText(t.common.copied).existsOnce();
    hideUndoSnackbar();
    await tester.pumpAndSettle();
  });

  testWidgets("a text field spaces its letters like the rest of the app", (tester) async {
    final controller = TextEditingController(text: "Żurek");
    addTearDown(controller.dispose);
    await pumpApp(tester, AppTextField(controller: controller, hint: "np. Żurek"));
    expect(tester.widget<EditableText>(find.byType(EditableText)).style.letterSpacing, 0);
  });
}
