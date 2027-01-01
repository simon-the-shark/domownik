import "package:domownik_client/domownik_client.dart";
import "package:flutter/widgets.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";

import "../core/share.dart";
import "../i18n/strings.g.dart";
import "../models/pending_attachment.dart";
import "../providers/attachments_provider.dart";
import "../utils/attachment_path.dart";
import "photo_viewer.dart";
import "undo_snackbar.dart";

/// Opens the saved file [row], downloading it first when it is not on this device (see [openFile]).
Future<void> openAttachment(BuildContext context, WidgetRef ref, Attachment row) async {
  final bytes = await ref.read(attachmentWriterProvider.notifier).load(row);
  if (!context.mounted) return;
  if (bytes == null) {
    // Added on another phone and not downloaded here yet, without internet.
    showUndoSnackbar(context, message: context.t.common.attachments.downloadFailed);
    return;
  }
  await openFile(context, PendingAttachment(fileName: row.fileName, mimeType: row.mimeType, bytes: bytes));
}

/// Shows a photo over the whole screen; any other file goes to the system share sheet, which finds an app for it.
Future<void> openFile(BuildContext context, PendingAttachment file) => isPhoto(file.mimeType)
    ? showPhotoViewer(context, bytes: file.bytes, name: file.fileName, mimeType: file.mimeType)
    : AppShare.bytesFile(file.bytes, name: file.fileName, mimeType: file.mimeType);
