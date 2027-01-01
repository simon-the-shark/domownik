import "dart:typed_data";

import "package:domownik/config/attachment_config.dart";
import "package:domownik/core/serverpod_client.dart";
import "package:domownik/models/pending_attachment.dart";
import "package:domownik/providers/attachments_provider.dart";
import "package:domownik/providers/member_photo_provider.dart";
import "package:domownik/providers/sync_status_provider.dart";
import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter_test/flutter_test.dart";

import "../testing/create_container.dart";
import "../testing/fake_household.dart";
import "../testing/png_photo.dart";

/// Downloads fail until [reachable].
class _FlakyWriter extends AttachmentWriter {
  var reachable = false;

  @override
  Future<Uint8List?> load(Attachment row) async => reachable ? Uint8List(1) : null;
}

void main() {
  Attachment photo(UuidValue owner, String path, int day) => Attachment(
    ownerKind: AttachmentOwner.member,
    ownerId: owner,
    storagePath: path,
    fileName: path,
    mimeType: "image/jpeg",
    sizeBytes: 1,
    createdAt: DateTime.utc(2026, 12, day),
  );

  test("the newest photo of each person counts; other files are left out", () async {
    final fake = await FakeHousehold.create();
    final me = fake.me.id!;
    await Attachment.db.insert(fake.session, [
      photo(me, "new", 3),
      photo(me, "old", 1),
      photo(fake.partner.id!, "ola", 2),
      photo(me, "note", 4).copyWith(ownerKind: AttachmentOwner.note),
    ]);

    final container = fake.container()..listen(memberPhotosProvider, (_, _) {});
    final photos = await container.read(memberPhotosProvider.future);

    expect(photos[me]?.storagePath, "new");
    expect(photos[fake.partner.id!]?.storagePath, "ola");
    expect(photos.length, 2);
  });

  test("a new photo is scaled down, replaces the old one and is there without the internet", () async {
    final fake = await FakeHousehold.create();
    final me = fake.me.id!;
    final household = await Household.db.findFirstRow(fake.session);
    // The household lives in the person's own space here, so the write needs no server.
    await Household.db.updateRow(fake.session, household!.copyWith(spaceUuid: fake.userId));
    await Attachment.db.insertRow(fake.session, photo(me, "old", 1));
    final client = Client("http://localhost:0/");
    addTearDown(client.close);
    final container = createContainer(
      overrides: [
        ...fake.overrides,
        serverpodClientProvider.overrideWithValue(client),
        patientClientProvider.overrideWithValue(client),
      ],
    )..listen(memberPhotosProvider, (_, _) {});

    expect(await container.read(memberPhotoWriterProvider.notifier).replace(me, await pngPhoto(1200, 600)), isTrue);

    final row = (await Attachment.db.find(fake.session)).single;
    expect((row.ownerId, row.ownerKind, row.uploadedAt), (me, AttachmentOwner.member, null));
    final bytes = await container.read(attachmentWriterProvider.notifier).load(row);
    expect(bytes, hasLength(row.sizeBytes));
  });

  test("removing the photo leaves the other person's, and returns it for undo", () async {
    final fake = await FakeHousehold.create();
    await Attachment.db.insert(fake.session, [photo(fake.me.id!, "mine", 1), photo(fake.partner.id!, "ola", 1)]);
    final writer = fake.container().read(memberPhotoWriterProvider.notifier);

    final removed = await writer.remove(fake.me.id!);

    expect(removed.map((row) => row.storagePath), ["mine"]);
    expect((await Attachment.db.find(fake.session)).map((row) => row.storagePath), ["ola"]);
  });

  test("a file that is not an image changes nothing", () async {
    final fake = await FakeHousehold.create();
    await Attachment.db.insertRow(fake.session, photo(fake.me.id!, "mine", 1));
    final writer = fake.container().read(memberPhotoWriterProvider.notifier);

    final text = PendingAttachment(fileName: "a.txt", mimeType: "image/jpeg", bytes: Uint8List(9));
    expect(await writer.replace(fake.me.id!, text), isFalse);

    expect(await Attachment.db.count(fake.session), 1);
  });

  test(
    "a photo that could not be downloaded shows up once sync gets through, with the avatar still on screen",
    () async {
      final fake = await FakeHousehold.create();
      final me = fake.me.id!;
      await Attachment.db.insertRow(fake.session, photo(me, "mine", 1));
      final writer = _FlakyWriter();
      final container = createContainer(
        overrides: [...fake.overrides, attachmentWriterProvider.overrideWith(() => writer)],
      )..listen(memberPhotosProvider, (_, _) {});
      await container.read(memberPhotosProvider.future);
      container.listen(memberPhotoProvider(me), (_, _) {});
      expect(await container.read(memberPhotoProvider(me).future), isNull);

      writer.reachable = true;
      container.read(syncStatusProvider.notifier).report(SyncStatus.synced);
      await container.pump();

      expect(await container.read(memberPhotoProvider(me).future), hasLength(1));
    },
  );

  testWidgets("a photo that could not be downloaded is asked for again after a while", (tester) async {
    final me = fixtureHouseholdState().me!.id!;
    final writer = _FlakyWriter();
    final container = createContainer(
      overrides: [
        memberPhotosProvider.overrideWith((ref) => Stream.value({me: photo(me, "mine", 1)}.lock)),
        attachmentWriterProvider.overrideWith(() => writer),
      ],
    )..listen(memberPhotosProvider, (_, _) {});
    await container.read(memberPhotosProvider.future);
    container.listen(memberPhotoProvider(me), (_, _) {});
    expect(await container.read(memberPhotoProvider(me).future), isNull);

    writer.reachable = true;
    await tester.pump(AttachmentConfig.photoRetryDelay);

    expect(await container.read(memberPhotoProvider(me).future), hasLength(1));
  });
}
