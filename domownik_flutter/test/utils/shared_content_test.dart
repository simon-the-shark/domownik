import "package:domownik/config/shortcuts_config.dart";
import "package:domownik/utils/shared_content.dart";
import "package:flutter_test/flutter_test.dart";

void main() {
  test("a link, alone or with its page title, is a recipe link", () {
    expect(
      (classifyShared(files: [], text: "https://example.com/szarlotka") as SharedLink?)?.url.toString(),
      "https://example.com/szarlotka",
    );
    expect(classifyShared(files: [], text: "Szarlotka babci https://example.com/s"), isA<SharedLink>());
  });

  test("files and longer text go to the inbox", () {
    final receipt = classifyShared(
      files: [(path: "/tmp/paragon.jpg", mimeType: "image/jpeg")],
      text: "https://example.com",
    );
    expect(receipt, isA<SharedDocuments>());
    expect((receipt! as SharedDocuments).files, hasLength(1));
    final text = classifyShared(files: [], text: "Paragon\nBiedronka\nSUMA 23,40");
    expect((text! as SharedDocuments).text, startsWith("Paragon"));
    expect(classifyShared(files: [], text: " "), isNull);
  });

  test("the app's own link from a tapped widget is not a share", () {
    expect(classifyShared(files: [], text: "${ShortcutsConfig.deepLinkBase}/shopping?focus=true"), isNull);
  });

  test("file names and types", () {
    expect(sharedFileName("/data/user/0/cache/Faktura%20123.pdf"), "Faktura 123.pdf");
    expect(sharedFileName("/data/user/0/cache/50% rabatu #2.pdf"), "50% rabatu #2.pdf");
    expect(sharedFileName("/data/user/0/cache/100%ff.pdf"), "100%ff.pdf");
    expect(sharedFileName("file:///private/var/Paragon%20z%20Lidla.jpg"), "Paragon z Lidla.jpg");
    expect(sharedMimeType((path: "/x/Faktura.PDF", mimeType: null)), "application/pdf");
    expect(sharedMimeType((path: "/x/a.jpg", mimeType: "image/*")), "image/jpeg");
    expect(sharedMimeType((path: "/x/a", mimeType: "image/png")), "image/png");
  });
}
