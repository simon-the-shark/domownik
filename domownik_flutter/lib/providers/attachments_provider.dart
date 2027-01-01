import "dart:async";
import "dart:convert";

import "package:clock/clock.dart";
import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter/foundation.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";
import "package:shared_preferences/shared_preferences.dart";

import "../config/attachment_config.dart";
import "../core/local_bytes.dart";
import "../core/logger.dart";
import "../core/serverpod_client.dart";
import "../models/pending_attachment.dart";
import "../utils/attachment_path.dart";
import "../utils/store_changes.dart";
import "household_provider.dart";
import "sync_session_provider.dart";
import "sync_status_provider.dart";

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

/// The bytes of a photo shown with record [ownerId]; null while they can't be had (see [loadForScreen]).
@riverpod
Future<Uint8List?> attachmentPhoto(Ref ref, String ownerId, UuidValue id) async {
  Attachment? find(AsyncValue<IList<Attachment>> rows) => rows.value?.where((row) => row.id == id).firstOrNull;
  final rows = recordAttachmentsProvider(ownerId);
  ref.watch(rows.select((rows) => fileVersion(find(rows))));
  final row = find(ref.read(rows));
  return row == null ? null : loadForScreen(ref, row);
}

/// Changes when the file of [row] is worth asking for again: once the phone that added it has finished uploading it, not
/// on every change of the row.
(String, bool)? fileVersion(Attachment? row) => row == null ? null : (row.storagePath, row.uploadedAt != null);

/// The bytes of [row] for a provider that shows them. When they can't be had, the provider starts over once sync gets
/// through, and in a while: the photo stays on screen, so nothing else would ask again.
Future<Uint8List?> loadForScreen(Ref ref, Attachment row) async {
  final bytes = await ref.read(attachmentWriterProvider.notifier).load(row);
  if (bytes != null || !ref.mounted) return bytes;
  ref.listen(syncStatusProvider, (_, status) {
    if (status == SyncStatus.synced) ref.invalidateSelf();
  });
  final retry = Timer(AttachmentConfig.photoRetryDelay, ref.invalidateSelf);
  ref.onDispose(retry.cancel);
  return null;
}

/// Saves attachment rows locally and uploads the bytes when the server answers; [uploadPending] retries the ones
/// saved while it did not.
@Riverpod(keepAlive: true)
class AttachmentWriter extends _$AttachmentWriter {
  final _files = LocalBytes();
  var _uploadingPending = false;

  @visibleForTesting
  Duration directUploadTimeout = AttachmentConfig.directUploadTimeout;

  var _droppingDeleted = false;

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
    final space = await householdSpace(ref);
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
    final space = await householdSpace(ref);
    if (space == null) return null;
    try {
      final data = await ref.read(patientClientProvider).attachment.download(space, row.storagePath);
      final bytes = data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
      await _files.write(row.storagePath, bytes);
      return bytes;
    } on Object catch (error, stackTrace) {
      appLogger.warning("Could not download an attachment", error, stackTrace);
      return null;
    }
  }

  /// Removes the row; [restore] puts it back. The file itself goes after [AttachmentConfig.deletedFilesGrace].
  Future<void> remove(Attachment row) async {
    await writeInHousehold(
      ref,
      (session, transaction) => Attachment.db.deleteRow(session, row, transaction: transaction),
    );
    unawaited(_dropFilesLater([row]));
  }

  Future<void> restore(Attachment row) => restoreOwned([row]);

  /// Removes the files of a record that is itself being deleted and returns them for [restoreOwned]. The files
  /// themselves go after [AttachmentConfig.deletedFilesGrace], unless the rows came back by then.
  Future<List<Attachment>> deleteOwned(UuidValue ownerId) async {
    final session = await ref.read(syncSessionProvider.future);
    final rows = await Attachment.db.find(session, where: (t) => t.ownerId.equals(ownerId));
    if (rows.isEmpty) return const [];
    await writeInHousehold(
      ref,
      (session, transaction) => Attachment.db.delete(session, rows, transaction: transaction),
    );
    unawaited(_dropFilesLater(rows));
    return rows;
  }

  /// Puts back rows removed by [deleteOwned] or [remove]; [ownerId] when the restored record got a new id.
  Future<void> restoreOwned(List<Attachment> rows, {UuidValue? ownerId}) async {
    if (rows.isEmpty) return;
    await writeInHousehold(
      ref,
      (session, transaction) => Attachment.db.insert(session, [
        for (final row in rows)
          if (ownerId == null) row else row.copyWith(ownerId: ownerId),
      ], transaction: transaction),
    );
  }

  /// Deletes the local and stored files of [rows] once undo is no longer possible. Noted on this phone first: the app
  /// may be closed by then, or the server out of reach.
  Future<void> _dropFilesLater(List<Attachment> rows) async {
    final now = clock.now().toUtc().toIso8601String();
    await _changeDeleted(
      (files) => files.addAll({
        for (final row in rows) "${row.id}": {"path": row.storagePath, "at": now},
      }),
    );
    await Future<void>.delayed(AttachmentConfig.deletedFilesGrace);
    if (ref.mounted) await dropDeletedFiles();
  }

  /// Deletes the files of removed attachments whose time for undo has passed, unless their rows are back. What the
  /// server doesn't answer to waits for the next call.
  Future<void> dropDeletedFiles() async {
    if (_droppingDeleted) return;
    _droppingDeleted = true;
    try {
      final session = await ref.read(syncSessionProvider.future);
      final files = _readDeleted(await SharedPreferences.getInstance());
      for (final MapEntry(key: id, value: file) in files.entries) {
        if (file case {"path": final String path, "at": final String at}) {
          final age = clock.now().difference(DateTime.parse(at));
          if (age < AttachmentConfig.deletedFilesGrace) continue;
          if (await Attachment.db.findById(session, UuidValue.fromString(id)) == null) {
            await _files.delete(path);
            if (!await _deleteRemote(path) && age < AttachmentConfig.deletedFilesMaxAge) continue;
          }
        }
        await _changeDeleted((files) => files.remove(id));
      }
    } on Exception catch (error, stackTrace) {
      appLogger.warning("Could not delete the files of removed attachments", error, stackTrace);
    } finally {
      _droppingDeleted = false;
    }
  }

  Future<void> _changeDeleted(void Function(Map<String, Object?> files) change) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final files = _readDeleted(prefs);
      change(files);
      await prefs.setString(AttachmentConfig.deletedFilesKey, jsonEncode(files));
    } on Object catch (error, stackTrace) {
      appLogger.warning("Could not note deleted attachments", error, stackTrace);
    }
  }

  Map<String, Object?> _readDeleted(SharedPreferences prefs) =>
      switch (jsonDecode(prefs.getString(AttachmentConfig.deletedFilesKey) ?? "{}")) {
        final Map<String, Object?> files => files,
        _ => {},
      };

  /// Uploads the files this phone saved while the server was out of reach (rows not marked uploaded whose bytes are
  /// here). Called whenever sync gets through again; one run at a time.
  Future<void> uploadPending() async {
    if (_uploadingPending) return;
    _uploadingPending = true;
    try {
      final session = await ref.read(syncSessionProvider.future);
      final space = await householdSpace(ref);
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
      if (!await _send(row.storagePath, ByteData.sublistView(bytes), space)) {
        appLogger.warning("Attachment stays on this device: the server did not get it");
        return;
      }
      await writeInHousehold(
        ref,
        (session, transaction) => row.changeStored(
          session,
          (stored) => stored.copyWith(uploadedAt: clock.now().toUtc()),
          transaction: transaction,
        ),
      );
    } on Object catch (error, stackTrace) {
      appLogger.warning("Attachment stays on this device until the server is reachable", error, stackTrace);
    }
  }

  /// Sends the file through the server, which reaches the storage wherever it is. Straight to the storage when it is too
  /// large for that, or the server is an older one.
  Future<bool> _send(String path, ByteData bytes, UuidValue space) async =>
      (bytes.lengthInBytes <= AttachmentConfig.maxCallBytes && await _sendThroughServer(path, bytes, space)) ||
      await _sendDirectly(path, bytes, space);

  Future<bool> _sendThroughServer(String path, ByteData bytes, UuidValue space) async {
    try {
      return await ref.read(patientClientProvider).attachment.upload(space, path, bytes);
    } on Exception catch (error, stackTrace) {
      appLogger.warning("Could not send an attachment through the server", error, stackTrace);
      return false;
    }
  }

  Future<bool> _sendDirectly(String path, ByteData bytes, UuidValue space) async {
    try {
      final attachments = ref.read(serverpodClientProvider).attachment;
      final description = await attachments.uploadDescription(space, path);
      final sent = await FileUploader(description)
          .uploadByteData(bytes)
          .timeout(directUploadTimeout, onTimeout: () => false);
      return sent && await attachments.verifyUpload(space, path);
    } on Exception catch (error, stackTrace) {
      appLogger.warning("Could not send an attachment to the storage", error, stackTrace);
      return false;
    }
  }

  Future<bool> _deleteRemote(String path) async {
    try {
      final space = await householdSpace(ref);
      if (space == null) return false;
      await ref.read(serverpodClientProvider).attachment.delete(space, path);
      return true;
    } on Object catch (error, stackTrace) {
      appLogger.warning("Could not delete an attachment from storage", error, stackTrace);
      return false;
    }
  }
}
