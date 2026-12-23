import "dart:typed_data";

import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";

import "../config/attachment_config.dart";
import "../models/pending_attachment.dart";
import "../utils/shrink_photo.dart";
import "attachments_provider.dart";
import "sync_session_provider.dart";

part "member_photo_provider.g.dart";

/// The profile photo of everyone who has one, by member id. They are attachments of the member, so they sync, wait for
/// the internet and work offline like any other file.
@Riverpod(keepAlive: true)
Stream<IMap<UuidValue, Attachment>> memberPhotos(Ref ref) async* {
  final session = await ref.watch(syncSessionProvider.future);
  yield* Attachment.db
      .watch(session, where: (t) => t.ownerKind.equals(AttachmentOwner.member), orderBy: (t) => t.createdAt)
      // Oldest first, so the newest photo of a person wins.
      .map((rows) => {for (final row in rows) row.ownerId: row}.lock);
}

/// The image of a member's profile photo; null without one, or while it cannot be downloaded.
@riverpod
Future<Uint8List?> memberPhoto(Ref ref, UuidValue memberId) async {
  // Again once the other phone has finished uploading it, not on every change of the row.
  ref.watch(memberPhotosProvider.select((photos) => _version(photos.value?[memberId])));
  final row = ref.read(memberPhotosProvider).value?[memberId];
  if (row == null) return null;
  final link = ref.keepAlive();
  final bytes = await ref.read(attachmentWriterProvider.notifier).load(row);
  // Kept once it is here, so avatars don't blink from screen to screen; a failed download is tried again next time.
  if (bytes == null) link.close();
  return bytes;
}

(String, bool)? _version(Attachment? row) => row == null ? null : (row.storagePath, row.uploadedAt != null);

/// Changes the signed-in person's profile photo.
@Riverpod(keepAlive: true)
class MemberPhotoWriter extends _$MemberPhotoWriter {
  @override
  void build() {}

  /// Replaces the photo. False when it is not an image or the household has no shared space yet.
  Future<bool> replace(UuidValue memberId, PendingAttachment photo) async {
    final small = await shrinkPhoto(photo, maxSide: AttachmentConfig.maxProfilePhotoSide);
    if (small == null) return false;
    final session = await ref.read(syncSessionProvider.future);
    final writer = ref.read(attachmentWriterProvider.notifier);
    final old = await Attachment.db.find(session, where: (t) => t.ownerId.equals(memberId));
    final saved = await writer.add(
      kind: AttachmentOwner.member,
      ownerId: memberId,
      fileName: small.fileName,
      mimeType: small.mimeType,
      bytes: small.bytes,
    );
    if (saved) {
      for (final row in old) {
        await writer.remove(row);
      }
    }
    return saved;
  }

  /// Back to the initial. Returns the removed rows for undo ([AttachmentWriter.restoreOwned]).
  Future<List<Attachment>> remove(UuidValue memberId) =>
      ref.read(attachmentWriterProvider.notifier).deleteOwned(memberId);
}
