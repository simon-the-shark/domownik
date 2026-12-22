import "dart:async";

import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart";

import "../core/sentry.dart";
import "../i18n/strings.g.dart";
import "../widgets/undo_snackbar.dart";

/// The "Zapisz" of a form that writes to this phone's database: a call while the previous one still runs does nothing,
/// so a double tap saves once. When [save] fails a snackbar says so; let [save] close the form at its end, so it stays
/// open then with everything typed in. For actions on the server see `useAsyncAction`.
VoidCallback useSave(Future<void> Function() save) {
  final running = useRef(false);
  final context = useContext();
  Future<void> run() async {
    if (running.value) return;
    running.value = true;
    try {
      await save();
    } on Object catch (error, stackTrace) {
      reportError(error, stackTrace, message: "Saving a form failed");
      if (context.mounted) showUndoSnackbar(context, message: context.t.common.saveError);
    } finally {
      running.value = false;
    }
  }

  return () => unawaited(run());
}
