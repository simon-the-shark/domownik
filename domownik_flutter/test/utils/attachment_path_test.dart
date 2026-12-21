import "package:domownik/utils/attachment_path.dart";
import "package:flutter_test/flutter_test.dart";

void main() {
  test("a file of any kind gets its type from the extension", () {
    expect(attachmentMimeType("Umowa.PDF"), "application/pdf");
    expect(attachmentMimeType("lista.xlsx"), "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet");
    expect(attachmentMimeType("kopia.zip"), "application/zip");
    expect(attachmentMimeType("bez_rozszerzenia"), "application/octet-stream");
  });

  test("the storage extension of an unknown type comes from the file name", () {
    expect(attachmentExtension(mimeType: "application/octet-stream", fileName: "notatka.TXT"), "txt");
    expect(attachmentExtension(mimeType: "application/octet-stream", fileName: "dziwne.rozszerzenie"), "bin");
  });
}
