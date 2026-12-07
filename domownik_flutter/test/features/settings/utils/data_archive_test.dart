import "dart:convert";
import "dart:typed_data";

import "package:archive/archive.dart";
import "package:domownik/features/settings/utils/data_archive.dart";
import "package:flutter_test/flutter_test.dart";

void main() {
  test("puts tables as JSON, files at their paths, a manifest and the readme", () {
    final zip = buildDataArchive(
      tables: {
        "expenses": [
          {"title": "Biedronka", "amount": 4599},
        ],
        "recipes": const [],
      },
      files: [
        (path: "expenses/a.jpg", bytes: Uint8List.fromList([1, 2, 3])),
      ],
      missingFiles: ["expenses/b.jpg"],
      readme: "Czytaj mnie",
      exportedAt: DateTime.utc(2026, 12, 6, 12),
    );

    final archive = ZipDecoder().decodeBytes(zip);
    String text(String name) => utf8.decode(archive.findFile(name)!.content);

    expect(jsonDecode(text("data/expenses.json")), [
      {"title": "Biedronka", "amount": 4599},
    ]);
    expect(jsonDecode(text("data/recipes.json")), isEmpty);
    expect(archive.findFile("files/expenses/a.jpg")!.content, [1, 2, 3]);
    expect(text("README.txt"), "Czytaj mnie");
    expect(jsonDecode(text("manifest.json")), {
      "format": 1,
      "exportedAt": "2026-12-06T12:00:00.000Z",
      "tables": {"expenses": 1, "recipes": 0},
      "files": 1,
      "missingFiles": ["expenses/b.jpg"],
    });
  });
}
