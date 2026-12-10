import "package:domownik_server/src/generated/protocol.dart";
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

    test("a third person is turned away with a full-household error", () async {
      final space = await endpoints.household.createSpace(as(founder));
      await endpoints.household.joinWithCode(as(partner), await endpoints.household.createInvite(as(founder), space));

      await expectLater(
        () => endpoints.household.createInvite(as(founder), space),
        throwsA(isA<HouseholdException>().having((e) => e.reason, "reason", HouseholdError.householdFull)),
      );
    });

    test("a code made while there was room does not let a third person in", () async {
      final space = await endpoints.household.createSpace(as(founder));
      // Two codes before the partner joins; the second one is still unspent when the household gets full.
      final first = await endpoints.household.createInvite(as(founder), space);
      final second = await endpoints.household.createInvite(as(founder), space);
      await endpoints.household.joinWithCode(as(partner), first);

      await expectLater(
        () => endpoints.household.joinWithCode(as(stranger), second),
        throwsA(isA<HouseholdException>().having((e) => e.reason, "reason", HouseholdError.householdFull)),
      );
      final members = await sessionBuilder.build().offlineSync.spaces.members(space);
      expect(members.keys, containsAll([founder, partner]));
      expect(members, hasLength(2));
    });

    test("only members can invite", () async {
      final space = await endpoints.household.createSpace(as(founder));
      expect(
        () => endpoints.household.createInvite(as(stranger), space),
        throwsA(isA<HouseholdException>().having((e) => e.reason, "reason", HouseholdError.notAMember)),
      );
    });

    test("an unknown code is rejected", () {
      expect(
        () => endpoints.household.joinWithCode(as(partner), "ZZZZZZ"),
        throwsA(isA<HouseholdException>().having((e) => e.reason, "reason", HouseholdError.invalidCode)),
      );
    });
  });
}
