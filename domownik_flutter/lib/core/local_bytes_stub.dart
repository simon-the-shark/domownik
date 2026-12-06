import "dart:typed_data";

/// Web has no app-support directory; the in-memory copy is enough for the session.
Future<void> writeLocalFile(String relative, Uint8List bytes) async {}

Future<Uint8List?> readLocalFile(String relative) async => null;

Future<void> deleteLocalFile(String relative) async {}

Future<Uint8List?> readExternalFile(String path) async => null;
