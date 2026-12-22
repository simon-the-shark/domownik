import "dart:async";

import "package:domownik/hooks/use_save.dart";
import "package:domownik/i18n/strings.g.dart";
import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:flutter_test/flutter_test.dart";

import "../testing/pump_app.dart";

void main() {
  testWidgets("a second call while the first runs does nothing", (tester) async {
    var calls = 0;
    final gate = Completer<void>();
    late VoidCallback save;
    await tester.pumpWidget(
      HookBuilder(
        builder: (context) {
          save = useSave(() async {
            calls++;
            await gate.future;
          });
          return const SizedBox();
        },
      ),
    );

    save();
    save();
    expect(calls, 1);
    gate.complete();
    await tester.pump();
    save();
    expect(calls, 2);
  });

  testWidgets("a failed save says so and can be repeated", (tester) async {
    var calls = 0;
    late VoidCallback save;
    await pumpApp(
      tester,
      HookBuilder(
        builder: (context) {
          save = useSave(() {
            calls++;
            throw StateError("database closed");
          });
          return const SizedBox();
        },
      ),
    );

    save();
    await tester.pumpAndSettle();
    expect(find.text(t.common.saveError), findsOneWidget);
    save();
    await tester.pumpAndSettle();
    expect(calls, 2);
    await tester.pump(const Duration(seconds: 10));
  });
}
