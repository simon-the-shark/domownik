import "package:flutter_hooks/flutter_hooks.dart";

/// [action] guarded so a call while the previous one still runs does nothing: a double tap on "Zapisz" saves once.
/// Unlike `useAsyncAction`, errors are not caught.
Future<void> Function() useSingleRun(Future<void> Function() action) {
  final running = useRef(false);
  return () async {
    if (running.value) return;
    running.value = true;
    try {
      await action();
    } finally {
      running.value = false;
    }
  };
}
