import "dart:async";

import "package:flutter_hooks/flutter_hooks.dart";

/// Counts quick taps in a row (a [pause] between two starts over). Calls [onProgress] with the taps still missing
/// after each tap, and [onDone] once [target] taps are reached. Returns the tap callback.
void Function() useTapCounter({
  required int target,
  required Duration pause,
  required void Function(int remaining) onProgress,
  required void Function() onDone,
}) {
  final count = useRef(0);
  final timer = useRef<Timer?>(null);
  useEffect(
    () =>
        () => timer.value?.cancel(),
    const [],
  );
  return () {
    timer.value?.cancel();
    timer.value = Timer(pause, () => count.value = 0);
    count.value++;
    if (count.value >= target) {
      count.value = 0;
      timer.value?.cancel();
      onDone();
    } else {
      onProgress(target - count.value);
    }
  };
}
