import "dart:async";
import "dart:convert";

import "package:domownik_server/src/apartment/apartment_service.dart";
import "package:domownik_server/src/apartment/apartment_snapshot.dart";
import "package:domownik_server/src/apartment/apartment_texts.dart";
import "package:domownik_server/src/apartment/tomojdom_api.dart";
import "package:domownik_server/src/apartment/tomojdom_data.dart";
import "package:domownik_server/src/apartment/tomojdom_token.dart";
import "package:domownik_server/src/apartment/tomojdom_tree.dart";
import "package:domownik_server/src/generated/protocol.dart";
import "package:serverpod/serverpod.dart";
import "package:test/test.dart";

String _jwt(Map<String, Object?> claims) =>
    "e30.${base64Url.encode(utf8.encode(jsonEncode(claims))).replaceAll("=", "")}.sig";

TomojdomResponse _response(int status, String body, {Map<String, String> cookies = const {}}) =>
    (status: status, body: body, cookies: cookies);

/// A scripted ToMojDom: the login on the main server, then the manager's server behind the token.
class _FakeTomojdom {
  static const password = "secret";
  final calls = <({Uri url, Map<String, String> headers, Object? body})>[];
  final responses = <String, Object?>{};
  var tokens = 0;

  String token() => _jwt({"url": "https://taurus.tomojdom.pl", "sub": "123", "ttl": "60", "n": tokens++});

  Future<TomojdomResponse> send(Uri url, Map<String, String> headers, String body) async {
    final json = jsonDecode(body);
    calls.add((url: url, headers: headers, body: json));
    if (url.toString() == "https://main.tomojdom.pl/login/OsLogInPass") {
      if (json case {"User": 123456, "Pass": password}) {
        return _response(
          200,
          jsonEncode([123456, "https://taurus.tomojdom.pl", token(), false, "hint"]),
          cookies: {"fp": "abc"},
        );
      }
      return _response(401, jsonEncode({"error": "Błędne hasło"}));
    }
    if (url.host != "taurus.tomojdom.pl") return _response(404, "");
    // The token's fingerprint is checked against the cookie the login set, as on the real portal.
    if (headers["authorization"] == null || headers["cookie"] != "fp=abc") return _response(401, "");
    final method = url.pathSegments.last;
    if (method == "Token") return _response(200, jsonEncode(token()));
    if (!responses.containsKey(method)) return _response(500, "");
    return _response(200, jsonEncode(responses[method]));
  }
}

void main() {
  group("TomojdomApi", () {
    late _FakeTomojdom fake;
    late TomojdomApi api;
    final now = DateTime.utc(2026, 12, 11, 12);

    setUp(() {
      fake = _FakeTomojdom();
      api = TomojdomApi(transport: fake.send, now: () => now);
    });

    test("signs in on the main server and calls the manager's server from the token with a bearer", () async {
      final token = await api.login(123456, _FakeTomojdom.password);
      expect(token.apiBase.host, "taurus.tomojdom.pl");
      expect(token.expiresAt, now.add(const Duration(minutes: 60)));

      fake.responses["AdminKontakt"] = [1, 2];
      expect(await api.call(token, "AdminKontakt", 333), [1, 2]);
      final call = fake.calls.last;
      expect(call.url.toString(), "https://taurus.tomojdom.pl/app/api/AdminKontakt");
      expect(call.headers["authorization"], "Bearer ${token.raw}");
      expect(call.headers["cookie"], "fp=abc", reason: "the session cookie set by the login goes along");
      expect(call.body, 333);
      expect(TomojdomToken.parseCookies(token.cookieHeader), {"fp": "abc"});
    });

    test("a wrong password is a failed sign-in", () async {
      await expectLater(
        api.login(123456, "wrong"),
        throwsA(isA<TomojdomApiException>().having((e) => e.reason, "reason", ApartmentError.signInFailed)),
      );
    });

    test("a portal that asks to slow down says nothing about the password", () async {
      final busy = TomojdomApi(transport: (_, _, _) async => _response(429, ""));
      await expectLater(
        busy.login(123456, _FakeTomojdom.password),
        throwsA(isA<TomojdomApiException>().having((e) => e.reason, "reason", ApartmentError.unreachable)),
      );
    });

    test("refresh returns a new token", () async {
      final token = await api.login(123456, _FakeTomojdom.password);
      final next = await api.refresh(token);
      expect(next.raw, isNot(token.raw));
    });

    test("a token naming another host is never used", () {
      final token = TomojdomToken(_jwt({"url": "https://evil.example.com", "ttl": "5"}), issuedAt: now);
      expect(() => token.apiBase, throwsA(isA<TomojdomApiException>()));
    });

    test("reads the person and their communities", () async {
      final token = await api.login(123456, _FakeTomojdom.password);
      fake.responses["WmsOsoby"] = [
        [
          "o1",
          1,
          "Jan Kowalski",
          123456,
          0,
          0,
          [
            ["w333", 333, "WM Słoneczna 1", 2026, 2019, 0, true, <Object?>[]],
          ],
        ],
      ];
      final person = await api.person(token);
      expect(person.name, "Jan Kowalski");
      expect(person.communities.single, (id: 333, name: "WM Słoneczna 1", currentYear: 2026, firstYear: 2019));
    });
  });

  group("parsing", () {
    test("balances with their accounts and dues", () {
      final balances = parseBalances(
        DataNode.list([
          [
            "o",
            -412.5,
            -412.5,
            true,
            [
              [
                "k1",
                "12 3456 7890 1234 5678 9012 3456",
                7,
                -412.5,
                -412.5,
                "2026-11-10T00:00:00",
                ["eksploatacja", "fundusz remontowy"],
                "2026-12-05",
                [
                  ["l1", -412.5, "2026-12-15T00:00:00", <Object?>[]],
                ],
              ],
            ],
          ],
        ]),
      );
      final account = balances.single;
      expect(account.key, "7");
      expect(account.bankAccount, "12345678901234567890123456");
      expect(account.balance, -41250);
      expect(account.lastPaymentOn, DateTime.utc(2026, 11, 10));
      expect(account.titles, ["eksploatacja", "fundusz remontowy"]);
      expect(account.dues.single, (amount: -41250, dueOn: DateTime.utc(2026, 12, 15)));
    });

    test("the ledger month by month, with the opening balance date as null", () {
      final months = parseLedger(
        DataNode.list([
          ["m0", "1000-01-01", <Object?>[], <Object?>[], <Object?>[], 0, <Object?>[], 120.0, <Object?>[]],
          [
            "m1",
            "2026-11-01T00:00:00",
            [
              [1, "Naliczenie 11/2026", 412.5, 7, null, "lokal 4", 3],
            ],
            [
              [1, "2026-10-01", "2026-11-01", 2.15],
            ],
            [
              ["2026-11-10", 412.5],
            ],
            0,
            [
              [1, "Rozliczenie wody", 0, 0, 35.2],
            ],
            0,
            <Object?>[],
          ],
        ]),
      );
      expect(months.first.month, isNull);
      expect(months.first.opening, 12000);
      final november = months.last;
      expect(november.month, DateTime.utc(2026, 11));
      expect(november.charges.single, (title: "Naliczenie 11/2026", amount: 41250, note: "lokal 4"));
      expect(november.interest.single.amount, 215);
      expect(november.payments.single, (on: DateTime.utc(2026, 11, 10), amount: 41250));
      expect(november.settlements.single, (title: "Rozliczenie wody", balance: 3520));
    });

    test("meetings in Polish time become UTC", () {
      final meetings = parseMeetings(
        DataNode.list([
          ["z1", 1, "Zebranie roczne", "2027-03-10T18:00:00", "Świetlica", "https://meet.example/x", null, <Object?>[]],
          ["z2", 1, "Zebranie letnie", "2027-07-10T18:00:00", null, null, null, <Object?>[]],
        ]),
      );
      expect(meetings.first.startsAt, DateTime.utc(2027, 3, 10, 17));
      expect(meetings.first.place, "Świetlica");
      expect(meetings.last.startsAt, DateTime.utc(2027, 7, 10, 16));
    });

    test("announcements are a plain list, not a tree", () {
      final posts = parseAnnouncements([
        1,
        "Zarządca",
        "",
        "",
        null,
        [
          ["2026-12-01", "Przegląd kominiarski", "W piątek od 9:00", null],
        ],
      ]);
      expect(posts.single.title, "Przegląd kominiarski");
      expect(posts.single.on, DateTime.utc(2026, 12));
      expect(posts.single.body, "W piątek od 9:00");
    });

    test("Warsaw time follows summer time", () {
      expect(warsawToUtc(2026, 3, 29, 1, 0), DateTime.utc(2026, 3, 29));
      expect(warsawToUtc(2026, 3, 29, 3, 0), DateTime.utc(2026, 3, 29, 1));
      expect(warsawToUtc(2026, 10, 25, 4, 0), DateTime.utc(2026, 10, 25, 3));
    });
  });

  group("what a sync writes", () {
    final now = DateTime.utc(2026, 12, 11, 12);
    ApartmentSnapshot snapshot({int balance = -41250, List<TomojdomDue> moreDues = const []}) => (
      community: "WM Słoneczna 1",
      balances: [
        (
          key: "7",
          bankAccount: "12345678901234567890123456",
          balance: balance,
          upcoming: -41250,
          lastPaymentOn: DateTime.utc(2026, 11, 10),
          titles: const ["eksploatacja"],
          lastStatementOn: null,
          dues: [
            (amount: -41250, dueOn: DateTime.utc(2026, 12, 15)),
            (amount: -41250, dueOn: DateTime.utc(2026, 11, 15)),
            ...moreDues,
          ],
        ),
      ],
      currentCharges: [
        (validFrom: DateTime.utc(2025), parts: const [(name: "Eksploatacja", amount: 30000)]),
        (
          validFrom: DateTime.utc(2026),
          parts: const [(name: "Eksploatacja", amount: 25000), (name: "Fundusz remontowy", amount: 16250)],
        ),
        (validFrom: DateTime.utc(2027), parts: const [(name: "Eksploatacja", amount: 99900)]),
      ],
      ledger: {
        2026: [
          (
            month: DateTime.utc(2026, 11),
            opening: 0,
            charges: const [(title: "Naliczenie", amount: 41250, note: null)],
            interest: const [],
            payments: [(on: DateTime.utc(2026, 11, 10), amount: 41250)],
            other: 0,
            settlements: const [],
          ),
        ],
      },
      meetings: null,
      resolutions: const [(key: "u1", title: "Uchwała 1/2026")],
      announcements: null,
    );

    test("the rent is the charge in force and is due on the day of the coming due", () {
      expect(rentOf(snapshot(), now), (amount: 41250, day: 15));
    });

    test("only dues still ahead become deadlines", () {
      final dues = duesOf(snapshot(), now);
      expect(dues.single.key, "due:7:2026-12-15");
      expect(dues.single.amount, 41250);
      expect(dueNotes(dues.single), contains("12 3456 7890 1234 5678 9012 3456"));
    });

    test("dues of one account on the same day are one, with their sum", () {
      final dues = duesOf(
        snapshot(
          moreDues: [(amount: -8750, dueOn: DateTime.utc(2026, 12, 15)), (amount: -100, dueOn: DateTime.utc(2027))],
        ),
        now,
      );
      expect(dues.map((due) => (due.key, due.amount)), [("due:7:2026-12-15", 50000), ("due:7:2027-01-01", 100)]);
    });

    test("the notes of a due follow the amount and keep what people wrote", () {
      final due = duesOf(snapshot(), now).single;
      final before = dueNotes((key: due.key, dueOn: due.dueOn, amount: 123456, bankAccount: "0" * 26));
      expect(updatedDueNotes(before, due), dueNotes(due));
      final edited = "Pin u Ani\n${before.replaceFirst(" zł", " zł, przelewa Kuba")}";
      final updated = updatedDueNotes(edited, due)!;
      expect(updated, startsWith("Pin u Ani\nDo zapłaty: 412,50 zł, przelewa Kuba\nKonto: 12 3456"));
      expect(updatedDueNotes("Zapłacone gotówką", due), "Zapłacone gotówką");
      expect(updatedDueNotes(null, due), isNull);
    });

    test("ledger lines carry the household's sign: charges negative, payments positive", () {
      final entries = entriesOf(snapshot(), now);
      final charge = entries.firstWhere((e) => e.kind == ApartmentEntryKind.charge);
      final payment = entries.firstWhere((e) => e.kind == ApartmentEntryKind.payment);
      expect(charge.amount, -41250);
      expect(payment.amount, 41250);
      expect(charge.key, "2026-11|charge|0");
      expect(entries.where((e) => e.kind == ApartmentEntryKind.currentCharge).map((e) => e.title), [
        "Eksploatacja",
        "Fundusz remontowy",
      ]);
    });

    test("notices only of the kinds that could be read", () {
      expect(readNoticeKinds(snapshot()), {ApartmentNoticeKind.resolution});
      expect(noticesOf(snapshot(), now).single.key, "resolution|u1");
    });

    test("paid up when no account owes anything", () {
      expect(isPaidUp(snapshot()), isFalse);
      expect(isPaidUp(snapshot(balance: 0)), isTrue);
      final full = snapshot(balance: 0);
      expect(
        isPaidUp((
          community: full.community,
          balances: const [],
          currentCharges: full.currentCharges,
          ledger: full.ledger,
          meetings: full.meetings,
          resolutions: full.resolutions,
          announcements: full.announcements,
        )),
        isFalse,
        reason: "no account came at all",
      );
    });

    test("money and accounts the way people read them", () {
      expect(formatZloty(123456789), "1 234 567,89 zł");
      expect(formatZloty(-5), "-0,05 zł");
    });
  });

  group("each pass of the poller", () {
    final now = DateTime.utc(2026, 12, 12, 18);
    TomojdomAccount account({String? lastError, DateTime? lastSyncedAt, Duration left = const Duration(minutes: 30)}) =>
        TomojdomAccount(
          spaceUuid: const Uuid().v4obj(),
          userNumber: 123456,
          token: "t",
          expiresAt: now.add(left),
          communityId: 7,
          communityName: "Wspólnota",
          ownerUserId: const Uuid().v4obj(),
          lastError: lastError,
          lastSyncedAt: lastSyncedAt,
          updatedAt: now,
        );

    test("syncs when due, otherwise only keeps the token alive", () {
      expect(tickStep(account(), now), TickStep.sync);
      expect(tickStep(account(lastSyncedAt: now.subtract(const Duration(hours: 1))), now), TickStep.renew);
      expect(tickStep(account(lastSyncedAt: now.subtract(apartmentSyncInterval)), now), TickStep.sync);
    });

    test("a refused session is tried again while its token lasts, then waits for signing in", () {
      final refused = ApartmentError.sessionExpired.name;
      final synced = now.subtract(const Duration(minutes: 5));
      expect(tickStep(account(lastError: refused, lastSyncedAt: synced), now), TickStep.sync);
      expect(tickStep(account(lastError: refused, left: Duration.zero), now), TickStep.skip);
      expect(tickStep(account(lastError: ApartmentError.unreachable.name, lastSyncedAt: synced), now), TickStep.renew);
    });

    test("a sync that failed is tried again every few minutes, the token kept alive in between", () {
      for (final error in [ApartmentError.sessionExpired.name, ApartmentError.unreachable.name, null]) {
        final failing = account(lastError: error, lastSyncedAt: now.subtract(apartmentSyncInterval));
        expect(tickStep(failing, now), TickStep.sync, reason: "$error");
        expect(
          tickStep(failing, now, triedAt: now.subtract(const Duration(minutes: 1))),
          TickStep.renew,
          reason: "$error",
        );
        expect(tickStep(failing, now, triedAt: now.subtract(syncRetryInterval)), TickStep.sync, reason: "$error");
      }
    });
  });

  test("a token is renewed with half its lifetime left, at least ten minutes before it runs out", () {
    final now = DateTime.utc(2026, 12, 12, 18);
    TomojdomToken token(String? ttl) =>
        TomojdomToken(_jwt({"url": "https://taurus.tomojdom.pl", "ttl": ?ttl}), issuedAt: now);
    expect(renewBefore(token("60")), const Duration(minutes: 30));
    expect(renewBefore(token("15")), tokenRefreshMargin);
    expect(renewBefore(token(null)), tokenRefreshMargin);
  });

  test("a temporary token is renewed at once, a real one near its end", () {
    final now = DateTime.utc(2026, 12, 12, 18);
    TomojdomToken token(Map<String, Object?> claims) =>
        TomojdomToken(_jwt({"url": "https://taurus.tomojdom.pl", "ttl": "60", ...claims}), issuedAt: now);
    final real = token({"fingerprint": "f"});
    expect(real.isTemporary, isFalse);
    expect(token({}).isTemporary, isTrue, reason: "no fingerprint yet");
    expect(token({"fingerprint": "f", "limit": "0"}).isTemporary, isTrue);
    expect(token({"fingerprint": "f", "limit": "5"}).isTemporary, isFalse);

    final later = now.add(const Duration(minutes: 60));
    expect(renewDue(real, later, now), isFalse);
    expect(renewDue(real, later, now.add(const Duration(minutes: 31))), isTrue);
    expect(renewDue(token({}), later, now), isTrue);
  });

  test("a cookie the portal deletes is no longer sent", () async {
    final sent = <String?>[];
    var answer = <String, String>{"fp": "abc", "old": "1"};
    final api = TomojdomApi(
      transport: (url, headers, body) async {
        sent.add(headers["cookie"]);
        return _response(200, "null", cookies: answer);
      },
    );
    final token = TomojdomToken(_jwt({"url": "https://taurus.tomojdom.pl", "ttl": "60"}), issuedAt: DateTime.utc(2026));
    await api.call(token, "WmsOsoby");
    answer = {"old": ""};
    await api.call(token, "WmsOsoby");
    await api.call(token, "WmsOsoby");
    expect(sent, [null, "fp=abc; old=1", "fp=abc"]);
  });

  test("calls on one household's token run one at a time, other households' alongside", () async {
    final space = const Uuid().v4obj();
    final other = const Uuid().v4obj();
    final events = <String>[];
    final gate = Completer<void>();
    final first = ApartmentService.locked(space, () async {
      events.add("first start");
      await gate.future;
      events.add("first end");
    });
    final second = ApartmentService.locked(space, () async => events.add("second"));
    final elsewhere = ApartmentService.locked(other, () async => events.add("other household"));
    await elsewhere;
    expect(events, ["first start", "other household"]);
    gate.complete();
    await Future.wait([first, second]);
    expect(events, ["first start", "other household", "first end", "second"]);
  });

  test("a failed call does not hold the household's lock", () async {
    final space = const Uuid().v4obj();
    await expectLater(ApartmentService.locked(space, () async => throw StateError("boom")), throwsStateError);
    expect(await ApartmentService.locked(space, () async => 1), 1);
  });
}
