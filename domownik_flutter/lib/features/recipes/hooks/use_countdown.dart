import "dart:async";

import "package:clock/clock.dart";
import "package:flutter/foundation.dart";
import "package:flutter_hooks/flutter_hooks.dart";

const _tick = Duration(seconds: 1);

/// A kitchen timer: `start(duration)`, `stop()`, and what's left (null when not running; zero when done).
///
/// Counts to a time on the clock: ticks stop while the phone sleeps or the app is in the background. [onDone] is called
/// at zero.
({Duration? left, void Function(Duration) start, void Function() stop}) useCountdown({required VoidCallback onDone}) {
  final left = useState<Duration?>(null);
  final timer = useRef<Timer?>(null);
  useEffect(
    () =>
        () => timer.value?.cancel(),
    const [],
  );

  void stop() {
    timer.value?.cancel();
    timer.value = null;
    left.value = null;
  }

  void start(Duration duration) {
    stop();
    left.value = duration;
    final end = clock.now().add(duration);
    timer.value = Timer.periodic(_tick, (tick) {
      final seconds = (end.difference(clock.now()).inMilliseconds / Duration.millisecondsPerSecond).ceil();
      left.value = seconds <= 0 ? Duration.zero : Duration(seconds: seconds);
      if (seconds > 0) return;
      tick.cancel();
      onDone();
    });
  }

  return (left: left.value, start: start, stop: stop);
}
