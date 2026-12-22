import "package:domownik_server/src/generated/protocol.dart";
import "package:domownik_server/src/household/household_endpoint.dart";
import "package:serverpod/serverpod.dart";
import "package:serverpod_offline_sync_server/serverpod_offline_sync_server.dart";
import "package:test/test.dart";

import "test_tools/serverpod_test_tools.dart";

void main() {
  withServerpod("Given the household endpoint", (sessionBuilder, endpoints) {
    final founder = const Uuid().v4obj();
    final partner = const Uuid().v4obj();
    final stranger = const Uuid().v4obj();

    TestSessionBuilder as(UuidValue user) =>
        sessionBuilder.copyWith(authentication: AuthenticationOverride.authenticationInfo(user.uuid, {}));

    // The test tools build a plain Serverpod, so the generated one's sync setup has to be repeated here.
    setUpAll(() => sessionBuilder.build().serverpod.initializeOfflineSync(syncTables: syncTables));

    test("the founder creates a space, invites and the partner joins with the code", () async {
      final space = await endpoints.household.createSpace(as(founder));
      final code = await endpoints.household.createInvite(as(founder), space);
      expect(code, hasLength(6));

      final joined = await endpoints.household.joinWithCode(as(partner), code.toLowerCase());
      expect(joined, space);

      final members = await sessionBuilder.build().offlineSync.spaces.members(space);
      expect(members.keys, containsAll([founder, partner]));
    });

    test("a used code cannot be reused by someone else", () async {
      final space = await endpoints.household.createSpace(as(founder));
      final code = await endpoints.household.createInvite(as(founder), space);
      await endpoints.household.joinWithCode(as(partner), code);

      expect(
        () => endpoints.household.joinWithCode(as(stranger), code),
        throwsA(isA<HouseholdException>().having((e) => e.reason, "reason", HouseholdError.codeUsed)),
      );
    });

    test("joining again with the same code returns the same space", () async {
      final space = await endpoints.household.createSpace(as(founder));
      final code = await endpoints.household.createInvite(as(founder), space);
      await endpoints.household.joinWithCode(as(partner), code);

      expect(await endpoints.household.joinWithCode(as(partner), code), space);
    });

    /// Fills [space] with new people until it has [HouseholdEndpoint.maxMembers]; returns them.
    Future<List<UuidValue>> fill(UuidValue space) async {
      final joined = <UuidValue>[];
      final current = await sessionBuilder.build().offlineSync.spaces.members(space);
      for (var i = current.length; i < HouseholdEndpoint.maxMembers; i++) {
        final person = const Uuid().v4obj();
        await endpoints.household.joinWithCode(as(person), await endpoints.household.createInvite(as(founder), space));
        joined.add(person);
      }
      return joined;
    }

    test("a third person can join: the household is bigger than the two who settle", () async {
      final space = await endpoints.household.createSpace(as(founder));
      await endpoints.household.joinWithCode(as(partner), await endpoints.household.createInvite(as(founder), space));
      // Anyone in the household can invite, not only the founder.
      final code = await endpoints.household.createInvite(as(partner), space);

      expect(await endpoints.household.joinWithCode(as(stranger), code), space);
      final members = await sessionBuilder.build().offlineSync.spaces.members(space);
      expect(members.keys, containsAll([founder, partner, stranger]));
    });

    test("a full household turns away new invitations", () async {
      final space = await endpoints.household.createSpace(as(founder));
      await fill(space);

      await expectLater(
        () => endpoints.household.createInvite(as(founder), space),
        throwsA(isA<HouseholdException>().having((e) => e.reason, "reason", HouseholdError.householdFull)),
      );
    });

    test("a code made while there was room does not let anyone in once the household is full", () async {
      final space = await endpoints.household.createSpace(as(founder));
      // A code made early; it is still unspent when the household gets full.
      final early = await endpoints.household.createInvite(as(founder), space);
      await fill(space);

      await expectLater(
        () => endpoints.household.joinWithCode(as(stranger), early),
        throwsA(isA<HouseholdException>().having((e) => e.reason, "reason", HouseholdError.householdFull)),
      );
      final members = await sessionBuilder.build().offlineSync.spaces.members(space);
      expect(members.keys, isNot(contains(stranger)));
      expect(members, hasLength(HouseholdEndpoint.maxMembers));
    });

    test("only members can invite", () async {
      final space = await endpoints.household.createSpace(as(founder));
      expect(
        () => endpoints.household.createInvite(as(stranger), space),
        throwsA(isA<HouseholdException>().having((e) => e.reason, "reason", HouseholdError.notAMember)),
      );
    });

    test("leaving takes the person out, keeps the others, and their old code no longer lets them in", () async {
      final space = await endpoints.household.createSpace(as(founder));
      final used = await endpoints.household.createInvite(as(founder), space);
      await endpoints.household.joinWithCode(as(partner), used);
      final made = await endpoints.household.createInvite(as(partner), space);
      final others = await endpoints.household.createInvite(as(founder), space);

      await endpoints.household.leave(as(partner), space);
      // A retry after a lost answer.
      await endpoints.household.leave(as(partner), space);

      final members = await sessionBuilder.build().offlineSync.spaces.members(space);
      expect(members.keys, [founder]);
      for (final code in [used, made]) {
        await expectLater(
          () => endpoints.household.joinWithCode(as(partner), code),
          throwsA(isA<HouseholdException>().having((e) => e.reason, "reason", HouseholdError.invalidCode)),
        );
      }
      // A new invitation brings them back.
      expect(await endpoints.household.joinWithCode(as(partner), others), space);
    });

    test("someone outside the household cannot take anything from it by leaving", () async {
      final space = await endpoints.household.createSpace(as(founder));
      final code = await endpoints.household.createInvite(as(founder), space);

      await endpoints.household.leave(as(stranger), space);

      expect(await endpoints.household.joinWithCode(as(partner), code), space);
    });

    test("the last person leaving also removes the household's connections and codes", () async {
      final space = await endpoints.household.createSpace(as(founder));
      final session = sessionBuilder.build();
      final now = DateTime.now().toUtc();
      await HouseholdMailbox.db.insertRow(
        session,
        HouseholdMailbox(
          spaceUuid: space,
          code: space.uuid,
          ownerUserId: founder,
          trustedSenders: const [],
          createdAt: now,
        ),
      );
      await endpoints.household.createInvite(as(founder), space);

      await endpoints.household.leave(as(founder), space);

      expect(await session.offlineSync.spaces.members(space), isEmpty);
      expect(await HouseholdMailbox.db.count(session, where: (t) => t.spaceUuid.equals(space)), 0);
      expect(await HouseholdInvite.db.count(session, where: (t) => t.spaceUuid.equals(space)), 0);
    });

    test("an unknown code is rejected", () {
      expect(
        () => endpoints.household.joinWithCode(as(partner), "ZZZZZZ"),
        throwsA(isA<HouseholdException>().having((e) => e.reason, "reason", HouseholdError.invalidCode)),
      );
    });
  });
}
