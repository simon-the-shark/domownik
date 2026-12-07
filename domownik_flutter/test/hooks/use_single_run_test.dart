import "dart:async";

import "package:domownik/hooks/use_single_run.dart";
import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:flutter_test/flutter_test.dart";

void main() {
  testWidgets("a second call while the first runs does nothing", (tester) async {
    var calls = 0;
    final gate = Completer<void>();
    late Future<void> Function() run;
    await tester.pumpWidget(
      HookBuilder(
        builder: (context) {
          run = useSingleRun(() async {
            calls++;
            await gate.future;
          });
          return const SizedBox();
        },
      ),
    );

    final first = run();
    await run();
    expect(calls, 1);
    gate.complete();
    await first;
    await run();
    expect(calls, 2);
  });
}
