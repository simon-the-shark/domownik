import "dart:convert";
import "dart:io";

import "package:domownik_server/src/apartment/apartment_writer.dart";
import "package:domownik_server/src/apartment/tomojdom_data.dart";
import "package:domownik_server/src/apartment/tomojdom_meeting.dart";
import "package:domownik_server/src/generated/protocol.dart";
import "package:serverpod/serverpod.dart";
import "package:serverpod_offline_sync_server/serverpod_offline_sync_server.dart";
import "package:test/test.dart";

import "../testing/founding.dart";
import "test_tools/serverpod_test_tools.dart";

/// Sends every request to [server] instead of the portal, over plain HTTP.
class _ToServer extends HttpOverrides {
  _ToServer(this.server);

  final HttpServer server;

  @override
  HttpClient createHttpClient(SecurityContext? context) => super.createHttpClient(context)
    ..findProxy = ((_) => "DIRECT")
    ..connectionFactory = (_, _, _) => Socket.startConnect(server.address, server.port);
}

/// Of a token that needs no renewal: an hour long, with its fingerprint.
const _claims = {"url": "https://taurus.tomojdom.pl", "ttl": "60", "fingerprint": "f"};

/// A portal where the signed-in person lives in [community]; it has nothing else to say.
Future<HttpServer> _portal(int community) async {
  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
  final claims = base64Url.encode(utf8.encode(jsonEncode(_claims))).replaceAll("=", "");
  server.listen((request) async {
    await request.drain<void>();
    request.response.write(
      jsonEncode(switch (request.uri.pathSegments.last) {
        "OsLogInPass" => [null, "taurus", "e30.$claims.sig", false],
        "WmsOsoby" => [
          [
            "o1",
            null,
            "Kasia",
            [
              ["w$community", community, "Wspólnota $community", 2026, 2026, <Object?>[]],
            ],
          ],
        ],
        _ => const <Object?>[],
      }),
    );
    await request.response.close();
  });
  return server;
}

void main() {
  letAnyoneFound();

  // The sync engine around the database and real commits, as in household_endpoint_test.dart.
  withServerpod(
    "Given meetings from ToMojDom",
    rollbackDatabase: RollbackDatabase.disabled,
    databaseInterceptor: offlineSyncDatabaseInterceptor,
    (sessionBuilder, endpoints) {
      final day = DateTime.now().toUtc().add(const Duration(days: 30));
      final evening = DateTime.utc(day.year, day.month, day.day, 17);
      late UuidValue owner;
      late TomojdomAccount account;

      TomojdomMeeting meeting({String title = "Zebranie roczne", DateTime? at, String? place = "Świetlica"}) =>
          (key: "7", title: title, startsAt: at ?? evening, place: place, link: "https://example.com/z");

      Future<void> write(TomojdomMeeting meeting) => writeApartment(sessionBuilder.build(), account, (
        community: "Wspólnota",
        balances: const [],
        currentCharges: const [],
        ledger: const {},
        meetings: [meeting],
        resolutions: null,
        announcements: null,
      ));

      Future<T> asOwner<T>(Future<T> Function(Session session, Transaction transaction) run) {
        final session = sessionBuilder.build();
        return session.db.transactionForUser(
          owner,
          (transaction) => run(session, transaction),
          spaceId: account.spaceUuid,
        );
      }

      Future<List<CalendarEvent>> events() =>
          asOwner((session, transaction) => CalendarEvent.db.find(session, transaction: transaction));

      /// A flat with a rent of [rent] and a due of the same amount.
      Future<void> writeRent(int rent) => writeApartment(sessionBuilder.build(), account, (
        community: "Wspólnota",
        balances: [
          (
            key: "7",
            bankAccount: "12345678901234567890123456",
            balance: -rent,
            upcoming: -rent,
            lastPaymentOn: null,
            titles: const ["eksploatacja"],
            lastStatementOn: null,
            dues: [(amount: -rent, dueOn: DateTime.utc(day.year, day.month, day.day))],
          ),
        ],
        currentCharges: [
          (validFrom: DateTime.utc(2025), parts: [(name: "Eksploatacja", amount: rent)]),
        ],
        ledger: const {},
        meetings: null,
        resolutions: null,
        announcements: null,
      ));

      Future<List<RecurringCharge>> charges() =>
          asOwner((session, transaction) => RecurringCharge.db.find(session, transaction: transaction));

      Future<List<Deadline>> deadlines() =>
          asOwner((session, transaction) => Deadline.db.find(session, transaction: transaction));

      setUpAll(() => sessionBuilder.build().serverpod.initializeOfflineSync(syncTables: syncTables));

      setUp(() async {
        owner = const Uuid().v4obj();
        final space = await endpoints.household.createSpace(
          sessionBuilder.copyWith(authentication: AuthenticationOverride.authenticationInfo(owner.uuid, {})),
        );
        final now = DateTime.now().toUtc();
        account = TomojdomAccount(
          spaceUuid: space,
          userNumber: 123456,
          token: "t",
          communityId: 7,
          communityName: "Wspólnota",
          expiresAt: now,
          ownerUserId: owner,
          updatedAt: now,
        );
      });

      test("the event follows the title, the time and the place, and an unchanged one is left alone", () async {
        await write(meeting());
        final first = (await events()).single;
        expect((first.title, first.place, first.startsAt), ("Zebranie roczne", "Świetlica", evening));
        expect(first.notes, "https://example.com/z\nZ ToMojDom");

        await write(meeting());
        expect((await events()).single.updatedAt, first.updatedAt);

        final later = evening.add(const Duration(days: 1));
        await write(meeting(title: "Zebranie w sprawie windy", at: later, place: "Szkoła nr 3"));
        final moved = (await events()).single;
        expect((moved.id, moved.title, moved.place), (first.id, "Zebranie w sprawie windy", "Szkoła nr 3"));
        expect((moved.startsAt, moved.endsAt), (later, later.add(meetingLength)));
      });

      test("a deleted meeting stays deleted; one brought back is followed again", () async {
        await write(meeting());
        final first = (await events()).single;
        await asOwner((session, transaction) => CalendarEvent.db.deleteRow(session, first, transaction: transaction));
        await write(meeting());
        expect(await events(), isEmpty);

        // "Cofnij" in the app stores the event as a new row.
        await asOwner(
          (session, transaction) =>
              CalendarEvent.db.insertRow(session, first.copyWith(id: null), transaction: transaction),
        );
        await write(meeting());
        await write(meeting(place: "Szkoła nr 3"));
        final back = (await events()).single;
        expect(back.id, isNot(first.id));
        expect(back.place, "Szkoła nr 3");
      });

      test("after disconnecting the meeting is an ordinary event", () async {
        await write(meeting());
        await clearApartment(sessionBuilder.build(), account);
        final event = (await events()).single;
        expect((event.title, event.notes), ("Zebranie roczne", "https://example.com/z"));
      });

      test("connecting again follows the rent and the due made before instead of adding second ones", () async {
        await writeRent(41250);
        final rent = (await charges()).single;
        final due = (await deadlines()).single;

        await clearApartment(sessionBuilder.build(), account);
        await writeRent(50000);

        expect((await charges()).map((c) => (c.id, c.amount)), [(rent.id, 50000)]);
        expect((await deadlines()).map((d) => d.id), [due.id]);
        expect((await deadlines()).single.notes, contains("Do zapłaty: 500,00 zł"));
      });

      test("connecting an account of another community makes the meetings of the old one ordinary events", () async {
        await TomojdomAccount.db.insertRow(sessionBuilder.build(), account);
        await write(meeting());
        final as = sessionBuilder.copyWith(authentication: AuthenticationOverride.authenticationInfo(owner.uuid, {}));
        Future<void> connect(int community) async {
          final portal = await _portal(community);
          addTearDown(() => portal.close(force: true));
          final status = await HttpOverrides.runWithHttpOverrides(
            () => endpoints.apartment.connect(as, account.spaceUuid, 654321, "hasło"),
            _ToServer(portal),
          );
          expect((status.community?.id, status.error), (community, null));
        }

        await connect(7);
        expect((await events()).single.notes, "https://example.com/z\nZ ToMojDom", reason: "the same community");

        await connect(8);
        expect((await events()).single.notes, "https://example.com/z");
      });

      test("a rent deleted before connecting again is made anew", () async {
        await writeRent(41250);
        final rent = (await charges()).single;
        await asOwner((session, transaction) => RecurringCharge.db.deleteRow(session, rent, transaction: transaction));
        await writeRent(41250);
        expect(await charges(), isEmpty, reason: "while connected it stays deleted");

        await clearApartment(sessionBuilder.build(), account);
        await writeRent(41250);
        expect(await charges(), hasLength(1));
      });

      test("notes people add to a due survive the next sync", () async {
        await writeRent(41250);
        final due = (await deadlines()).single;
        await asOwner(
          (session, transaction) =>
              Deadline.db.updateRow(session, due.copyWith(notes: "${due.notes}\nPłaci Kuba"), transaction: transaction),
        );
        await writeRent(50000);
        final notes = (await deadlines()).single.notes!;
        expect(notes, contains("Do zapłaty: 500,00 zł"));
        expect(notes, endsWith("\nPłaci Kuba"));
      });
    },
  );
}
