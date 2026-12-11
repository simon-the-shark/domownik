import "package:flutter_hooks/flutter_hooks.dart";
import "package:talker_flutter/talker_flutter.dart";

import "../../../config/about_config.dart";
import "../../../core/logger.dart";

/// The app's log history, newest first, updated as new entries come in. `clear` empties it.
({List<TalkerData> entries, void Function() clear}) useAppLogs() {
  final version = useState(0);
  useEffect(() {
    final subscription = appLogger.stream.listen((_) => version.value++);
    return subscription.cancel;
  }, const []);
  final entries = useMemoized(() => appLogger.history.reversed.take(AboutConfig.maxLogEntries).toList(), [
    version.value,
  ]);
  void clear() {
    appLogger.cleanHistory();
    version.value++;
  }

  return (entries: entries, clear: clear);
}
