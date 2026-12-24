import "package:domownik_server/src/generated/protocol.dart";
import "package:domownik_server/src/household/departed_members.dart";
import "package:domownik_server/src/household/founding_policy.dart";
import "package:domownik_server/src/household/household_endpoint.dart";
import "package:serverpod/serverpod.dart";
import "package:serverpod_offline_sync_server/serverpod_offline_sync_server.dart";
import "package:test/test.dart";

import "test_tools/serverpod_test_tools.dart";

void main() {
  // As in production: the sync engine around the database, and real commits (it reads its own from other transactions).
  // Every test makes its own household, so nothing has to be rolled back.
  withServerpod(
    "Given the household endpoint",
    rollbackDatabase: RollbackDatabase.disabled,
    databaseInterceptor: offlineSyncDatabaseInterceptor,
    (sessionBuilder, endpoints) {
      final founder = const Uuid().v4obj();
      final partner = const Uuid().v4obj();
      final stranger = const Uuid().v4obj();

      TestSessionBuilder as(UuidValue user) =>
          sessionBuilder.copyWith(authentication: AuthenticationOverride.authenticationInfo(user.uuid, {}));

      // The test tools build a plain Serverpod, so the generated one's sync setup has to be repeated here.
      setUpAll(() => sessionBuilder.build().serverpod.initializeOfflineSync(syncTables: syncTables));
      setUp(() => HouseholdEndpoint.founding = FoundingPolicy.everyone);
      tearDown(() => HouseholdEndpoint.founding = const FoundingPolicy({}));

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
          await endpoints.household.joinWithCode(
            as(person),
            await endpoints.household.createInvite(as(founder), space),
          );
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

      /// Writes the household and its [people] into [space], as their phones do.
      Future<void> seed(UuidValue space, Map<UuidValue, MemberSlot> people) {
        final session = sessionBuilder.build();
        final now = DateTime.now().toUtc();
        return session.db.transactionForUser(people.keys.first, (transaction) async {
          await Household.db.insertRow(
            session,
            Household(name: "Dom", createdAt: now, spaceUuid: space),
            transaction: transaction,
          );
          await Member.db.insert(session, [
            for (final MapEntry(key: user, value: slot) in people.entries)
              Member(userId: user, name: slot.name, slot: slot, joinedAt: now),
          ], transaction: transaction);
        }, spaceId: space);
      }

      /// Who is marked as gone in [space], by user id.
      Future<Map<UuidValue, bool>> gone(UuidValue space) async => {
        for (final member in await Member.db.find(sessionBuilder.build(), where: (t) => t.spaceEquals(space)))
          member.userId: member.leftAt != null,
      };

      Future<int> revision(UuidValue space) async {
        final row = await OfflineSyncSpace.db.findFirstRow(
          sessionBuilder.build(),
          where: (t) => t.uuidSpaceId.equals(space),
        );
        return row!.syncRevision;
      }

      test("leaving marks the person as gone for the others, and only in that household", () async {
        final space = await endpoints.household.createSpace(as(founder));
        await endpoints.household.joinWithCode(as(partner), await endpoints.household.createInvite(as(founder), space));
        await seed(space, {founder: MemberSlot.a, partner: MemberSlot.b});
        // The founder is in another household as well, where someone else lives.
        final other = await endpoints.household.createSpace(as(partner));
        await endpoints.household.joinWithCode(as(founder), await endpoints.household.createInvite(as(partner), other));
        await seed(other, {partner: MemberSlot.a, founder: MemberSlot.b});
        final before = await revision(space);

        await endpoints.household.leave(as(partner), space);

        expect(await gone(space), {founder: false, partner: true});
        expect(await gone(other), {partner: false, founder: false});
        expect(await revision(space), greaterThan(before), reason: "the phones get the change on sync");
      });

      test("the server marks people who left before leftAt existed when it starts", () async {
        final space = await endpoints.household.createSpace(as(founder));
        await endpoints.household.joinWithCode(as(partner), await endpoints.household.createInvite(as(founder), space));
        await seed(space, {founder: MemberSlot.a, partner: MemberSlot.b});
        // What leaving did in the version without leftAt.
        await sessionBuilder.build().offlineSync.spaces.revoke(space: space, user: partner);
        expect(await gone(space), {founder: false, partner: false});
        final before = await revision(space);

        await markAllDeparted(sessionBuilder.build());

        expect(await gone(space), {founder: false, partner: true});
        final after = await revision(space);
        expect(after, greaterThan(before));
        // The next starts have nothing to do.
        await markAllDeparted(sessionBuilder.build());
        expect(await revision(space), after);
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

      test("the last person leaving takes everything the household had with them", () async {
        final space = await endpoints.household.createSpace(as(founder));
        await seed(space, {founder: MemberSlot.a});
        final session = sessionBuilder.build();
        expect(await Member.db.count(session, where: (t) => t.spaceEquals(space)), 1);

        await endpoints.household.leave(as(founder), space);

        expect(await Household.db.count(session, where: (t) => t.spaceUuid.equals(space)), 0);
        expect(await OfflineSyncSpace.db.count(session, where: (t) => t.uuidSpaceId.equals(space)), 0);
        // A retry after a lost answer.
        await endpoints.household.leave(as(founder), space);
      });

      Matcher refused(HouseholdError reason) =>
          throwsA(isA<HouseholdException>().having((e) => e.reason, "reason", reason));

      test("taking people out: the founder anyone, B everyone but the founder, others nobody", () async {
        final child = const Uuid().v4obj();
        final lodger = const Uuid().v4obj();
        final space = await endpoints.household.createSpace(as(founder));
        for (final person in [partner, child, lodger]) {
          await endpoints.household.joinWithCode(
            as(person),
            await endpoints.household.createInvite(as(founder), space),
          );
        }
        await seed(space, {
          founder: MemberSlot.a,
          partner: MemberSlot.b,
          child: MemberSlot.other,
          lodger: MemberSlot.other,
        });

        await expectLater(endpoints.household.removeMember(as(stranger), space, child), refused(.notAMember));
        await expectLater(endpoints.household.removeMember(as(child), space, lodger), refused(.notAllowed));
        await expectLater(endpoints.household.removeMember(as(partner), space, founder), refused(.notAllowed));
        await expectLater(endpoints.household.removeMember(as(founder), space, founder), refused(.notAllowed));
        expect((await gone(space)).values, everyElement(isFalse));

        await endpoints.household.removeMember(as(partner), space, lodger);
        await endpoints.household.removeMember(as(founder), space, partner);
        // A retry after a lost answer.
        await endpoints.household.removeMember(as(founder), space, partner);

        expect(await gone(space), {founder: false, partner: true, child: false, lodger: true});
        expect(
          (await sessionBuilder.build().offlineSync.spaces.members(space)).keys,
          unorderedEquals([founder, child]),
        );
        await expectLater(endpoints.household.createInvite(as(partner), space), refused(.notAMember));
      });

      test("on a server that is taken a stranger can't start a household, only join one", () async {
        final space = await endpoints.household.createSpace(as(founder));
        final code = await endpoints.household.createInvite(as(founder), space);
        HouseholdEndpoint.founding = FoundingPolicy.parse(null);

        await expectLater(endpoints.household.createSpace(as(const Uuid().v4obj())), refused(.foundingClosed));
        final guest = const Uuid().v4obj();
        expect(await endpoints.household.joinWithCode(as(guest), code), space);
      });

      test("a founder whose first answer got lost gets the same empty space again", () async {
        final person = const Uuid().v4obj();
        final space = await endpoints.household.createSpace(as(person));
        HouseholdEndpoint.founding = FoundingPolicy.parse(null);

        expect(await endpoints.household.createSpace(as(person)), space);

        await seed(space, {person: MemberSlot.a});
        await expectLater(endpoints.household.createSpace(as(person)), refused(.foundingClosed));
      });

      test("the personal space is no household: an account alone reaches nothing the server pays for", () async {
        final person = const Uuid().v4obj();
        await expectLater(endpoints.household.createInvite(as(person), person), refused(.notAMember));
      });

      test("one code used by many people at once lets one in", () async {
        final space = await endpoints.household.createSpace(as(founder));
        final code = await endpoints.household.createInvite(as(founder), space);

        final answers = await Future.wait([
          for (var i = 0; i < 6; i++)
            endpoints.household
                .joinWithCode(as(const Uuid().v4obj()), code)
                .then<HouseholdError?>((_) => null, onError: (Object e) => (e as HouseholdException).reason),
        ]);

        expect(answers.where((reason) => reason == null), hasLength(1));
        expect(answers.nonNulls.toSet(), {HouseholdError.codeUsed});
        expect(await sessionBuilder.build().offlineSync.spaces.members(space), hasLength(2));
      });

      test("many codes used at once don't let in more people than fit", () async {
        final space = await endpoints.household.createSpace(as(founder));
        final codes = [
          for (var i = 0; i < HouseholdEndpoint.maxMembers + 2; i++)
            await endpoints.household.createInvite(as(founder), space),
        ];

        await Future.wait([
          for (final code in codes)
            endpoints.household
                .joinWithCode(as(const Uuid().v4obj()), code)
                .then<void>((_) {}, onError: (Object e) => expect(e, isA<HouseholdException>())),
        ]);

        final members = await sessionBuilder.build().offlineSync.spaces.members(space);
        expect(members, hasLength(HouseholdEndpoint.maxMembers));
      });

      test("after too many wrong codes in a day even the right one is refused, the same way", () async {
        final space = await endpoints.household.createSpace(as(founder));
        final code = await endpoints.household.createInvite(as(founder), space);
        final guesser = const Uuid().v4obj();
        Matcher invalid() =>
            throwsA(isA<HouseholdException>().having((e) => e.reason, "reason", HouseholdError.invalidCode));

        for (var i = 0; i < HouseholdEndpoint.maxWrongCodes; i++) {
          await expectLater(endpoints.household.joinWithCode(as(guesser), "WRONG$i"), invalid());
        }
        await expectLater(endpoints.household.joinWithCode(as(guesser), code), invalid());

        expect(await endpoints.household.joinWithCode(as(partner), code), space, reason: "others are not held back");
      });

      test("an unknown code is rejected", () {
        expect(
          () => endpoints.household.joinWithCode(as(partner), "ZZZZZZ"),
          throwsA(isA<HouseholdException>().having((e) => e.reason, "reason", HouseholdError.invalidCode)),
        );
      });
    },
  );
}
