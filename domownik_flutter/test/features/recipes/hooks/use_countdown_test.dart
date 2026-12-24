import "package:clock/clock.dart";
import "package:domownik/features/recipes/hooks/use_countdown.dart";
import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:flutter_test/flutter_test.dart";

void main() {
  testWidgets("counts to a time on the clock, not the ticks", (tester) async {
    late ({Duration? left, void Function(Duration) start, void Function() stop}) countdown;
    var done = 0;
    var now = DateTime(2026, 10, 17, 12);
    await withClock(Clock(() => now), () async {
      await tester.pumpWidget(
        HookBuilder(
          builder: (context) {
            countdown = useCountdown(onDone: () => done++);
            return const SizedBox.shrink();
          },
        ),
      );
      countdown.start(const Duration(minutes: 10));
      // The phone slept for 6 minutes: one tick only.
      now = now.add(const Duration(minutes: 6));
      await tester.pump(const Duration(seconds: 1));
      expect(countdown.left, const Duration(minutes: 4));
      expect(done, 0);
      now = now.add(const Duration(minutes: 5));
      await tester.pump(const Duration(seconds: 1));
      expect(countdown.left, Duration.zero);
      expect(done, 1);
      countdown.stop();
      await tester.pump();
      expect(countdown.left, isNull);
    });
  });
}
