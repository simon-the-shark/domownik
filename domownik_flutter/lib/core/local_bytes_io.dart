import "dart:io";
import "dart:typed_data";

import "package:path/path.dart" as p;
import "package:path_provider/path_provider.dart";

Future<File> _file(String relative) async {
  final root = await getApplicationSupportDirectory();
  return File(p.joinAll([root.path, ...relative.split("/")]));
}

Future<void> writeLocalFile(String relative, Uint8List bytes) async {
  final file = await _file(relative);
  await file.parent.create(recursive: true);
  await file.writeAsBytes(bytes, flush: true);
}

Future<Uint8List?> readLocalFile(String relative) async {
  final file = await _file(relative);
  if (!file.existsSync()) return null;
  return file.readAsBytes();
}

Future<void> deleteLocalFile(String relative) async {
  final file = await _file(relative);
  if (file.existsSync()) file.deleteSync();
}

Future<Uint8List?> readExternalFile(String path) async {
  final file = File(path.startsWith("file://") ? Uri.parse(path).toFilePath() : path);
  if (!file.existsSync()) return null;
  return file.readAsBytes();
}
