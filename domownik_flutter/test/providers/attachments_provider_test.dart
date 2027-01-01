import "dart:typed_data";

import "package:clock/clock.dart";
import "package:domownik/config/server_config.dart";
import "package:domownik/core/serverpod_client.dart";
import "package:domownik/providers/attachments_provider.dart";
import "package:domownik_client/domownik_client.dart";
import "package:flutter_test/flutter_test.dart";
import "package:hooks_riverpod/misc.dart" show Override;
import "package:shared_preferences/shared_preferences.dart";

import "../testing/create_container.dart";
import "../testing/eventually.dart";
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
    final overrides = [...fake.overrides, ..._on(client)];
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

  test("a whole photo has more time than an ordinary call", () {
    final client = Client("http://localhost:0/");
    addTearDown(client.close);
    final container = createContainer(overrides: [serverpodClientProvider.overrideWithValue(client)]);
    expect(container.read(patientClientProvider).connectionTimeout, ServerConfig.patientTimeout);
    expect(ServerConfig.patientTimeout, greaterThan(client.connectionTimeout * 2));
  });

  test("a photo of the other person shows up as soon as their phone has sent it", () async {
    final fake = await FakeHousehold.create();
    final storage = _Storage();
    final container = createContainer(
      overrides: [...fake.overrides, attachmentWriterProvider.overrideWith(() => storage)],
    );
    final note = const Uuid().v7obj();
    final row = await Attachment.db.insertRow(
      fake.session,
      Attachment(
        ownerKind: AttachmentOwner.note,
        ownerId: note,
        storagePath: "space/a.jpg",
        fileName: "a.jpg",
        mimeType: "image/jpeg",
        sizeBytes: 3,
        createdAt: clock.now().toUtc(),
      ),
    );
    final photo = attachmentPhotoProvider(note.uuid, row.id!);
    container
      ..listen(recordAttachmentsProvider(note.uuid), (_, _) {})
      ..listen(photo, (_, _) {});
    await container.read(recordAttachmentsProvider(note.uuid).future);
    expect(await container.read(photo.future), isNull);

    storage.files["space/a.jpg"] = Uint8List(3);
    await Attachment.db.updateRow(fake.session, row.copyWith(uploadedAt: clock.now().toUtc()));
    await eventually(() => expect(container.read(photo).value, hasLength(3)));
  });

  group("a new file", () {
    late FakeHousehold fake;
    late _Client client;
    late AttachmentWriter writer;

    setUp(() async {
      fake = await FakeHousehold.create();
      final household = (await Household.db.findFirstRow(fake.session))!;
      await Household.db.updateRow(fake.session, household.copyWith(spaceUuid: fake.userId));
      client = _Client();
      addTearDown(client.close);
      writer = createContainer(overrides: [...fake.overrides, ..._on(client)]).read(attachmentWriterProvider.notifier);
    });

    Future<Attachment> add({int bytes = 3}) async {
      final saved = await writer.add(
        kind: AttachmentOwner.member,
        ownerId: fake.me.id!,
        fileName: "ja.jpg",
        mimeType: "image/jpeg",
        bytes: Uint8List(bytes),
      );
      expect(saved, isTrue);
      return (await Attachment.db.find(fake.session)).single;
    }

    /// As the last change of the row on this phone says.
    var uploaded = false;
    setUp(() {
      uploaded = false;
      final watching = Attachment.db
          .watch(fake.session)
          .listen((rows) => uploaded = rows.any((row) => row.uploadedAt != null));
      addTearDown(watching.cancel);
    });
    Future<bool> isUploaded() async => (await Attachment.db.find(fake.session)).single.uploadedAt != null;

    test("a profile photo is on the server though the phone can't reach the storage", () async {
      client.attachment.online = true;
      final row = await add();
      await eventually(() => expect(uploaded, isTrue));
      expect(client.attachment.stored, {row.storagePath: 3});
      expect(client.attachment.described, 0, reason: "a small file needs no direct upload");
    });

    test("a storage that can't be reached doesn't hold up the files for good", () async {
      client.attachment
        ..online = true
        ..old = true;
      writer.directUploadTimeout = const Duration(milliseconds: 50);
      final row = await add();
      await writer.uploadPending();
      expect(await isUploaded(), isFalse);
      expect(client.attachment.described, 2, reason: "an older server is asked for a direct upload");

      client.attachment.old = false;
      await writer.uploadPending();
      expect(await isUploaded(), isTrue);
      expect(client.attachment.stored.keys, [row.storagePath]);
    });

    test("one saved while the server was out of reach goes once it answers", () async {
      final row = await add();
      await pumpEventQueue();
      expect(await isUploaded(), isFalse);

      client.attachment.online = true;
      await writer.uploadPending();
      expect(await isUploaded(), isTrue);
      expect(client.attachment.stored.keys, [row.storagePath]);
    });
  });
}

List<Override> _on(_Client client) => [
  serverpodClientProvider.overrideWithValue(client),
  patientClientProvider.overrideWithValue(client),
];

class _Attachments extends EndpointAttachment {
  _Attachments(super.caller);

  final asked = <String>[];
  final stored = <String, int>{};
  var described = 0;
  var online = false;

  /// A server that doesn't know `upload` yet.
  var old = false;

  @override
  Future<bool> upload(UuidValue space, String path, ByteData bytes) async {
    if (!online || old) throw Exception("offline");
    stored[path] = bytes.lengthInBytes;
    return true;
  }

  /// A storage at an address only the server can reach.
  @override
  Future<String> uploadDescription(UuidValue space, String path) async {
    if (!online) throw Exception("offline");
    described++;
    return '{"type":"binary","url":"http://127.0.0.1:9/garage"}';
  }

  @override
  Future<void> delete(UuidValue space, String path) async {
    asked.add(path);
    if (!online) throw Exception("offline");
  }
}

/// Downloads only what is there by now.
class _Storage extends AttachmentWriter {
  final files = <String, Uint8List>{};

  @override
  Future<Uint8List?> load(Attachment row) async => files[row.storagePath];
}

class _Client extends Client {
  _Client() : super("http://localhost:0/") {
    _attachment = _Attachments(this);
  }

  late final _Attachments _attachment;

  @override
  _Attachments get attachment => _attachment;
}
