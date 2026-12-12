import "package:dart_jsonwebtoken/dart_jsonwebtoken.dart";
import "package:domownik_server/src/bank/bank_config.dart";
import "package:domownik_server/src/bank/bank_service.dart";
import "package:domownik_server/src/bank/enable_banking_api.dart";
import "package:domownik_server/src/generated/protocol.dart";
import "package:serverpod/serverpod.dart";
import "package:test/test.dart";

import "../testing/fake_enable_banking.dart";

BankTransactionData _data({int amount = 4599, DateTime? day, String currency = "PLN", String? reference = "r1"}) => (
  reference: reference,
  amount: amount,
  currency: currency,
  isDebit: true,
  booked: true,
  day: day ?? DateTime.utc(2026, 12, 5),
  counterparty: "Biedronka",
  counterpartyIban: null,
  description: null,
);

Expense _expense({required int amount, required DateTime day, UuidValue? payer, String currency = "PLN"}) => Expense(
  id: const Uuid().v7obj(),
  title: "Zakupy",
  amount: amount,
  currency: currency,
  category: ExpenseCategory.groceries,
  spentOn: day,
  payerId: payer,
  split: SplitKind.household,
  shareA: amount ~/ 2,
  shareB: amount - amount ~/ 2,
  createdAt: day,
);

BankAccount _account({String? ibanHash}) => BankAccount(
  connectionId: 1,
  accountUid: "uid-1",
  ibanHash: ibanHash,
  maskedNumber: "•• 2874",
  enabled: true,
  syncedFrom: DateTime.utc(2026, 11),
);

void main() {
  group("amounts", () {
    test("decimal strings become grosze without floating point", () {
      expect(parseMinorUnits("123.45"), 12345);
      expect(parseMinorUnits("0.5"), 50);
      expect(parseMinorUnits("-12"), -1200);
      expect(parseMinorUnits("1000.00"), 100000);
      expect(parseMinorUnits("0.07"), 7);
      expect(parseMinorUnits("19,99"), 1999);
      expect(parseMinorUnits("1e3"), isNull);
      expect(parseMinorUnits(""), isNull);
    });
  });

  group("transactions", () {
    test("an outgoing card payment is read with its counterparty and description", () {
      final data = parseTransaction(
        bankTx(reference: "E1", amount: "45.99", creditorIban: "pl61 1090 1014 0000 0712 1981 2874"),
      )!;
      expect(data.reference, "E1");
      expect(data.amount, 4599);
      expect(data.isDebit, isTrue);
      expect(data.booked, isTrue);
      expect(data.day, DateTime.utc(2026, 12, 5));
      expect(data.counterparty, "BIEDRONKA 1234 WROCLAW");
      expect(data.counterpartyIban, "PL61109010140000071219812874");
      expect(data.description, "Platnosc karta");
    });

    test("incoming money, pending payments and the sign without an indicator", () {
      expect(parseTransaction(bankTx(reference: "E2", amount: "100", indicator: "CRDT"))!.isDebit, isFalse);
      expect(parseTransaction(bankTx(reference: "E3", amount: "10", status: "PDNG"))!.booked, isFalse);
      final unsigned = parseTransaction(bankTx(reference: "E4", amount: "-15.00")..remove("credit_debit_indicator"))!;
      expect(unsigned.isDebit, isTrue);
      expect(unsigned.amount, 1500);
    });

    test("a transaction without an amount or date is skipped", () {
      expect(parseTransaction({"entry_reference": "x"}), isNull);
      expect(
        parseTransaction(
          bankTx(reference: "E5", amount: "1")
            ..remove("booking_date")
            ..remove("value_date"),
        ),
        isNull,
      );
    });
  });

  group("matching an expense", () {
    final payer = const Uuid().v7obj();

    test("same amount, payer and a day apart matches; the closest day wins", () {
      final far = _expense(amount: 4599, day: DateTime.utc(2026, 12, 2), payer: payer);
      final near = _expense(amount: 4599, day: DateTime.utc(2026, 12, 4), payer: payer);
      expect(matchExpense(_data(), payer, [far, near], {}), near.id);
    });

    test("another amount, another payer, too far or already matched does not match", () {
      final day = DateTime.utc(2026, 12, 5);
      expect(matchExpense(_data(), payer, [_expense(amount: 4600, day: day, payer: payer)], {}), isNull);
      expect(matchExpense(_data(), payer, [_expense(amount: 4599, day: day)], {}), isNull);
      expect(
        matchExpense(_data(), payer, [_expense(amount: 4599, day: DateTime.utc(2026, 12, 9), payer: payer)], {}),
        isNull,
      );
      final taken = _expense(amount: 4599, day: day, payer: payer);
      expect(matchExpense(_data(), payer, [taken], {taken.id!}), isNull);
    });

    test("a foreign payment matches the expense's original amount", () {
      final expense = _expense(amount: 4300, day: DateTime.utc(2026, 12, 5), payer: payer, currency: "EUR")
        ..originalAmount = 1000;
      expect(matchExpense(_data(amount: 1000, currency: "EUR"), payer, [expense], {}), expense.id);
    });
  });

  group("keys and labels", () {
    test("the key stays the same across reconnections of the same account number", () {
      final hash = ibanHash("PL61 1090 1014 0000 0712 1981 2874");
      final before = _account(ibanHash: hash);
      final after = _account(ibanHash: hash).copyWith(accountUid: "uid-2");
      expect(transactionKey(before, _data()), transactionKey(after, _data()));
      expect(transactionKey(before, _data()), isNot(transactionKey(before, _data(reference: "r2"))));
    });

    test("without a reference the payment's own details make the key", () {
      final account = _account();
      expect(
        transactionKey(account, _data(reference: null)),
        isNot(transactionKey(account, _data(reference: null, amount: 1))),
      );
    });

    test("account numbers are masked to the last four digits", () {
      expect(maskNumber("PL61 1090 1014 0000 0712 1981 2874"), "•• 2874");
      expect(maskNumber(null), "••");
    });
  });

  group("delivery", () {
    final payer = const Uuid().v7obj();
    final connection = BankConnection(
      spaceUuid: const Uuid().v4obj(),
      aspspName: "mBank",
      sessionId: "s",
      validUntil: DateTime.utc(2027),
      ownerUserId: const Uuid().v4obj(),
      createdAt: DateTime.utc(2026, 12),
    );
    const own = "PL61109010140000071219812874";
    final account = _account(ibanHash: ibanHash(own)).copyWith(payerId: payer);
    BankTransactionData read(Map<String, Object?> json) => parseTransaction(json)!;

    test("only booked outgoing payments to someone else are worth a look", () {
      final all = [
        read(bankTx(reference: "E1", amount: "45.99")),
        read(bankTx(reference: "E2", amount: "3000", indicator: "CRDT")),
        read(bankTx(reference: "E3", amount: "12", status: "PDNG")),
        read(bankTx(reference: "E4", amount: "500", creditorIban: "PL61 1090 1014 0000 0712 1981 2874")),
      ];
      expect(
        [
          for (final data in reviewable(all, {ibanHash(own)})) data.reference,
        ],
        ["E1"],
      );
    });

    test("new payments are pending, known ones skipped, matching ones saved with the expense", () {
      final receipt = _expense(amount: 12000, day: DateTime.utc(2026, 12, 4), payer: payer);
      final candidates = [
        read(bankTx(reference: "E1", amount: "45.99")),
        read(bankTx(reference: "E1", amount: "45.99")),
        read(bankTx(reference: "E5", amount: "120.00", creditor: "LIDL SP Z O O")),
        read(bankTx(reference: "E6", amount: "9.99")),
      ];
      final known = {transactionKey(account, candidates.last)};
      final taken = <UuidValue>{};
      final rows = planDelivery(
        connection: connection,
        account: account,
        candidates: candidates,
        known: known,
        expenses: [receipt],
        taken: taken,
        now: DateTime.utc(2026, 12, 6),
      );
      expect(rows, hasLength(2));
      final [card, matched] = rows;
      expect(card.status, InboxStatus.pending);
      expect(card.amount, 4599);
      expect(card.counterparty, "Biedronka");
      expect(card.category, ExpenseCategory.groceries);
      expect(card.accountLabel, "mBank •• 2874");
      expect(card.payerId, payer);
      expect(card.bookedOn, DateTime.utc(2026, 12, 5));
      expect(matched.status, InboxStatus.saved);
      expect(matched.counterparty, "Lidl");
      expect(matched.savedId, receipt.id);
      expect(taken, {receipt.id});
    });
  });

  group("connecting again", () {
    final ala = const Uuid().v4obj();
    final olek = const Uuid().v4obj();
    BankConnection connection(int id, UuidValue owner) => BankConnection(
      id: id,
      spaceUuid: const Uuid().v4obj(),
      aspspName: "mBank",
      sessionId: "s$id",
      validUntil: DateTime.utc(2027),
      ownerUserId: owner,
      createdAt: DateTime.utc(2026, 12),
    );
    BankAccount account(int connectionId, String? hash) =>
        _account(ibanHash: hash).copyWith(connectionId: connectionId);

    test("replaces only the connection that shares an account; the other person's stays", () {
      final alas = connection(1, ala);
      final oleks = connection(2, olek);
      final accounts = [account(1, "a1"), account(1, "a2"), account(2, "o1")];
      expect(replacedConnections([alas, oleks], accounts, newHashes: {"a2", "a3"}, userId: ala), [alas]);
      // Olek's first mBank consent replaces nothing of Ala's.
      expect(replacedConnections([alas], accounts, newHashes: {"o1"}, userId: olek), isEmpty);
    });

    test("without account numbers the same person's connection is replaced", () {
      final alas = connection(1, ala);
      final oleks = connection(2, olek);
      final accounts = [account(1, null), account(2, null)];
      expect(replacedConnections([alas, oleks], accounts, newHashes: {}, userId: olek), [oleks]);
    });
  });

  group("config", () {
    test("off without keys, a redirect URL or households", () {
      const key = "-----BEGIN PRIVATE KEY-----\nx\n-----END PRIVATE KEY-----";
      expect(
        BankConfig.parse(applicationId: null, privateKeyPem: key, redirectUrl: "https://x/cb", spaceIds: "a"),
        isNull,
      );
      expect(
        BankConfig.parse(applicationId: "id", privateKeyPem: key, redirectUrl: "https://x/cb", spaceIds: " "),
        isNull,
      );
      expect(
        BankConfig.parse(applicationId: "id", privateKeyPem: "x", redirectUrl: "https://x/cb", spaceIds: "a"),
        isNull,
      );
      final space = const Uuid().v4obj();
      final config = BankConfig.parse(
        applicationId: "id",
        privateKeyPem: key,
        redirectUrl: "https://x/bank/callback",
        spaceIds: "${space.uuid.toUpperCase()}, other",
      )!;
      expect(config.isAllowed(space), isTrue);
      expect(config.isAllowed(const Uuid().v4obj()), isFalse);
    });
  });

  group("API", () {
    late String key;
    setUpAll(() async => key = await testPrivateKey());

    test("tokens are RS256, carry the application id and the Enable Banking audience", () {
      final api = EnableBankingApi(testBankConfig(key), now: () => DateTime.utc(2026, 12, 11, 12));
      final token = api.token();
      final jwt = JWT.decode(token);
      final header = jwt.header! as Map<String, Object?>;
      final claims = jwt.payload as Map<String, Object?>;
      expect(header["alg"], "RS256");
      expect(header["kid"], "test-app");
      expect(claims["iss"], "enablebanking.com");
      expect(claims["aud"], "api.enablebanking.com");
      expect((claims["exp"]! as int) - (claims["iat"]! as int), 3600);
    });

    test("an expired consent is reported without the answer's text", () async {
      final fake = FakeEnableBanking()..transactionsStatus = 401;
      final api = EnableBankingApi(testBankConfig(key), transport: fake.send);
      await expectLater(
        api.transactions("acc-1", from: DateTime.utc(2026, 12)),
        throwsA(
          isA<BankApiException>()
              .having((e) => e.reason, "reason", BankError.consentExpired)
              .having((e) => "$e", "text", isNot(contains("Kowalski"))),
        ),
      );
    });

    test("the consent asks the bank to send the person back to the redirect URL", () async {
      final fake = FakeEnableBanking();
      final api = EnableBankingApi(testBankConfig(key), transport: fake.send);
      final url = await api.startAuth(aspspName: "mBank", state: "s", validUntil: DateTime.utc(2027, 3));
      expect(url.host, "tilisy.enablebanking.com");
      final body = fake.calls.single.body! as Map;
      expect(body["redirect_url"], "https://domownik.test/bank/callback");
      expect(body["aspsp"], {"name": "mBank", "country": "PL"});
      expect(body["psu_type"], "personal");
      expect(fake.calls.single.headers["authorization"], startsWith("Bearer "));
    });
  });
}
