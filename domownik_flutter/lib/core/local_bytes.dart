import "dart:typed_data";

import "local_bytes_stub.dart" if (dart.library.io) "local_bytes_io.dart" as disk;
import "logger.dart";

/// Bytes of an attachment on this device. Memory first, then the app-support directory (not on web).
class LocalBytes {
  final _memory = <String, Uint8List>{};

  Future<void> write(String relative, Uint8List bytes) async {
    _memory[relative] = Uint8List.fromList(bytes);
    try {
      await disk.writeLocalFile(relative, bytes);
    } on Object catch (error, stackTrace) {
      appLogger.warning("Could not store a file on this device", error, stackTrace);
    }
  }

  Future<Uint8List?> read(String relative) async {
    final cached = _memory[relative];
    if (cached != null) return cached;
    try {
      final bytes = await disk.readLocalFile(relative);
      if (bytes != null) _memory[relative] = bytes;
      return bytes;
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
