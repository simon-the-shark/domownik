import "dart:async";

import "package:flutter_hooks/flutter_hooks.dart";

import "../core/logger.dart";
import "../core/sentry.dart";

typedef AsyncAction = ({bool busy, Object? error, Future<bool> Function(Future<void> Function() action) run});

/// "Is submitting" + last error for a button that calls the server or the database. `run` returns true on success.
AsyncAction useAsyncAction() {
  final busy = useState(false);
  final error = useState<Object?>(null);
  final context = useContext();
  Future<bool> run(Future<void> Function() action) async {
    if (busy.value) return false;
    busy.value = true;
    error.value = null;
    try {
      await action();
      return true;
    } on Exception catch (e, stackTrace) {
      appLogger.warning("Action failed", e, stackTrace);
      if (context.mounted) error.value = e;
      return false;
    } on Object catch (e, stackTrace) {
      // A bug (an Error) must still end in a message under the button, not in a tap that seemingly does nothing.
      reportError(e, stackTrace, message: "Action failed with an error");
      if (context.mounted) error.value = e;
      return false;
    } finally {
      if (context.mounted) busy.value = false;
    }
  }

  return (busy: busy.value, error: error.value, run: run);
}
