import "dart:convert";

import "package:clock/clock.dart";
import "package:domownik/config/google_calendar_config.dart";
import "package:domownik/core/google_calendar_sync.dart";
import "package:domownik/features/calendar/utils/event_rows.dart";
import "package:domownik/models/google_calendar_status.dart";
import "package:domownik/providers/google_calendar_provider.dart";
import "package:domownik/providers/sync_status_provider.dart";
import "package:domownik/utils/google_event_mapping.dart";
import "package:domownik/utils/recurrence.dart";
import "package:domownik_client/domownik_client.dart";
import "package:flutter_test/flutter_test.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:serverpod_offline_sync_client/serverpod_offline_sync_client.dart" show OfflineSyncDatabaseSession;
import "package:shared_preferences/shared_preferences.dart";

import "../testing/create_container.dart";
import "../testing/eventually.dart";
import "../testing/fake_google_calendar.dart";
import "../testing/fake_household.dart";

final _ref = Provider<Ref>((ref) => ref);
const _email = "ja@example.com";

/// This phone, connected to Google.
class _Connected extends GoogleCalendar {
  @override
  Future<GoogleCalendarStatus> build() async => (await super.build()).copyWith(enabled: true, email: _email);
}

void main() {
  late FakeHousehold fake;
  late FakeGoogleCalendar google;
  late Ref ref;
  late DateTime now;
  late int heldBack;
  late OfflineSyncDatabaseSession session;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    fake = await FakeHousehold.create();
    session = fake.session;
    google = FakeGoogleCalendar();
    heldBack = 0;
    ref = fake.container().read(_ref);
    ref.read(syncStatusProvider.notifier).report(SyncStatus.synced);
    now = DateTime.fromMillisecondsSinceEpoch(DateTime.now().millisecondsSinceEpoch, isUtc: true);
  });

  Future<void> sync() async {
    now = now.add(const Duration(seconds: 2));
    await withClock(
      Clock.fixed(now),
      () => runGoogleCalendarSync(ref, google, email: _email, active: () => true, onDeletesHeldBack: () => heldBack++),
    );
  }

  /// An edit made in Google now.
  void inGoogle(String calendarId, Map<String, Object?> event) {
    now = now.add(const Duration(seconds: 1));
    withClock(Clock.fixed(now), () => google.put(calendarId, event));
  }

  Future<String> home() async => (await Household.db.findFirstRow(session))!.googleCalendarId!;

  Future<CalendarEvent> add(CalendarEvent event) => CalendarEvent.db.insertRow(session, event);
  Future<CalendarEvent?> stored(CalendarEvent event) => CalendarEvent.db.findById(session, event.id!);
  Future<Deadline?> storedDeadline(Deadline deadline) => Deadline.db.findById(session, deadline.id!);

  /// An edit made in the app now.
  Future<void> edit(CalendarEvent event, CalendarEvent Function(CalendarEvent row) change) async {
    now = now.add(const Duration(seconds: 1));
    final row = (await stored(event))!;
    await CalendarEvent.db.updateRow(
      session,
      change(row).copyWith(updatedAt: withClock(Clock.fixed(now), () => editedAt(row.googleSyncedAt))),
    );
  }

  CalendarEvent event(String title, {UuidValue? memberId, bool allDay = false, String? recurrence}) => CalendarEvent(
    title: title,
    startsAt: allDay ? DateTime.utc(2026, 12, 8) : DateTime.utc(2026, 12, 8, 9),
    allDay: allDay,
    memberId: memberId,
    recurrence: recurrence,
    createdAt: now,
  );

  Deadline deadline(String title) => Deadline(
    title: title,
    type: DeadlineType.carInsurance,
    dueOn: DateTime.utc(2027, 1, 15),
    repeat: DeadlineRepeat.yearly,
    notes: "Polisa 12",
    createdAt: now,
  );

  test("a push coming back does not undo the next edit", () async {
    final dentist = await add(event("Dentysta", memberId: fake.me.id));
    final insurance = await Deadline.db.insertRow(session, deadline("OC auta"));
    await sync();
    await edit(dentist, (row) => row.copyWith(title: "Dentysta (kontrola)"));
    final pushed = (await storedDeadline(insurance))!;
    await Deadline.db.updateRow(
      session,
      pushed.copyWith(title: "OC i AC", updatedAt: pushed.googleSyncedAt!.add(const Duration(seconds: 1))),
    );

    await sync();

    final row = (await stored(dentist))!;
    expect((row.title, row.conflictNote), ("Dentysta (kontrola)", null));
    expect(google.event("primary", googleIdOf(dentist.id!))!["summary"], "Dentysta (kontrola)");
    expect((await storedDeadline(insurance))!.title, "OC i AC");
  });

  test("an edit made while a push is on its way goes with the next one", () async {
    final dentist = await add(event("Dentysta", memberId: fake.me.id));
    google.onWrite = () async {
      google.onWrite = null;
      await CalendarEvent.db.updateRow(session, (await stored(dentist))!.copyWith(title: "Kontrola", updatedAt: now));
    };

    await sync();
    expect(google.event("primary", googleIdOf(dentist.id!))!["summary"], "Dentysta");
    await sync();

    expect((await stored(dentist))!.title, "Kontrola");
    expect(google.event("primary", googleIdOf(dentist.id!))!["summary"], "Kontrola");
  });

  test("with a phone clock behind Google's an edit is still sent", () async {
    final dentist = await add(event("Dentysta", memberId: fake.me.id));
    await sync();
    final ahead = now.add(const Duration(seconds: 30));
    withClock(
      Clock.fixed(ahead),
      () => google.put("primary", {...google.event("primary", googleIdOf(dentist.id!))!, "location": "Rynek 1"}),
    );
    await sync();
    expect((await stored(dentist))!.googleSyncedAt, ahead);

    await edit(dentist, (row) => row.copyWith(title: "Kontrola"));
    await sync();

    expect((await stored(dentist))!.title, "Kontrola");
    expect(google.event("primary", googleIdOf(dentist.id!))!["summary"], "Kontrola");
  });

  test("what comes back unchanged writes nothing, so it can't win over the other phone", () async {
    final dentist = await add(event("Dentysta", memberId: fake.me.id));
    await sync();
    final before = (await stored(dentist))!;

    await sync();

    expect((await stored(dentist))!.toJson(), before.toJson());
  });

  test("deleted in the app right after a push: it does not come back", () async {
    google.put("primary", {
      "id": "gym1",
      "summary": "Siłownia",
      "start": {"dateTime": "2026-12-10T18:00:00Z"},
    });
    final dentist = await add(event("Dentysta", memberId: fake.me.id));
    await sync();
    await CalendarEvent.db.deleteWhere(session, where: (t) => t.id.notEquals(null));
    google.put("primary", google.event("primary", "gym1")!);

    await sync();

    expect(await CalendarEvent.db.count(session), 0);
    expect(google.event("primary", googleIdOf(dentist.id!))!["status"], "cancelled");
    expect(google.event("primary", "gym1")!["status"], "cancelled");
  });

  test("moved between Dom and one's own calendar: stays in the app and in the new one", () async {
    final shared = await add(event("Hydraulik"));
    final mine = await add(event("Urlop", memberId: fake.me.id, allDay: true));
    await sync();
    await edit(shared, (row) => row.copyWith(memberId: fake.me.id));
    await edit(mine, (row) => row.copyWith()..memberId = null);

    await sync();
    await sync();

    final id = googleIdOf(shared.id!);
    expect((await stored(shared))!.memberId, fake.me.id);
    expect(
      (google.event("primary", id)!["status"], google.event(await home(), id)!["status"]),
      ("confirmed", "cancelled"),
    );
    expect((await stored(mine))!.memberId, isNull);
    expect(google.event(await home(), googleIdOf(mine.id!))!["status"], "confirmed");
    expect(await Deadline.db.count(session), 0);
  });

  test("given to Dom by the other phone: this one takes it out of its person's calendar", () async {
    final dentist = await add(event("Dentysta", memberId: fake.me.id));
    await sync();
    final row = (await stored(dentist))!;
    final calendar = await home();
    await CalendarEvent.db.updateRow(session, row.copyWith(googleCalendarId: calendar)..memberId = null);
    google.put(calendar, {...google.event("primary", googleIdOf(dentist.id!))!});

    await sync();

    expect(google.event("primary", googleIdOf(dentist.id!))!["status"], "cancelled");
    expect((await stored(dentist))!.googleCalendarId, calendar);
  });

  test("the same invitation in two calendars is two events", () async {
    final partners = await add(
      event(
        "Obiad",
        memberId: fake.partner.id,
      ).copyWith(googleEventId: "dinner1", googleCalendarId: "ola@example.com", updatedAt: now, googleSyncedAt: now),
    );
    final invitation = {
      "id": "dinner1",
      "summary": "Obiad",
      "organizer": {"email": "ola@example.com"},
      "start": {"dateTime": "2026-12-10T12:00:00Z"},
    };
    inGoogle("primary", invitation);
    await sync();
    expect((await stored(partners))!.memberId, fake.partner.id);
    expect((await CalendarEvent.db.find(session)).map((row) => row.memberId), {fake.partner.id, fake.me.id});

    inGoogle("primary", {...invitation, "status": "cancelled"});
    await sync();
    expect((await CalendarEvent.db.find(session)).single.id, partners.id);
  });

  test("what the other phone put in Dom comes with our own sync, not without its category from Google", () async {
    await sync();
    inGoogle(await home(), {
      "id": "0123456789abcdef0123456789abcdef",
      "summary": "OC auta",
      "start": {"date": "2027-01-15"},
      "end": {"date": "2027-01-16"},
    });

    await sync();

    expect(await Deadline.db.count(session), 0);
    expect(await CalendarEvent.db.count(session), 0);
  });

  test("an event becomes a whole day, back a timed one, and stops repeating in Google, too", () async {
    final cleaning = await add(event("Sprzątanie", memberId: fake.me.id, recurrence: "RRULE:FREQ=WEEKLY"));
    await sync();
    Map<String, Object?> inPrimary() => google.event("primary", googleIdOf(cleaning.id!))!;

    await edit(cleaning, (row) => row.copyWith(allDay: true, startsAt: DateTime.utc(2026, 12, 8))..recurrence = null);
    await sync();
    expect(inPrimary()["start"], {"date": "2026-12-08"});
    expect(inPrimary()["recurrence"], isNull);

    await edit(cleaning, (row) => row.copyWith(allDay: false, startsAt: DateTime.utc(2026, 12, 8, 9)));
    await sync();
    expect(inPrimary()["start"], containsPair("dateTime", "2026-12-08T09:00:00.000Z"));
  });

  test("a deadline: deleted and put back in Google, its notes cleared, given an hour", () async {
    await sync();
    final calendar = await home();
    const service = {
      "id": "stove1",
      "summary": "Przegląd pieca",
      "description": "Pan Jan",
      "start": {"date": "2027-02-01"},
      "end": {"date": "2027-02-02"},
    };
    inGoogle(calendar, service);
    await sync();
    final row = (await Deadline.db.findFirstRow(session))!;
    expect(row.notes, "Pan Jan");

    inGoogle(calendar, {...service, "status": "cancelled"});
    await sync();
    expect((await storedDeadline(row))!.deletedInGoogleAt, isNotNull);

    inGoogle(calendar, {
      "id": "stove1",
      "summary": "Przegląd pieca",
      "start": {"dateTime": "2027-02-03T09:00:00Z"},
      "end": {"dateTime": "2027-02-03T10:00:00Z"},
    });
    await sync();
    final back = (await storedDeadline(row))!;
    expect((back.deletedInGoogleAt, back.notes, back.dueOn), (null, null, DateTime.utc(2027, 2, 3)));
  });

  test("days off in Dom are an event, one day is a deadline", () async {
    await sync();
    final calendar = await home();
    inGoogle(calendar, {
      "id": "holiday1",
      "summary": "Ferie",
      "start": {"date": "2027-02-01"},
      "end": {"date": "2027-02-08"},
    });
    await sync();
    final holiday = (await CalendarEvent.db.findFirstRow(session))!;
    expect((holiday.title, holiday.endsAt), ("Ferie", DateTime.utc(2027, 2, 7)));
    expect(await Deadline.db.count(session), 0);
  });

  test("without Dom in Google the own calendar still syncs and nothing in the app is lost", () async {
    final plumber = await add(event("Hydraulik"));
    await sync();
    google.removeCalendar(await home());
    final dentist = await add(event("Dentysta", memberId: fake.me.id));
    await Member.db.updateRow(session, fake.partner.copyWith(googleEmail: "ola@example.com"));

    await expectLater(sync(), throwsA(isA<HomeCalendarMissingException>()));

    expect(google.event("primary", googleIdOf(dentist.id!))!["summary"], "Dentysta");
    expect(await stored(plumber), isNotNull);
  });

  test("a push that ends half-way remembers what was sent", () async {
    final dentist = await add(event("Dentysta", memberId: fake.me.id));
    final plumber = await add(event("Hydraulik"));
    await sync();
    await edit(dentist, (row) => row.copyWith()..memberId = null);
    await edit(plumber, (row) => row.copyWith(title: "Hydraulik 2"));
    var writes = 0;
    google.onWrite = () async {
      if (++writes == 2) throw Exception("offline");
    };

    await expectLater(sync(), throwsException);
    google.onWrite = null;
    await sync();
    await sync();

    expect((await stored(dentist))!.googleCalendarId, await home());
    expect((await stored(dentist))!.memberId, isNull);
    expect(google.event(await home(), googleIdOf(dentist.id!))!["status"], "confirmed");
  });

  test("deleted in the app while it was being sent: deleted in Google, too", () async {
    final dentist = await add(event("Dentysta", memberId: fake.me.id));
    google.onWrite = () async {
      google.onWrite = null;
      await CalendarEvent.db.deleteRow(session, dentist);
    };

    await sync();

    expect(google.event("primary", googleIdOf(dentist.id!))!["status"], "cancelled");
    final known = (await SharedPreferences.getInstance()).getString(GoogleCalendarConfig.knownKey)!;
    expect(jsonDecode(known), isEmpty);
  });

  test("a row missing before our own sync has finished a round is not deleted in Google yet", () async {
    final dentist = await add(event("Dentysta", memberId: fake.me.id));
    final insurance = await Deadline.db.insertRow(session, deadline("OC auta"));
    await sync();
    Future<Iterable<String>> known() async {
      final json = (await SharedPreferences.getInstance()).getString(GoogleCalendarConfig.knownKey)!;
      return (jsonDecode(json) as Map<String, Object?>).keys;
    }

    Future<List<Object?>> statuses() async => [
      google.event("primary", googleIdOf(dentist.id!))!["status"],
      google.event(await home(), googleIdOf(insurance.id!))!["status"],
    ];

    // The app was started again on a restored phone: it knows the events, the database is empty.
    ref.read(syncStatusProvider.notifier).report(SyncStatus.pending);
    await CalendarEvent.db.deleteRow(session, dentist);
    await Deadline.db.deleteRow(session, insurance);
    await sync();
    expect(await statuses(), ["confirmed", "confirmed"]);
    expect(await known(), unorderedEquals([dentist.id!.uuid, insurance.id!.uuid]));
    expect(heldBack, 1);

    ref.read(syncStatusProvider.notifier).report(SyncStatus.synced);
    await sync();
    expect(await statuses(), ["cancelled", "cancelled"]);
    expect(await known(), isEmpty);
    expect(heldBack, 1);
  });

  test("what was held back is deleted by a run after our own sync finishes a round", () async {
    final container = createContainer(
      overrides: [
        ...fake.overrides,
        googleCalendarProvider.overrideWith(_Connected.new),
        googleCalendarApiProvider.overrideWithValue(google),
      ],
    );
    final dentist = await add(event("Dentysta", memberId: fake.me.id));
    await container.read(googleCalendarProvider.notifier).sync();
    await CalendarEvent.db.deleteRow(session, dentist);
    await container.read(googleCalendarProvider.notifier).sync();
    String? status() => google.event("primary", googleIdOf(dentist.id!))!["status"] as String?;
    expect(status(), "confirmed");

    container.read(syncStatusProvider.notifier).report(SyncStatus.synced);

    await eventually(() => expect(status(), "cancelled"), timeout: GoogleCalendarConfig.pushDelay * 3);
  });

  test("a series given to Dom takes its changed day along", () async {
    final cleaning = await add(event("Sprzątanie", memberId: fake.me.id, recurrence: "RRULE:FREQ=WEEKLY"));
    await sync();
    final day = await add(
      event("Sprzątanie z Olą", memberId: fake.me.id).copyWith(
        startsAt: DateTime.utc(2026, 12, 15, 12),
        recurringEventId: googleIdOf(cleaning.id!),
        originalStartsAt: DateTime.utc(2026, 12, 15, 9),
      ),
    );
    await sync();
    final dayId = instanceId(googleIdOf(cleaning.id!), DateTime.utc(2026, 12, 15, 9), allDay: false);
    expect(google.event("primary", dayId)!["summary"], "Sprzątanie z Olą");

    await edit(cleaning, (row) => row.copyWith()..memberId = null);
    await edit(day, (row) => row.copyWith()..memberId = null);
    await sync();

    final calendar = await home();
    expect(google.event(calendar, dayId)!["summary"], "Sprzątanie z Olą");
    expect((await stored(day))!.googleCalendarId, calendar);
    final shown = expandEvents(
      await CalendarEvent.db.find(session),
      DateTime.utc(2026, 12, 14),
      DateTime.utc(2026, 12, 17),
    );
    expect(shown.map((event) => event.title), ["Sprzątanie z Olą"]);
  });

  /// A changed day of [series].
  CalendarEvent changedDay(CalendarEvent series, String title, DateTime original, {UuidValue? memberId}) => event(
    title,
    memberId: memberId ?? series.memberId,
    allDay: series.allDay,
  ).copyWith(startsAt: original, recurringEventId: googleIdOf(series.id!), originalStartsAt: original);

  for (final (name, allDay, rule, days, originals) in [
    ("a daily series moved by a day", false, "RRULE:FREQ=DAILY", 1, [10, 11]),
    ("a daily series of whole days moved by a day", true, "RRULE:FREQ=DAILY", 1, [10, 11]),
    ("a weekly series moved by a week", false, "RRULE:FREQ=WEEKLY", 7, [15, 22]),
  ]) {
    test("$name keeps every day in Google", () async {
      DateTime at(int day) => allDay ? DateTime.utc(2026, 12, day) : DateTime.utc(2026, 12, day, 9);
      final series = await add(event("Bieganie", memberId: fake.me.id, allDay: allDay, recurrence: rule));
      await sync();
      final changed = [for (final day in originals) await add(changedDay(series, "Zmiana $day", at(day)))];
      await sync();

      final before = (await stored(series))!;
      final after = before.copyWith(startsAt: before.startsAt.add(Duration(days: days)));
      await edit(series, (_) => after);
      for (final day in changed) {
        await edit(day, (row) => followSeries(row, before: before, after: after));
      }
      await sync();
      await sync();

      Map<String, Object?> inGoogleOn(int day) =>
          google.event("primary", instanceId(googleIdOf(series.id!), at(day), allDay: allDay))!;
      // The first place is a plain day of the series again, the next one belongs to the day before it.
      expect(
        [
          for (final day in [originals.first, for (final day in originals) day + days]) inGoogleOn(day)["summary"],
        ],
        ["Bieganie", for (final day in originals) "Zmiana $day"],
      );
      expect(google.calendars["primary"]!.values.where((event) => event["status"] == "cancelled"), isEmpty);
      final shown = expandEvents(await CalendarEvent.db.find(session), at(9), at(31));
      for (final day in originals) {
        expect(shown.where((event) => event.startsAt == at(day + days)).single.title, "Zmiana $day");
      }
      expect(shown.where((event) => event.startsAt == at(originals.first)).single.title, "Bieganie");
    });
  }

  test("a day of another person's copy of a series is never sent to one's own calendar", () async {
    const shared = "wspolne123";
    CalendarEvent copyIn(String calendarId, UuidValue? memberId) => event(
      "Joga",
      memberId: memberId,
      recurrence: "RRULE:FREQ=WEEKLY",
    ).copyWith(googleCalendarId: calendarId, googleEventId: shared, googleSyncedAt: now);
    final mine = await add(copyIn(_email, fake.me.id));
    // The other person's series is gone, a skipped day of it is still here.
    await add(
      copyIn("ola@example.com", fake.partner.id).copyWith(
        startsAt: DateTime.utc(2026, 12, 15, 9),
        originalStartsAt: DateTime.utc(2026, 12, 15, 9),
        recurringEventId: shared,
        googleEventId: "${shared}_20261215T090000Z",
        cancelled: true,
      )..recurrence = null,
    );
    await edit(mine, (row) => row.copyWith(notes: "Mata"));
    await sync();

    expect(google.event("primary", "${shared}_20261215T090000Z"), isNull);
    final shown = expandEvents(
      await CalendarEvent.db.find(session),
      DateTime.utc(2026, 12, 14),
      DateTime.utc(2026, 12, 17),
    );
    expect(shown.map((event) => event.memberId), [fake.me.id]);
  });

  test("a series deleted in Google takes its changed days along", () async {
    final series = await add(event("Basen", memberId: fake.me.id, recurrence: "RRULE:FREQ=WEEKLY"));
    await sync();
    await add(changedDay(series, "Basen z Olą", DateTime.utc(2026, 12, 15, 9)));
    await sync();

    inGoogle("primary", {...google.event("primary", googleIdOf(series.id!))!, "status": "cancelled"});
    await sync();

    expect(await CalendarEvent.db.count(session), 0);
  });

  test("an event of the app given to Dom in Google moves there; one put back from the bin returns", () async {
    final dinner = await add(event("Kolacja", memberId: fake.me.id));
    await sync();
    final id = googleIdOf(dinner.id!);
    final calendar = await home();

    inGoogle(calendar, google.event("primary", id)!);
    inGoogle("primary", {...google.event("primary", id)!, "status": "cancelled"});
    await sync();
    final moved = (await stored(dinner))!;
    expect((moved.memberId, moved.googleCalendarId), (null, calendar));

    inGoogle(calendar, {...google.event(calendar, id)!, "status": "cancelled"});
    await sync();
    expect(await stored(dinner), isNull);

    inGoogle(calendar, {...google.event(calendar, id)!, "status": "confirmed"});
    await sync();
    expect((await stored(dinner))?.title, "Kolacja");
    await sync();
    expect(google.event(calendar, id)!["status"], "confirmed");
  });

  /// [member] leaves the household.
  Future<void> leave(Member member) => Member.db.updateRow(session, member.copyWith(leftAt: now));

  /// "Dom" on the account of Ola, who founded the household and has left. Szymon used it until then.
  Future<String> domOfOla() async {
    const old = "ola-dom@group.calendar.google.com";
    google.calendars[old] = {};
    google.acl[old] = {_email};
    await Household.db.updateRow(
      session,
      (await Household.db.findFirstRow(session))!
          .copyWith(googleCalendarId: old, googleCalendarOwnerId: fake.partner.id),
    );
    return old;
  }

  test("someone who left loses access to Dom, and their address is forgotten", () async {
    await Member.db.updateRow(session, fake.partner.copyWith(googleEmail: "Ola@Example.com"));
    await sync();
    expect(google.acl[await home()], {"ola@example.com"});
    expect((await Household.db.findFirstRow(session))!.googleCalendarOwnerId, fake.me.id);

    await leave((await Member.db.findById(session, fake.partner.id!))!);
    await sync();

    expect(google.acl[await home()], isEmpty);
    expect((await Member.db.findById(session, fake.partner.id!))!.googleEmail, isNull);
  });

  test("a Dom from before its owner was kept belongs to the founder", () async {
    google.calendars["old"] = {};
    await Household.db.updateRow(
      session,
      (await Household.db.findFirstRow(session))!.copyWith(googleCalendarId: "old"),
    );
    await Member.db.updateRow(session, fake.partner.copyWith(googleEmail: "ola@example.com"));
    await sync();
    expect(await home(), "old");
    expect(google.acl["old"], {"ola@example.com"});
  });

  test("after Dom's owner left, it starts anew on the account of who stayed, with everything in it", () async {
    final old = await domOfOla();
    final plumber = await add(event("Hydraulik"));
    final training = await add(event("Trening", recurrence: "RRULE:FREQ=WEEKLY"));
    final insurance = await Deadline.db.insertRow(session, deadline("OC auta"));
    await sync();
    inGoogle(old, {
      "id": "stove1",
      "summary": "Przegląd pieca",
      "start": {"dateTime": "2026-12-12T09:00:00Z"},
      "end": {"dateTime": "2026-12-12T10:00:00Z"},
    });
    await sync();
    expect(google.subscribed, {old});
    final before = jsonEncode(google.calendars[old]);

    await leave(fake.partner);
    await sync();
    await sync();

    final household = (await Household.db.findFirstRow(session))!;
    expect(household.googleCalendarId, isNot(old));
    expect(household.googleCalendarOwnerId, fake.me.id);
    Set<Object?> confirmed(String calendarId) => {
      for (final event in google.calendars[calendarId]!.values)
        if (event["status"] != "cancelled") event["summary"],
    };
    expect(confirmed(household.googleCalendarId!), {"Hydraulik", "Trening", "OC auta", "Przegląd pieca"});
    for (final row in [plumber, training]) {
      expect((await stored(row))!.googleCalendarId, household.googleCalendarId);
    }
    expect((await storedDeadline(insurance))!.googleSyncedAt, isNotNull);
    expect(await CalendarEvent.db.count(session), 3);
    expect(jsonEncode(google.calendars[old]), before, reason: "it stays with its owner as it was");
    expect(google.subscribed, isEmpty);
  });

  test("with somebody else to take over, Dom's rows wait for their phone", () async {
    await domOfOla();
    await Member.db.updateRow(session, fake.me.copyWith(slot: MemberSlot.other));
    final jan = await Member.db.insertRow(
      session,
      Member(
        userId: const Uuid().v7obj(),
        name: "Jan",
        slot: MemberSlot.a,
        joinedAt: now.add(const Duration(seconds: 1)),
        googleEmail: "jan@example.com",
      ),
    );
    await leave(fake.partner);
    final plumber = await add(event("Hydraulik"));
    await sync();
    expect((await stored(plumber))!.googleSyncedAt, isNull);
    expect(google.calendars, hasLength(2));

    // Jan never connected Google: this phone takes over.
    await Member.db.updateRow(session, jan..googleEmail = null);
    await sync();
    expect((await Household.db.findFirstRow(session))!.googleCalendarOwnerId, fake.me.id);
    expect((await stored(plumber))!.googleSyncedAt, isNotNull);
  });
}
