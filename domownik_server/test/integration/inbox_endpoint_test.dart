import "package:domownik_server/src/generated/protocol.dart";
import "package:serverpod/serverpod.dart";
import "package:serverpod_offline_sync_server/serverpod_offline_sync_server.dart";
import "package:test/test.dart";

import "test_tools/serverpod_test_tools.dart";

void main() {
  withServerpod("Given the inbox endpoint", (sessionBuilder, endpoints) {
    final kowalscy = const Uuid().v4obj();
    final nowakowie = const Uuid().v4obj();

    TestSessionBuilder as(UuidValue user) =>
        sessionBuilder.copyWith(authentication: AuthenticationOverride.authenticationInfo(user.uuid, {}));

    setUpAll(() => sessionBuilder.build().serverpod.initializeOfflineSync(syncTables: syncTables));

    Future<String> codeOf(UuidValue space) async =>
        (await HouseholdMailbox.db.findFirstRow(sessionBuilder.build(), where: (t) => t.spaceUuid.equals(space)))!.code;

    test("a new household gets a short random address", () async {
      final space = await endpoints.household.createSpace(as(kowalscy));
      await endpoints.inbox.mailbox(as(kowalscy), space);
      expect(await codeOf(space), hasLength(5));
    });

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
}
