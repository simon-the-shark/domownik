import "package:domownik_client/domownik_client.dart";
import "package:flutter/widgets.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";

import "../core/share.dart";
import "../i18n/strings.g.dart";
import "../providers/attachments_provider.dart";
import "undo_snackbar.dart";

/// Opens the saved file [row] in the system share sheet, downloading it first when it is not on this device.
Future<void> openAttachment(BuildContext context, WidgetRef ref, Attachment row) async {
  final bytes = await ref.read(attachmentWriterProvider.notifier).load(row);
  if (bytes == null) {
    // Added on another phone and not downloaded here yet, without internet.
    if (context.mounted) showUndoSnackbar(context, message: context.t.common.attachments.downloadFailed);
    return;
  }
  await AppShare.bytesFile(bytes, name: row.fileName, mimeType: row.mimeType);
}
