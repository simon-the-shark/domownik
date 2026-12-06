import "dart:typed_data";

import "package:serverpod/serverpod.dart";
import "package:serverpod_auth_idp_server/core.dart";
import "package:serverpod_offline_sync_server/serverpod_offline_sync_server.dart";

import "../generated/protocol.dart";
import "attachment_storage.dart";

/// Files of attachments in private cloud storage. Every path is `attachments/<space>/<file>`, and only members of
/// that household space may upload, download or delete it. The Attachment rows themselves sync like other records.
class AttachmentEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  /// Photos and PDFs larger than this are refused.
  static const maxBytes = 15 * 1024 * 1024;

  /// A description for the client's FileUploader; the file goes straight to the storage.
  Future<String> uploadDescription(Session session, UuidValue space, String path) async {
    await _checkAccess(session, space, path);
    return session.storage.createUploadDescription(
      storageId: attachmentStorageId,
      path: path,
      options: const UploadOptions(maxFileSize: maxBytes),
    );
  }

  /// Confirms a direct upload; false when the file did not arrive.
  Future<bool> verifyUpload(Session session, UuidValue space, String path) async {
    await _checkAccess(session, space, path);
    return session.storage.verifyUpload(storageId: attachmentStorageId, path: path);
  }

  Future<ByteData> download(Session session, UuidValue space, String path) async {
    await _checkAccess(session, space, path);
    if (!await session.storage.fileExists(storageId: attachmentStorageId, path: path)) {
      throw AttachmentException(reason: AttachmentError.notFound);
    }
    return session.storage.retrieveFile(storageId: attachmentStorageId, path: path);
  }

  Future<void> delete(Session session, UuidValue space, String path) async {
    await _checkAccess(session, space, path);
    await session.storage.deleteFile(storageId: attachmentStorageId, path: path);
  }

  Future<void> _checkAccess(Session session, UuidValue space, String path) async {
    final segments = path.split("/");
    final valid =
        segments.length == 3 &&
        segments[0] == "attachments" &&
        segments[1] == space.uuid &&
        RegExp(r"^[A-Za-z0-9-]+\.[a-z0-9]{1,5}$").hasMatch(segments[2]);
    if (!valid) throw AttachmentException(reason: AttachmentError.notFound);
    final role = await session.offlineSync.spaces.roleOf(user: session.authenticated!.authUserId, space: space);
    if (role != OfflineSyncSpaceRole.readWrite) throw AttachmentException(reason: AttachmentError.notMember);
  }
}
