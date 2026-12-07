import "package:flutter/foundation.dart";

import "local_bytes_stub.dart" if (dart.library.io) "local_bytes_io.dart" as disk;
import "logger.dart";

/// Bytes of an attachment on this device, in the app-support directory. Web has no such directory, so there (and
/// when the disk fails) they are kept in memory for the session.
class LocalBytes {
  final _memory = <String, Uint8List>{};

  Future<void> write(String relative, Uint8List bytes) async {
    if (kIsWeb) {
      _memory[relative] = Uint8List.fromList(bytes);
      return;
    }
    try {
      await disk.writeLocalFile(relative, bytes);
      _memory.remove(relative);
    } on Object catch (error, stackTrace) {
      appLogger.warning("Could not store a file on this device", error, stackTrace);
      _memory[relative] = Uint8List.fromList(bytes);
    }
  }

  Future<Uint8List?> read(String relative) async {
    final kept = _memory[relative];
    if (kept != null) return kept;
    try {
      return await disk.readLocalFile(relative);
    } on Object catch (error, stackTrace) {
      appLogger.warning("Could not read a file on this device", error, stackTrace);
      return null;
    }
  }

  /// A file outside the app's storage, e.g. one shared from another app; null when it cannot be read.
  Future<Uint8List?> readExternal(String path) async {
    try {
      return await disk.readExternalFile(path);
    } on Object catch (error, stackTrace) {
      appLogger.warning("Could not read a shared file", error, stackTrace);
      return null;
    }
  }

  Future<void> delete(String relative) async {
    _memory.remove(relative);
    try {
      await disk.deleteLocalFile(relative);
    } on Object catch (error, stackTrace) {
      appLogger.warning("Could not delete a file on this device", error, stackTrace);
    }
  }
}
