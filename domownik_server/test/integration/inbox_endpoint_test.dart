import "package:domownik_server/src/generated/protocol.dart";
import "package:serverpod/serverpod.dart";
import "package:serverpod_offline_sync_server/serverpod_offline_sync_server.dart";
import "package:test/test.dart";

import "../testing/founding.dart";
import "test_tools/serverpod_test_tools.dart";

void main() {
  letAnyoneFound();

  withServerpod("Given the inbox endpoint", (sessionBuilder, endpoints) {
    final kowalscy = const Uuid().v4obj();
    final nowakowie = const Uuid().v4obj();

    TestSessionBuilder as(UuidValue user) =>
        sessionBuilder.copyWith(authentication: AuthenticationOverride.authenticationInfo(user.uuid, {}));

    setUpAll(() => sessionBuilder.build().serverpod.initializeOfflineSync(syncTables: syncTables));

    Future<String> codeOf(UuidValue space) async =>
        (await HouseholdMailbox.db.findFirstRow(sessionBuilder.build(), where: (t) => t.spaceUuid.equals(space)))!.code;

    test("a household picks its own address while nobody else has it", () async {
      final first = await endpoints.household.createSpace(as(kowalscy));
      final second = await endpoints.household.createSpace(as(nowakowie));

      await endpoints.inbox.setAlias(as(kowalscy), first, " Kowalscy ");
      expect(await codeOf(first), "kowalscy");
      // Setting the same one again is fine.
      await endpoints.inbox.setAlias(as(kowalscy), first, "kowalscy");

      await expectLater(
        endpoints.inbox.setAlias(as(nowakowie), second, "kowalscy"),
        throwsA(isA<MailboxAliasException>().having((e) => e.reason, "reason", MailboxAliasError.taken)),
      );
      await expectLater(
        endpoints.inbox.setAlias(as(nowakowie), second, "a+b"),
        throwsA(isA<MailboxAliasException>().having((e) => e.reason, "reason", MailboxAliasError.invalid)),
      );
      await expectLater(
        endpoints.inbox.setAlias(as(nowakowie), first, "nowakowie"),
        throwsA(isA<HouseholdException>()),
      );
    });
  });

  // Several transactions at once need real commits.
  withServerpod(
    "Given the inbox endpoint used by several phones at once",
    rollbackDatabase: RollbackDatabase.disabled,
    (sessionBuilder, endpoints) {
      TestSessionBuilder as(UuidValue user) =>
          sessionBuilder.copyWith(authentication: AuthenticationOverride.authenticationInfo(user.uuid, {}));

      setUpAll(() => sessionBuilder.build().serverpod.initializeOfflineSync(syncTables: syncTables));

      test("the household gets one mailbox", () async {
        final user = const Uuid().v4obj();
        final space = await endpoints.household.createSpace(as(user));

        await Future.wait([
          for (var i = 0; i < 5; i++) endpoints.inbox.setTrustedSenders(as(user), space, ["@pge.pl"]),
        ]);

        final session = sessionBuilder.build();
        expect(await HouseholdMailbox.db.count(session, where: (t) => t.spaceUuid.equals(space)), 1);
      });

      test("one address goes to one household, the others hear it is taken", () async {
        final users = [for (var i = 0; i < 5; i++) const Uuid().v4obj()];
        final spaces = [for (final user in users) await endpoints.household.createSpace(as(user))];
        for (final (index, space) in spaces.indexed) {
          await endpoints.inbox.setTrustedSenders(as(users[index]), space, const []);
        }
        final alias = "a${const Uuid().v4().substring(0, 8)}";

        final answers = await Future.wait([
          for (final (index, space) in spaces.indexed)
            endpoints.inbox
                .setAlias(as(users[index]), space, alias)
                .then<MailboxAliasError?>((_) => null, onError: (Object e) => (e as MailboxAliasException).reason),
        ]);

        expect(answers.where((reason) => reason == null), hasLength(1));
        expect(answers.nonNulls.toSet(), {MailboxAliasError.taken});
      });
    },
  );
}
