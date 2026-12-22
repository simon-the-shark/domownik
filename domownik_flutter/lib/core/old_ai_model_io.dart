import "dart:io";

import "package:path/path.dart" as p;
import "package:path_provider/path_provider.dart";

/// The model as flutter_edge_ai 2.8 stored it (with its engine's cache files next to it), and the leftovers of
/// unfinished downloads.
const _modelPrefix = "gemma-4-E2B-it";
const _downloadPrefix = "com.bbflight.background_downloader";

/// Deletes the files; returns how many there were.
Future<int> deleteOldAiModel() async =>
    await deleteFilesStartingWith(_modelPrefix, await getApplicationDocumentsDirectory()) +
    await deleteFilesStartingWith(_downloadPrefix, await getApplicationSupportDirectory());

/// Deletes the files directly in [directory] whose names start with [prefix]; returns how many.
Future<int> deleteFilesStartingWith(String prefix, Directory directory) async {
  if (!directory.existsSync()) return 0;
  var deleted = 0;
  await for (final entry in directory.list(followLinks: false)) {
    if (entry is! File || !p.basename(entry.path).startsWith(prefix)) continue;
    await entry.delete();
    deleted++;
  }
  return deleted;
}
