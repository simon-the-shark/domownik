import "dart:async";

import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:file_picker/file_picker.dart";
import "package:flutter/services.dart";
import "package:flutter/widgets.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:image_picker/image_picker.dart";

import "../config/attachment_config.dart";
import "../core/logger.dart";
import "../core/share.dart";
import "../i18n/strings.g.dart";
import "../models/pending_attachment.dart";
import "../providers/attachments_provider.dart";
import "../utils/attachment_path.dart";
import "attachment_list.dart";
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
    super.key,
  });

  final AttachmentOwner kind;
  final UuidValue? ownerId;
  final List<PendingAttachment> pending;
  final ValueChanged<PendingAttachment> onAddPending;
  final ValueChanged<PendingAttachment> onRemovePending;

  /// Any kind of file instead of only PDFs (notes keep whatever the household needs).
  final bool anyFile;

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
      if (!ok && context.mounted) showUndoSnackbar(context, message: context.t.common.attachments.tooBig);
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
        final bytes = await ref.read(attachmentWriterProvider.notifier).load(saved[index]);
        if (bytes == null) return;
        await AppShare.bytesFile(bytes, name: saved[index].fileName, mimeType: saved[index].mimeType);
        return;
      }
      final file = pending[index - saved.length];
      await AppShare.bytesFile(file.bytes, name: file.fileName, mimeType: file.mimeType);
    }

    return AttachmentList(
      names: names,
      onAddPhoto: () => unawaited(_photo().then(take)),
      anyFile: anyFile,
      onAddFile: () => unawaited(_file(anyFile: anyFile).then(take)),
      onOpen: (index) => unawaited(openAt(index)),
      onRemove: (index) => unawaited(removeAt(index)),
    );
  }
}

Future<PendingAttachment?> _photo() async {
  try {
    // Scaled down and re-encoded as JPEG: full-size phone photos are large and may come as HEIC.
    final photo = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: AttachmentConfig.maxPhotoSide,
      maxHeight: AttachmentConfig.maxPhotoSide,
      imageQuality: AttachmentConfig.photoQuality,
      requestFullMetadata: false,
    );
    if (photo == null) return null;
    return PendingAttachment(fileName: photo.name, mimeType: "image/jpeg", bytes: await photo.readAsBytes());
  } on MissingPluginException catch (error, stackTrace) {
    appLogger.warning("The photo picker is not available here", error, stackTrace);
    return null;
  } on PlatformException catch (error, stackTrace) {
    appLogger.warning("Picking a photo failed", error, stackTrace);
    return null;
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
