import "package:domownik/hooks/use_async_action.dart";
import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:flutter_test/flutter_test.dart";

void main() {
  testWidgets("an Error ends the action with an error instead of escaping", (tester) async {
    late AsyncAction action;
    await tester.pumpWidget(
      HookBuilder(
        builder: (context) {
          action = useAsyncAction();
          return const SizedBox();
        },
      ),
    );

    final ok = await action.run(() async => throw StateError("bug"));
    await tester.pump();

    expect(ok, isFalse);
    expect(action.error, isA<StateError>());
    expect(action.busy, isFalse);
  });
}
