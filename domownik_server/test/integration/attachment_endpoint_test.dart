import "dart:typed_data";

import "package:domownik_server/src/attachments/attachment_endpoint.dart";
import "package:domownik_server/src/generated/protocol.dart";
import "package:serverpod/serverpod.dart";
import "package:serverpod_offline_sync_server/serverpod_offline_sync_server.dart";
import "package:test/test.dart";

import "../testing/founding.dart";
import "test_tools/serverpod_test_tools.dart";

void main() {
  letAnyoneFound();

  withServerpod(
    "Given the attachment endpoint",
    rollbackDatabase: RollbackDatabase.disabled,
    databaseInterceptor: offlineSyncDatabaseInterceptor,
    (sessionBuilder, endpoints) {
      final founder = const Uuid().v4obj();
      final partner = const Uuid().v4obj();
      final stranger = const Uuid().v4obj();
      late UuidValue space;

      TestSessionBuilder as(UuidValue user) =>
          sessionBuilder.copyWith(authentication: AuthenticationOverride.authenticationInfo(user.uuid, {}));

      setUpAll(() async {
        sessionBuilder.build().serverpod.initializeOfflineSync(syncTables: syncTables);
        space = await endpoints.household.createSpace(as(founder));
        await endpoints.household.joinWithCode(as(partner), await endpoints.household.createInvite(as(founder), space));
      });

      String newPath() => "attachments/${space.uuid}/${const Uuid().v7()}.jpg";
      Matcher refused(AttachmentError reason) =>
          throwsA(isA<AttachmentException>().having((e) => e.reason, "reason", reason));

      test("a photo sent by one person is there for the other, until it is deleted", () async {
        final path = newPath();
        final photo = Uint8List.fromList([1, 2, 3]);
        expect(await endpoints.attachment.upload(as(founder), space, path, ByteData.sublistView(photo)), isTrue);
        // Sent again, because the answer was lost.
        expect(await endpoints.attachment.upload(as(founder), space, path, ByteData.sublistView(photo)), isTrue);

        expect(Uint8List.sublistView(await endpoints.attachment.download(as(partner), space, path)), photo);

        await endpoints.attachment.delete(as(partner), space, path);
        await expectLater(endpoints.attachment.download(as(founder), space, path), refused(AttachmentError.notFound));
      });

      test("someone outside the household can neither send nor read", () async {
        final path = newPath();
        await endpoints.attachment.upload(as(founder), space, path, ByteData(3));

        await expectLater(
          endpoints.attachment.upload(as(stranger), space, path, ByteData(4)),
          refused(AttachmentError.notMember),
        );
        await expectLater(endpoints.attachment.download(as(stranger), space, path), refused(AttachmentError.notMember));
      });

      test("a file elsewhere, too large or empty is not taken", () async {
        await expectLater(
          endpoints.attachment.upload(as(founder), space, "attachments/${stranger.uuid}/a.jpg", ByteData(3)),
          refused(AttachmentError.notFound),
        );
        final tooLarge = ByteData(AttachmentEndpoint.maxCallBytes + 1);
        expect(await endpoints.attachment.upload(as(founder), space, newPath(), tooLarge), isFalse);
        expect(await endpoints.attachment.upload(as(founder), space, newPath(), ByteData(0)), isFalse);
      });
    },
  );
}
