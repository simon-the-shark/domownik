import "package:clock/clock.dart";
import "package:domownik/hooks/use_today.dart";
import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:flutter_test/flutter_test.dart";
import "package:spot/spot.dart";

void main() {
  Widget day() => Directionality(
    textDirection: TextDirection.ltr,
    child: HookBuilder(builder: (context) => Text("${useToday().day}")),
  );

  testWidgets("moves to the next day at midnight, and the one after", (tester) async {
    // The test's own clock moves with pump.
    var now = DateTime(2026, 12, 7, 23, 59);
    Future<void> pass(Duration time) async {
      now = now.add(time);
      await tester.pump(time);
    }

    await withClock(Clock(() => now), () async {
      await tester.pumpWidget(day());
      spotText("7").existsOnce();
      await pass(const Duration(minutes: 1));
      await tester.pump();
      spotText("8").existsOnce();
      await pass(const Duration(days: 1));
      await tester.pump();
      spotText("9").existsOnce();
    });
  });

  testWidgets("still moves on after the clock was set back a little before midnight", (tester) async {
    var now = DateTime(2026, 12, 7, 23, 59, 50);
    await withClock(Clock(() => now), () async {
      await tester.pumpWidget(day());
      // Ten seconds later the corrected clock says there is still one to go.
      now = DateTime(2026, 12, 7, 23, 59, 59);
      await tester.pump(const Duration(seconds: 10));
      spotText("7").existsOnce();
      now = DateTime(2026, 12, 8);
      await tester.pump(const Duration(seconds: 1));
      await tester.pump();
      spotText("8").existsOnce();
    });
  });

  testWidgets("catches up when the app comes back on another day", (tester) async {
    var now = DateTime(2026, 12, 7, 22);
    await withClock(Clock(() => now), () async {
      await tester.pumpWidget(day());
      // In the background the timer stands still.
      now = DateTime(2026, 12, 8, 7);
      tester.binding
        ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
        ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      spotText("8").existsOnce();
    });
  });
}
