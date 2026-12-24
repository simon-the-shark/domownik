import "dart:io";
import "dart:typed_data";

import "package:domownik/config/attachment_config.dart";
import "package:domownik/providers/shared_inbox_provider.dart";
import "package:domownik/utils/shared_content.dart";
import "package:domownik_client/domownik_client.dart";
import "package:flutter_test/flutter_test.dart";

import "../testing/fake_household.dart";

void main() {
  test("a shared file over the limit leaves no empty entry and is reported", () async {
    final fake = await FakeHousehold.create();
    final dir = await Directory.systemTemp.createTemp("domownik_share_");
    addTearDown(() => dir.delete(recursive: true));
    final file = File("${dir.path}/film.pdf")..writeAsBytesSync(Uint8List(AttachmentConfig.maxBytes + 1));
    final inbox = fake.container().read(sharedInboxProvider.notifier);

    final result = await inbox.receive(SharedDocuments(files: [(path: file.path, mimeType: "application/pdf")]));

    expect(result, (kept: false, tooLarge: true));
    expect(await InboxDocument.db.count(fake.session), 0);

    // Its text is still worth keeping.
    final withText = await inbox.receive(
      SharedDocuments(files: [(path: file.path, mimeType: "application/pdf")], text: "Faktura"),
    );
    expect(withText, (kept: true, tooLarge: true));
    expect((await InboxDocument.db.find(fake.session)).single.subject, "Faktura");
  });
}
