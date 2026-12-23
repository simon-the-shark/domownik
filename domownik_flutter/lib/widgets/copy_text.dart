import "dart:async";

import "package:flutter/services.dart";
import "package:flutter/widgets.dart";

import "../i18n/strings.g.dart";
import "undo_snackbar.dart";

/// Puts [text] on the clipboard and says so: nothing else on the screen would show that it worked.
void copyText(BuildContext context, String text, {String? message}) {
  unawaited(Clipboard.setData(ClipboardData(text: text)));
  showUndoSnackbar(context, message: message ?? context.t.common.copied);
}
