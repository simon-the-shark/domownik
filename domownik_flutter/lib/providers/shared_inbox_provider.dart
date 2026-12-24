import "package:clock/clock.dart";
import "package:domownik_client/domownik_client.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";

import "../config/attachment_config.dart";
import "../config/shortcuts_config.dart";
import "../core/local_bytes.dart";
import "../core/logger.dart";
import "../i18n/strings.g.dart";
import "../utils/shared_content.dart";
import "attachments_provider.dart";
import "household_provider.dart";

part "shared_inbox_provider.g.dart";

/// What happened to a share: whether it waits in the inbox now, and whether a file over `AttachmentConfig.maxBytes` was
/// left out of it.
typedef ShareResult = ({bool kept, bool tooLarge});

/// Files and text shared into the app from another one (a PDF invoice, a photo of a receipt, an e-receipt) wait in
/// "Do przejrzenia", like messages of the household e-mail, until someone saves them as an expense or a deadline.
@Riverpod(keepAlive: true)
class SharedInbox extends _$SharedInbox {
  final _files = LocalBytes();

  @override
  void build() {}

  /// Puts [content] into the inbox, without the files that are too large.
  Future<ShareResult> receive(SharedDocuments content) async {
    final readable = [
      for (final file in content.files)
        (name: sharedFileName(file.path), mimeType: sharedMimeType(file), bytes: await _files.readExternal(file.path)),
    ].where((file) => file.bytes != null).toList();
    final files = readable.where((file) => file.bytes!.length <= AttachmentConfig.maxBytes).toList();
    final tooLarge = files.length < readable.length;
    final text = content.text;
    if (files.isEmpty && text == null) return (kept: false, tooLarge: tooLarge);
    final kind = switch (files.firstOrNull?.mimeType) {
      "application/pdf" => InboxKind.invoice,
      final mime? when mime.startsWith("image/") => InboxKind.receipt,
      _ => InboxKind.unknown,
    };
    final now = clock.now().toUtc();
    final subject = files.firstOrNull?.name ?? text!.split("\n").first;
    final document = await writeInHousehold(
      ref,
      (session, transaction) => InboxDocument.db.insertRow(
        session,
        InboxDocument(
          kind: kind,
          status: InboxStatus.pending,
          sender: t.shortcuts.share.sender,
          subject: subject,
          receivedAt: now,
          bodyText: text == null || text.length <= ShortcutsConfig.sharedTextLength
              ? text
              : text.substring(0, ShortcutsConfig.sharedTextLength),
          messageId: "share:${const Uuid().v7()}",
          createdAt: now,
        ),
        transaction: transaction,
      ),
    );
    final writer = ref.read(attachmentWriterProvider.notifier);
    for (final file in files) {
      final kept = await writer.add(
        kind: AttachmentOwner.inbox,
        ownerId: document.id!,
        fileName: file.name,
        mimeType: file.mimeType,
        bytes: file.bytes!,
      );
      if (!kept) appLogger.warning("A shared file could not be kept");
    }
    return (kept: true, tooLarge: tooLarge);
  }
}
