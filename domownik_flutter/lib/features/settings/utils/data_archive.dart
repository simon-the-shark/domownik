import "dart:convert";
import "dart:typed_data";

import "package:archive/archive.dart";

/// One file kept with a record, as it goes into the export.
typedef ExportFile = ({String path, Uint8List bytes});

/// The zip of a full export: `data/<table>.json` for every table, the files under `files/` at their storage paths,
/// and `README.txt` saying what is where. Plain JSON and the original files, so the data can be read without the
/// app (the spec: "na wypadek przeprowadzki").
Uint8List buildDataArchive({
  required Map<String, List<Map<String, Object?>>> tables,
  required List<ExportFile> files,
  required List<String> missingFiles,
  required String readme,
  required DateTime exportedAt,
}) {
  final archive = Archive();
  void add(String path, List<int> bytes) => archive.addFile(ArchiveFile(path, bytes.length, bytes));

  const encoder = JsonEncoder.withIndent("  ");
  for (final MapEntry(:key, :value) in tables.entries) {
    add("data/$key.json", utf8.encode(encoder.convert(value)));
  }
  for (final file in files) {
    add("files/${file.path}", file.bytes);
  }
  add(
    "manifest.json",
    utf8.encode(
      encoder.convert({
        "format": 1,
        "exportedAt": exportedAt.toUtc().toIso8601String(),
        "tables": {for (final MapEntry(:key, :value) in tables.entries) key: value.length},
        "files": files.length,
        "missingFiles": missingFiles,
      }),
    ),
  );
  add("README.txt", utf8.encode(readme));
  return Uint8List.fromList(ZipEncoder().encodeBytes(archive));
}
