import "dart:typed_data";

import "package:serverpod/serverpod.dart";

import "../core/household_access.dart";
import "../generated/protocol.dart";
import "attachment_storage.dart";

/// Files of attachments in private cloud storage. Every path is `attachments/<space>/<file>`, and only members of
/// that household space may upload, download or delete it. The Attachment rows themselves sync like other records.
class AttachmentEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  /// Photos and PDFs larger than this are refused.
  static const maxBytes = 15 * 1024 * 1024;

  /// Files up to this size may also come in the call itself ([upload]). In base64 they fit `maxRequestSize`.
  static const maxCallBytes = 5 * 1024 * 1024;

  /// Stores a file sent in the call itself. Unlike a direct upload it needs no storage address the phone can reach (a
  /// store inside the server's network, a browser without CORS). False when it is too large or empty.
  Future<bool> upload(Session session, UuidValue space, String path, ByteData bytes) async {
    await _checkAccess(session, space, path);
    if (bytes.lengthInBytes == 0 || bytes.lengthInBytes > maxCallBytes) return false;
    await session.storage.storeFile(storageId: attachmentStorageId, path: path, byteData: bytes);
    return true;
  }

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
    await requireMember(session, space, refuse: () => AttachmentException(reason: AttachmentError.notMember));
  }
}
