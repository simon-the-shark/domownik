import "package:domownik_server/src/apartment/apartment_writer.dart";
import "package:domownik_server/src/apartment/tomojdom_data.dart";
import "package:domownik_server/src/apartment/tomojdom_meeting.dart";
import "package:domownik_server/src/generated/protocol.dart";
import "package:serverpod/serverpod.dart";
import "package:serverpod_offline_sync_server/serverpod_offline_sync_server.dart";
import "package:test/test.dart";

import "test_tools/serverpod_test_tools.dart";

void main() {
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
    },
  );
}
