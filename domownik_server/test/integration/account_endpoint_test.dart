import "dart:convert";
import "dart:typed_data";

import "package:domownik_server/src/attachments/attachment_storage.dart";
import "package:domownik_server/src/generated/protocol.dart";
import "package:domownik_server/src/household/founding_policy.dart";
import "package:domownik_server/src/household/household_endpoint.dart";
import "package:serverpod/serverpod.dart";
import "package:serverpod_auth_idp_server/core.dart";
import "package:serverpod_offline_sync_server/serverpod_offline_sync_server.dart";
import "package:test/test.dart";

import "test_tools/serverpod_test_tools.dart";

void main() {
  withServerpod(
    "Given an account",
    rollbackDatabase: RollbackDatabase.disabled,
    databaseInterceptor: offlineSyncDatabaseInterceptor,
    (sessionBuilder, endpoints) {
      TestSessionBuilder as(UuidValue user) =>
          sessionBuilder.copyWith(authentication: AuthenticationOverride.authenticationInfo(user.uuid, {}));

      setUpAll(() {
        final pod = sessionBuilder.build().serverpod
          ..initializeOfflineSync(syncTables: syncTables)
          ..addCloudStorage(DatabaseCloudStorage(attachmentStorageId));
        pod.initializeAuthServices(tokenManagerBuilders: [JwtConfigFromPasswords()]);
        HouseholdEndpoint.founding = FoundingPolicy.everyone;
      });
      tearDownAll(() => HouseholdEndpoint.founding = const FoundingPolicy({}));

      /// A new account with a Google sign-in, as after signing in.
      Future<UuidValue> signUp() async {
        final session = sessionBuilder.build();
        final user = await AuthServices.instance.authUsers.create(session);
        await GoogleAccount.db.insertRow(
          session,
          GoogleAccount(userIdentifier: user.id.uuid, email: "${user.id.uuid}@example.com", authUserId: user.id),
        );
        return user.id;
      }

      Future<Member> join(UuidValue space, UuidValue user, MemberSlot slot, {String? googleEmail}) =>
          sessionBuilder.build().db.transactionForUser(
            user,
            spaceId: space,
            (transaction) => Member.db.insertRow(
              sessionBuilder.build(),
              Member(
                userId: user,
                name: slot.name,
                slot: slot,
                joinedAt: DateTime.now().toUtc(),
                googleEmail: googleEmail,
              ),
              transaction: transaction,
            ),
          );

      Future<void> addHousehold(UuidValue space, UuidValue user, {String? calendar, UuidValue? owner}) =>
          sessionBuilder.build().db.transactionForUser(
            user,
            spaceId: space,
            (transaction) => Household.db.insertRow(
              sessionBuilder.build(),
              Household(
                name: "Dom",
                createdAt: DateTime.now().toUtc(),
                spaceUuid: space,
                googleCalendarId: calendar,
                googleCalendarOwnerId: owner,
              ),
              transaction: transaction,
            ),
          );

      /// A file with its row, as the phone of [user] leaves it.
      Future<String> attach(UuidValue space, UuidValue user, AttachmentOwner kind, UuidValue ownerId) async {
        final path = "attachments/${space.uuid}/${const Uuid().v4()}.jpg";
        expect(await endpoints.attachment.upload(as(user), space, path, _bytes("photo")), isTrue);
        await sessionBuilder.build().db.transactionForUser(
          user,
          spaceId: space,
          (transaction) => Attachment.db.insertRow(
            sessionBuilder.build(),
            Attachment(
              ownerKind: kind,
              ownerId: ownerId,
              storagePath: path,
              fileName: "photo.jpg",
              mimeType: "image/jpeg",
              sizeBytes: 5,
              uploadedAt: DateTime.now().toUtc(),
              createdAt: DateTime.now().toUtc(),
            ),
            transaction: transaction,
          ),
        );
        return path;
      }

      Future<bool> stored(String path) =>
          sessionBuilder.build().storage.fileExists(storageId: attachmentStorageId, path: path);

      test("deleting it leaves the shared household to the others, without the photo and the Google address", () async {
        final (anna, jan) = (await signUp(), await signUp());
        final space = await endpoints.household.createSpace(as(anna));
        await endpoints.household.joinWithCode(as(jan), await endpoints.household.createInvite(as(anna), space));
        await addHousehold(space, anna);
        await join(space, anna, MemberSlot.a);
        final member = await join(space, jan, MemberSlot.b, googleEmail: "jan@example.com");
        final photo = await attach(space, jan, AttachmentOwner.member, member.id!);
        final receipt = await attach(space, jan, AttachmentOwner.expense, const Uuid().v4obj());

        await endpoints.account.delete(as(jan));

        final session = sessionBuilder.build();
        final left = (await Member.db.findById(session, member.id!))!;
        expect((left.name, left.leftAt != null, left.googleEmail), (member.name, true, null));
        expect(await stored(photo), isFalse);
        expect(await stored(receipt), isTrue);
        expect((await session.offlineSync.spaces.members(space)).keys, [anna]);
        expect(await AuthUser.db.findById(session, jan), isNull);
        expect(await GoogleAccount.db.count(session, where: (t) => t.authUserId.equals(jan)), 0);
        expect(await AuthUser.db.findById(session, anna), isNotNull);
      });

      test("the address stays until the phone with the shared calendar stops sharing it", () async {
        final (anna, jan) = (await signUp(), await signUp());
        final space = await endpoints.household.createSpace(as(anna));
        await endpoints.household.joinWithCode(as(jan), await endpoints.household.createInvite(as(anna), space));
        final owner = await join(space, anna, MemberSlot.a, googleEmail: "anna@example.com");
        final member = await join(space, jan, MemberSlot.b, googleEmail: "jan@example.com");
        await addHousehold(space, anna, calendar: "dom@group", owner: owner.id);

        await endpoints.account.delete(as(jan));

        final session = sessionBuilder.build();
        expect((await Member.db.findById(session, member.id!))!.googleEmail, "jan@example.com");
        await endpoints.account.delete(as(anna));
      });

      test("deleting the last person's account deletes the household and its files", () async {
        final anna = await signUp();
        final space = await endpoints.household.createSpace(as(anna));
        await addHousehold(space, anna);
        final member = await join(space, anna, MemberSlot.a);
        final receipt = await attach(space, anna, AttachmentOwner.expense, const Uuid().v4obj());

        await endpoints.account.delete(as(anna));

        final session = sessionBuilder.build();
        expect(await Member.db.findById(session, member.id!), isNull);
        expect(await OfflineSyncSpace.db.count(session, where: (t) => t.uuidSpaceId.inSet({space, anna})), 0);
        expect(await stored(receipt), isFalse);
        expect(await AuthUser.db.findById(session, anna), isNull);
      });

      test("only the listed Google accounts may found a household", () async {
        final (anna, stranger) = (await signUp(), await signUp());
        HouseholdEndpoint.founding = FoundingPolicy.parse(" ${anna.uuid.toUpperCase()}@Example.com ,other@example.com");
        addTearDown(() => HouseholdEndpoint.founding = FoundingPolicy.everyone);

        await endpoints.household.createSpace(as(anna));
        await expectLater(
          endpoints.household.createSpace(as(stranger)),
          throwsA(isA<HouseholdException>().having((e) => e.reason, "reason", HouseholdError.foundingClosed)),
        );
      });
    },
  );
}

ByteData _bytes(String text) => ByteData.sublistView(Uint8List.fromList(utf8.encode(text)));
