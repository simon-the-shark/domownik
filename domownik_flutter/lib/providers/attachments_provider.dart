import "dart:async";
import "dart:typed_data";

import "package:clock/clock.dart";
import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";

import "../config/attachment_config.dart";
import "../core/local_bytes.dart";
import "../core/logger.dart";
import "../core/serverpod_client.dart";
import "../models/pending_attachment.dart";
import "../utils/attachment_path.dart";
import "household_provider.dart";
import "sync_session_provider.dart";

part "attachments_provider.g.dart";

/// Files kept with one record, oldest first. Empty until that record has an id.
@riverpod
Stream<IList<Attachment>> recordAttachments(Ref ref, String ownerId) async* {
  final session = await ref.watch(syncSessionProvider.future);
  final id = UuidValue.fromString(ownerId);
  yield* Attachment.db
      .watch(session, where: (t) => t.ownerId.equals(id), orderBy: (t) => t.createdAt)
      .map((rows) => rows.toIList());
}

/// Saves attachment rows locally and uploads the bytes when the server answers; [uploadPending] retries the ones
/// saved while it did not.
@Riverpod(keepAlive: true)
class AttachmentWriter extends _$AttachmentWriter {
  final _files = LocalBytes();
  var _uploadingPending = false;

  @override
  void build() {}

  /// False when the file is over [AttachmentConfig.maxBytes] or the household has no shared space yet.
  Future<bool> add({
    required AttachmentOwner kind,
    required UuidValue ownerId,
    required String fileName,
    required String mimeType,
    required Uint8List bytes,
  }) async {
    if (bytes.length > AttachmentConfig.maxBytes) return false;
    final session = await ref.read(syncSessionProvider.future);
    final household = await Household.db.findFirstRow(session, orderBy: (t) => t.createdAt);
    final space = household?.spaceUuid;
    if (space == null) return false;
    final id = const Uuid().v7obj();
    final path = attachmentStoragePath(
      spaceId: space.uuid,
      fileId: id.uuid,
      extension: attachmentExtension(mimeType: mimeType, fileName: fileName),
    );
    await _files.write(path, bytes);
    final saved = await writeInHousehold(
      ref,
      (session, transaction) => Attachment.db.insertRow(
        session,
        Attachment(
          id: id,
          ownerKind: kind,
          ownerId: ownerId,
          storagePath: path,
          fileName: fileName,
          mimeType: mimeType,
          sizeBytes: bytes.length,
          createdAt: clock.now().toUtc(),
        ),
        transaction: transaction,
      ),
    );
    unawaited(_upload(saved, bytes, space));
    return true;
  }

  Future<void> addPending({
    required AttachmentOwner kind,
    required UuidValue ownerId,
    required List<PendingAttachment> pending,
  }) async {
    for (final file in pending) {
      await add(kind: kind, ownerId: ownerId, fileName: file.fileName, mimeType: file.mimeType, bytes: file.bytes);
    }
  }

  /// Bytes still on this device, or downloaded from the household's storage.
  Future<Uint8List?> load(Attachment row) async {
    final local = await _files.read(row.storagePath);
    if (local != null) return local;
    final session = await ref.read(syncSessionProvider.future);
    final space = (await Household.db.findFirstRow(session, orderBy: (t) => t.createdAt))?.spaceUuid;
    if (space == null) return null;
    try {
      final data = await ref.read(serverpodClientProvider).attachment.download(space, row.storagePath);
      final bytes = data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
      await _files.write(row.storagePath, bytes);
      return bytes;
    } on Object catch (error, stackTrace) {
      appLogger.warning("Could not download an attachment", error, stackTrace);
      return null;
    }
  }

  /// Removes the row and the local file. Returns the bytes so the caller can undo.
  Future<Uint8List?> remove(Attachment row) async {
    final bytes = await _files.read(row.storagePath);
    await writeInHousehold(
      ref,
      (session, transaction) => Attachment.db.deleteRow(session, row, transaction: transaction),
    );
    await _files.delete(row.storagePath);
    unawaited(_deleteRemote(row));
    return bytes;
  }

  Future<void> restore(Attachment row, Uint8List bytes) async {
    await _files.write(row.storagePath, bytes);
    await writeInHousehold(
      ref,
      (session, transaction) => Attachment.db.insertRow(session, row, transaction: transaction),
    );
    final session = await ref.read(syncSessionProvider.future);
    final space = (await Household.db.findFirstRow(session, orderBy: (t) => t.createdAt))?.spaceUuid;
    if (space != null) unawaited(_upload(row, bytes, space));
  }

  /// Drops every file of a record that is itself being deleted.
  Future<void> deleteOwned(UuidValue ownerId) async {
    final session = await ref.read(syncSessionProvider.future);
    final rows = await Attachment.db.find(session, where: (t) => t.ownerId.equals(ownerId));
    if (rows.isEmpty) return;
    await writeInHousehold(
      ref,
      (session, transaction) => Attachment.db.delete(session, rows, transaction: transaction),
    );
    for (final row in rows) {
      await _files.delete(row.storagePath);
      unawaited(_deleteRemote(row));
    }
  }

  /// Uploads the files this phone saved while the server was out of reach (rows not marked uploaded whose bytes are
  /// here). Called whenever sync gets through again; one run at a time.
  Future<void> uploadPending() async {
    if (_uploadingPending) return;
    _uploadingPending = true;
    try {
      final session = await ref.read(syncSessionProvider.future);
      final space = (await Household.db.findFirstRow(session, orderBy: (t) => t.createdAt))?.spaceUuid;
      if (space == null) return;
      final rows = await Attachment.db.find(session, where: (t) => t.uploadedAt.equals(null));
      for (final row in rows) {
        final bytes = await _files.read(row.storagePath);
        if (bytes != null) await _upload(row, bytes, space);
      }
    } on Exception catch (error, stackTrace) {
      appLogger.warning("Could not upload the waiting attachments", error, stackTrace);
    } finally {
      _uploadingPending = false;
    }
  }

  Future<void> _upload(Attachment row, Uint8List bytes, UuidValue space) async {
    try {
      final client = ref.read(serverpodClientProvider);
      final description = await client.attachment.uploadDescription(space, row.storagePath);
      final uploaded = await FileUploader(description).uploadByteData(ByteData.sublistView(bytes));
      if (!uploaded || !await client.attachment.verifyUpload(space, row.storagePath)) return;
      await writeInHousehold(
        ref,
        (session, transaction) =>
            Attachment.db.updateRow(session, row.copyWith(uploadedAt: clock.now().toUtc()), transaction: transaction),
      );
    } on Object catch (error, stackTrace) {
      appLogger.warning("Attachment stays on this device until the server is reachable", error, stackTrace);
    }
  }

  Future<void> _deleteRemote(Attachment row) async {
    try {
      final session = await ref.read(syncSessionProvider.future);
      final space = (await Household.db.findFirstRow(session, orderBy: (t) => t.createdAt))?.spaceUuid;
      if (space == null) return;
      await ref.read(serverpodClientProvider).attachment.delete(space, row.storagePath);
    } on Object catch (error, stackTrace) {
      appLogger.warning("Could not delete an attachment from storage", error, stackTrace);
    }
  }
}
