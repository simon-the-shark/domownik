import "dart:io";

import "package:domownik/core/old_ai_model_io.dart";
import "package:flutter_test/flutter_test.dart";
import "package:path/path.dart" as p;

void main() {
  test("deletes only the files with the prefix, directly in the directory", () async {
    final directory = Directory.systemTemp.createTempSync("old_ai_model");
    addTearDown(() => directory.deleteSync(recursive: true));
    File file(String name) => File(p.join(directory.path, name));
    for (final name in ["gemma-4-E2B-it.litertlm", "gemma-4-E2B-it.litertlm.xnnpack_cache", "domownik.db"]) {
      file(name).writeAsStringSync("x");
    }
    Directory(p.join(directory.path, "gemma-4-E2B-it-folder")).createSync();

    expect(await deleteFilesStartingWith("gemma-4-E2B-it", directory), 2);
    expect(file("domownik.db").existsSync(), isTrue);
    expect(directory.listSync(), hasLength(2));
    expect(await deleteFilesStartingWith("gemma", Directory(p.join(directory.path, "missing"))), 0);
  });
}
