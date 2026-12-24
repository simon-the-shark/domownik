import "package:clock/clock.dart";
import "package:domownik/core/serverpod_client.dart";
import "package:domownik/providers/attachments_provider.dart";
import "package:domownik_client/domownik_client.dart";
import "package:flutter_test/flutter_test.dart";
import "package:shared_preferences/shared_preferences.dart";

import "../testing/create_container.dart";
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

  test("files of deleted attachments go also after a restart and once the server answers", () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    final fake = await FakeHousehold.create();
    final household = (await Household.db.findFirstRow(fake.session))!;
    await Household.db.updateRow(fake.session, household.copyWith(spaceUuid: fake.userId));
    final client = _Client();
    addTearDown(client.close);
    final overrides = [...fake.overrides, serverpodClientProvider.overrideWithValue(client)];
    AttachmentWriter appStarted() => createContainer(overrides: overrides).read(attachmentWriterProvider.notifier);

    final owner = const Uuid().v7obj();
    final now = clock.now().toUtc();
    Attachment file(String name) => Attachment(
      ownerKind: AttachmentOwner.recipe,
      ownerId: owner,
      storagePath: "space/$name",
      fileName: name,
      mimeType: "image/jpeg",
      sizeBytes: 3,
      createdAt: now,
    );
    await Attachment.db.insert(fake.session, [file("a.jpg"), file("b.jpg")]);
    final writer = appStarted();
    final removed = await writer.deleteOwned(owner);
    await pumpEventQueue();
    await writer.restore(removed.firstWhere((row) => row.fileName == "b.jpg"));
    await writer.dropDeletedFiles();
    expect(client.attachment.asked, isEmpty, reason: "undo is still possible");

    await withClock(Clock.fixed(now.add(const Duration(hours: 1))), () async {
      await appStarted().dropDeletedFiles();
      expect(client.attachment.asked, ["space/a.jpg"]);
      client.attachment.online = true;
      await appStarted().dropDeletedFiles();
      await appStarted().dropDeletedFiles();
    });
    expect(client.attachment.asked, ["space/a.jpg", "space/a.jpg"], reason: "retried once, then done");
  });
}

class _Attachments extends EndpointAttachment {
  _Attachments(super.caller);

  final asked = <String>[];
  var online = false;

  @override
  Future<void> delete(UuidValue space, String path) async {
    asked.add(path);
    if (!online) throw Exception("offline");
  }
}

class _Client extends Client {
  _Client() : super("http://localhost:0/") {
    _attachment = _Attachments(this);
  }

  late final _Attachments _attachment;

  @override
  _Attachments get attachment => _attachment;
}
