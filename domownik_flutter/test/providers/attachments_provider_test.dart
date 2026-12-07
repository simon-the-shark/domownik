import "package:clock/clock.dart";
import "package:domownik/providers/attachments_provider.dart";
import "package:domownik_client/domownik_client.dart";
import "package:flutter_test/flutter_test.dart";

import "../testing/fake_household.dart";

void main() {
  test("undo of a deleted record brings its files back, under the record's new id", () async {
    final fake = await FakeHousehold.create();
    final writer = fake.container().read(attachmentWriterProvider.notifier);
    final owner = const Uuid().v7obj();
    final file = await Attachment.db.insertRow(
      fake.session,
      Attachment(
        ownerKind: AttachmentOwner.deadline,
        ownerId: owner,
        storagePath: "space/file.pdf",
        fileName: "polisa.pdf",
        mimeType: "application/pdf",
        sizeBytes: 3,
        createdAt: clock.now().toUtc(),
      ),
    );

    final removed = await writer.deleteOwned(owner);
    expect(removed.map((row) => row.id), [file.id]);
    expect(await Attachment.db.count(fake.session), 0);

    final restoredOwner = const Uuid().v7obj();
    await writer.restoreOwned(removed, ownerId: restoredOwner);
    final back = await Attachment.db.findById(fake.session, file.id!);
    expect(back?.ownerId, restoredOwner);
    expect(back?.storagePath, "space/file.pdf");
  });
}
