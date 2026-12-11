import "package:domownik_server/src/bank/bank_endpoint.dart";
import "package:domownik_server/src/bank/bank_service.dart";
import "package:domownik_server/src/bank/enable_banking_api.dart";
import "package:domownik_server/src/generated/protocol.dart";
import "package:serverpod/serverpod.dart";
import "package:serverpod_offline_sync_server/serverpod_offline_sync_server.dart";
import "package:test/test.dart";

import "../testing/fake_enable_banking.dart";
import "test_tools/serverpod_test_tools.dart";

// The test tools' database is not an offline-sync one, so writing payments into the household (synced rows) is
// covered by the unit tests of planDelivery; these cover the endpoint, the consent and the server-only rows.
void main() {
  withServerpod("Given the bank endpoint", (sessionBuilder, endpoints) {
    final founder = const Uuid().v4obj();
    final stranger = const Uuid().v4obj();
    late String key;

    TestSessionBuilder as(UuidValue user) =>
        sessionBuilder.copyWith(authentication: AuthenticationOverride.authenticationInfo(user.uuid, {}));

    setUpAll(() async {
      sessionBuilder.build().serverpod.initializeOfflineSync(syncTables: syncTables);
      key = await testPrivateKey();
    });
    tearDown(() => BankEndpoint.serviceOverride = null);

    /// A household; bank sync is offered to it when [allowed].
    Future<(UuidValue, FakeEnableBanking, BankService)> household({bool allowed = true}) async {
      final space = await endpoints.household.createSpace(as(founder));
      final fake = FakeEnableBanking();
      final config = testBankConfig(key, spaces: {if (allowed) space.uuid});
      final service = BankService(config, api: EnableBankingApi(config, transport: fake.send));
      BankEndpoint.serviceOverride = (_) => service;
      return (space, fake, service);
    }

    /// A connection as finishing the consent leaves it.
    Future<(BankConnection, BankAccount)> connected(UuidValue space) async {
      final session = sessionBuilder.build();
      final connection = await BankConnection.db.insertRow(
        session,
        BankConnection(
          spaceUuid: space,
          aspspName: "mBank",
          sessionId: "session-1",
          validUntil: DateTime.now().toUtc().add(const Duration(days: 90)),
          ownerUserId: founder,
          createdAt: DateTime.now().toUtc(),
        ),
      );
      final account = await BankAccount.db.insertRow(
        session,
        BankAccount(
          connectionId: connection.id!,
          accountUid: "acc-1",
          ibanHash: ibanHash("PL61109010140000071219812874"),
          maskedNumber: "•• 2874",
          payerId: const Uuid().v7obj(),
          enabled: true,
          syncedFrom: DateTime.utc(2026, 11),
        ),
      );
      return (connection, account);
    }

    test("a household not on the test list does not see bank sync", () async {
      final (space, _, _) = await household(allowed: false);
      expect((await endpoints.bank.status(as(founder), space)).available, isFalse);
      await expectLater(
        endpoints.bank.connect(as(founder), space, "mBank"),
        throwsA(isA<BankException>().having((e) => e.reason, "reason", BankError.notAvailable)),
      );
    });

    test("without Enable Banking keys the feature is off", () async {
      final space = await endpoints.household.createSpace(as(founder));
      expect((await endpoints.bank.status(as(founder), space)).available, isFalse);
    });

    test("only members reach the household's banks", () async {
      final (space, _, _) = await household();
      await expectLater(
        endpoints.bank.status(as(stranger), space),
        throwsA(isA<BankException>().having((e) => e.reason, "reason", BankError.notMember)),
      );
    });

    test("connecting lists the banks and sends the person to the bank with a single-use state", () async {
      final (space, fake, service) = await household();
      expect([for (final bank in await endpoints.bank.banks(as(founder), space)) bank.name], ["mBank", "PKO BP"]);

      final url = await endpoints.bank.connect(as(founder), space, "mBank");
      expect(Uri.parse(url).host, "tilisy.enablebanking.com");
      final auth = fake.calls.lastWhere((c) => c.url.path == "/auth").body! as Map;
      // mBank allows 180 days of consent.
      final validUntil = DateTime.parse((auth["access"]! as Map)["valid_until"] as String);
      expect(validUntil.difference(DateTime.now()).inDays, 179);
      final state = auth["state"] as String;
      expect(state.length, greaterThanOrEqualTo(40));
      final pending = await BankAuthState.db.findFirstRow(sessionBuilder.build(), where: (t) => t.state.equals(state));
      expect(pending?.spaceUuid, space);
      expect(pending?.userId, founder);

      await expectLater(
        service.finishConnection(sessionBuilder.build(), "forged", "code-1"),
        throwsA(isA<BankApiException>().having((e) => e.reason, "reason", BankError.authFailed)),
      );
      // A wrong code fails at Enable Banking, and the state is gone after one try.
      fake.sessionStatus = 422;
      await expectLater(
        service.finishConnection(sessionBuilder.build(), state, "bad"),
        throwsA(isA<BankApiException>()),
      );
      await expectLater(
        service.finishConnection(sessionBuilder.build(), state, "code-1"),
        throwsA(isA<BankApiException>().having((e) => e.reason, "reason", BankError.authFailed)),
      );
    });

    test("an expired state is refused", () async {
      final (space, _, service) = await household();
      await BankAuthState.db.insertRow(
        sessionBuilder.build(),
        BankAuthState(
          state: "old",
          spaceUuid: space,
          userId: founder,
          aspspName: "mBank",
          expiresAt: DateTime.now().toUtc().subtract(const Duration(minutes: 1)),
        ),
      );
      await expectLater(
        service.finishConnection(sessionBuilder.build(), "old", "code-1"),
        throwsA(isA<BankApiException>().having((e) => e.reason, "reason", BankError.authFailed)),
      );
    });

    test("the status lists connections and accounts, without account numbers", () async {
      final (space, _, _) = await household();
      final (connection, account) = await connected(space);
      final status = await endpoints.bank.status(as(founder), space);
      expect(status.available, isTrue);
      final info = status.connections.single;
      expect(info.id, connection.id);
      expect(info.bankName, "mBank");
      expect(info.accounts.single.label, "mBank •• 2874");
      expect(info.accounts.single.payerId, account.payerId);
      expect(status.toJson().toString(), isNot(contains("1981")));
    });

    test("an expired consent shows in the status and stops the reads", () async {
      final (space, fake, _) = await household();
      final (connection, _) = await connected(space);
      fake.transactionsStatus = 401;
      final status = await endpoints.bank.syncNow(as(founder), space);
      expect(status.connections.single.error, BankError.consentExpired);

      expect((await BankConnection.db.findById(sessionBuilder.build(), connection.id!))?.lastError, "consentExpired");
    });

    test("the payer can be changed and disconnecting withdraws the consent", () async {
      final (space, fake, _) = await household();
      final (connection, account) = await connected(space);

      final joint = await endpoints.bank.setAccount(as(founder), space, account.id!, null, false);
      expect(joint.connections.single.accounts.single.payerId, isNull);
      expect(joint.connections.single.accounts.single.enabled, isFalse);

      // Another household cannot touch it.
      final (other, _, _) = await household();
      await expectLater(
        endpoints.bank.disconnect(as(founder), other, connection.id!),
        throwsA(isA<BankException>().having((e) => e.reason, "reason", BankError.notConnected)),
      );

      BankEndpoint.serviceOverride = (_) => BankService(
        testBankConfig(key, spaces: {space.uuid}),
        api: EnableBankingApi(testBankConfig(key), transport: fake.send),
      );
      final after = await endpoints.bank.disconnect(as(founder), space, connection.id!);
      expect(after.connections, isEmpty);
      expect(fake.calls.where((c) => c.method == "DELETE" && c.url.path == "/sessions/session-1"), hasLength(1));
      expect(await BankAccount.db.count(sessionBuilder.build(), where: (t) => t.connectionId.equals(connection.id)), 0);
    });
  });
}
