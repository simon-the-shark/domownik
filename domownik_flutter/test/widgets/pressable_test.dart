import "package:domownik/theme/app_icons.dart";
import "package:domownik/widgets/app_icon_button.dart";
import "package:domownik/widgets/app_shapes.dart";
import "package:domownik/widgets/pressable.dart";
import "package:flutter/gestures.dart";
import "package:flutter/rendering.dart";
import "package:flutter/services.dart";
import "package:flutter/widgets.dart";
import "package:flutter_test/flutter_test.dart";
import "package:spot/spot.dart";

import "../testing/pump_app.dart";

void main() {
  void highlight(FocusHighlightStrategy strategy) {
    FocusManager.instance.highlightStrategy = strategy;
    addTearDown(() => FocusManager.instance.highlightStrategy = FocusHighlightStrategy.automatic);
  }

  Widget pressable(VoidCallback? onTap) => Center(
    child: Pressable(onTap: onTap, shape: AppShapes.pill, child: const Text("Zapisz")),
  );

  testWidgets("Tab reaches it, Enter and Space press it", (tester) async {
    highlight(FocusHighlightStrategy.alwaysTraditional);
    var taps = 0;
    await pumpApp(tester, pressable(() => taps++));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    expect(taps, 2);
  });

  testWidgets("the keyboard on the screen skips it: next goes from field to field", (tester) async {
    highlight(FocusHighlightStrategy.alwaysTouch);
    var taps = 0;
    await pumpApp(tester, pressable(() => taps++));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(taps, 0);
  });

  testWidgets("the mouse gets the hand cursor only over something to press", (tester) async {
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    for (final (onTap, cursor) in [(() {}, SystemMouseCursors.click), (null, SystemMouseCursors.basic)]) {
      await pumpApp(tester, pressable(onTap));
      await mouse.moveTo(tester.getCenter(find.text("Zapisz")));
      await tester.pump();
      expect(RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1), cursor);
    }
  });

  testWidgets("an icon button says what it does under the mouse", (tester) async {
    await pumpApp(
      tester,
      Center(
        child: AppIconButton(icon: AppIcons.x, tooltip: "Zamknij", onPressed: () {}),
      ),
    );
    spotText("Zamknij").doesNotExist();
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await mouse.moveTo(tester.getCenter(find.byType(AppIconButton)));
    await tester.pumpAndSettle(const Duration(seconds: 1));
    spotText("Zamknij").existsOnce();
  });
}
