import "dart:async";

import "package:clock/clock.dart";
import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart";

import "../utils/dates.dart";

/// The current day. Rebuilds the widget after midnight, and when the app comes back to the screen on another day
/// (timers stand still in the background): an app kept in memory would otherwise go on showing yesterday.
///
/// Use it on every screen that shows something relative to today, even when only the widgets below read the date.
DateTime useToday() {
  final shown = useState(today());
  void refresh() => shown.value = today();
  useEffect(() {
    late Timer timer;
    void waitForMidnight() {
      final now = clock.now();
      timer = Timer(addDays(now, 1).difference(now), () {
        refresh();
        // Again also when the clock was set back meanwhile and it is still the same day.
        waitForMidnight();
      });
    }

    waitForMidnight();
    return () => timer.cancel();
  }, [shown.value]);
  useOnAppLifecycleStateChange((_, state) {
    if (state == AppLifecycleState.resumed) refresh();
  });
  return shown.value;
}
