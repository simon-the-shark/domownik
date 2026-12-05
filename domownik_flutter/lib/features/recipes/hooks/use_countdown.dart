import "dart:async";

import "package:flutter_hooks/flutter_hooks.dart";

const _tick = Duration(seconds: 1);

/// A kitchen timer: `start(duration)`, `stop()`, and what's left (null when not running; zero when done).
({Duration? left, void Function(Duration) start, void Function() stop}) useCountdown() {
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
    timer.value = Timer.periodic(_tick, (tick) {
      final next = (left.value ?? Duration.zero) - _tick;
      left.value = next <= Duration.zero ? Duration.zero : next;
      if (next <= Duration.zero) tick.cancel();
    });
  }

  return (left: left.value, start: start, stop: stop);
}
