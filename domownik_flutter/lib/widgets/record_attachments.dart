import "dart:async";

import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:file_picker/file_picker.dart";
import "package:flutter/services.dart";
import "package:flutter/widgets.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";

import "../config/attachment_config.dart";
import "../core/logger.dart";
import "../core/photo_taker.dart";
import "../i18n/strings.g.dart";
import "../models/pending_attachment.dart";
import "../providers/attachments_provider.dart";
import "../utils/attachment_path.dart";
import "attachment_list.dart";
import "attachment_photo.dart";
import "open_attachment.dart";
import "undo_snackbar.dart";

/// Files of one record. Before it has an [ownerId], new files stay in [pending] until save.
class RecordAttachments extends ConsumerWidget {
  const RecordAttachments({
    required this.kind,
    required this.pending,
    required this.onAddPending,
    required this.onRemovePending,
    this.ownerId,
    this.anyFile = false,
    this.showPhotos = false,
    super.key,
  });

  final AttachmentOwner kind;
  final UuidValue? ownerId;
  final List<PendingAttachment> pending;
  final ValueChanged<PendingAttachment> onAddPending;
  final ValueChanged<PendingAttachment> onRemovePending;

  /// Any kind of file instead of only PDFs (notes keep whatever the household needs).
  final bool anyFile;

  /// Saved photos are shown right here instead of as a file name.
  final bool showPhotos;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ownerId = this.ownerId;
    final saved = ownerId == null
        ? const IListConst<Attachment>([])
        : ref.watch(recordAttachmentsProvider(ownerId.uuid)).value ?? const IListConst<Attachment>([]);
    final names = [for (final file in saved) file.fileName, for (final file in pending) file.fileName];

    Future<void> take(PendingAttachment? file) async {
      if (file == null) return;
      if (file.bytes.length > AttachmentConfig.maxBytes) {
        if (context.mounted) showUndoSnackbar(context, message: context.t.common.attachments.tooBig);
        return;
      }
      if (ownerId == null) {
        onAddPending(file);
        return;
      }
      final ok = await ref
          .read(attachmentWriterProvider.notifier)
          .add(kind: kind, ownerId: ownerId, fileName: file.fileName, mimeType: file.mimeType, bytes: file.bytes);
      if (!ok && context.mounted) showUndoSnackbar(context, message: context.t.common.saveError);
    }

    Future<void> removeAt(int index) async {
      if (index < saved.length) {
        final row = saved[index];
        await ref.read(attachmentWriterProvider.notifier).remove(row);
        if (!context.mounted) return;
        showUndoSnackbar(
          context,
          message: context.t.common.deleted(name: row.fileName),
          onUndo: () => unawaited(ref.read(attachmentWriterProvider.notifier).restore(row)),
        );
        return;
      }
      onRemovePending(pending[index - saved.length]);
    }

    Future<void> openAt(int index) async {
      if (index < saved.length) {
        await openAttachment(context, ref, saved[index]);
        return;
      }
      await openFile(context, pending[index - saved.length]);
    }

    return AttachmentList(
      names: names,
      photos: {
        if (showPhotos)
          for (final (index, file) in saved.indexed)
            if (isPhoto(file.mimeType))
              index: AttachmentPhoto(key: ValueKey(file.id), row: file, onRemove: () => unawaited(removeAt(index))),
      },
      onAddPhoto: () => unawaited(ref.read(photoTakerProvider).choose().then(take)),
      anyFile: anyFile,
      onAddFile: () => unawaited(_file(anyFile: anyFile).then(take)),
      onOpen: (index) => unawaited(openAt(index)),
      onRemove: (index) => unawaited(removeAt(index)),
    );
  }
}

Future<PendingAttachment?> _file({required bool anyFile}) async {
  try {
    final file = anyFile
        ? await FilePicker.pickFile()
        : await FilePicker.pickFile(type: FileType.custom, allowedExtensions: const ["pdf"]);
    if (file == null) return null;
    final mimeType = anyFile ? attachmentMimeType(file.name) : "application/pdf";
    return PendingAttachment(fileName: file.name, mimeType: mimeType, bytes: await file.readAsBytes());
  } on MissingPluginException catch (error, stackTrace) {
    appLogger.warning("The file picker is not available here", error, stackTrace);
    return null;
  } on PlatformException catch (error, stackTrace) {
    appLogger.warning("Picking a file failed", error, stackTrace);
    return null;
  }
}
