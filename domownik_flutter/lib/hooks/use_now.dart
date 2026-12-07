import "dart:async";

import "package:clock/clock.dart";
import "package:flutter_hooks/flutter_hooks.dart";

/// The current time, refreshed every [interval] (a wall clock).
DateTime useNow(Duration interval) {
  final now = useState(clock.now());
  useEffect(() {
    final timer = Timer.periodic(interval, (_) => now.value = clock.now());
    return timer.cancel;
  }, [interval]);
  return now.value;
}
