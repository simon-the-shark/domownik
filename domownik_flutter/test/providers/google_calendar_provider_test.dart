import "package:clock/clock.dart";
import "package:domownik/config/google_calendar_config.dart";
import "package:domownik/core/google_event_writer.dart";
import "package:domownik/i18n/strings.g.dart";
import "package:domownik/providers/google_calendar_provider.dart";
import "package:domownik/providers/sync_status_provider.dart";
import "package:domownik/utils/google_event_mapping.dart";
import "package:domownik_client/domownik_client.dart";
import "package:flutter_test/flutter_test.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:shared_preferences/shared_preferences.dart";

import "../testing/fake_google_calendar.dart";
import "../testing/fake_household.dart";

final _ref = Provider<Ref>((ref) => ref);

bool _connected() => true;
void _ignore() {}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test("two-way sync with the primary calendar and the shared Dom calendar", () async {
    final fake = await FakeHousehold.create();
    final google = FakeGoogleCalendar();
    final container = fake.container();
    final ref = container.read(_ref);
    ref.read(syncStatusProvider.notifier).report(SyncStatus.synced);
    final session = fake.session;
    // Close to the real time: the sync layer's hybrid clock rejects a drift of more than a minute.
    var now = DateTime.fromMillisecondsSinceEpoch(DateTime.now().millisecondsSinceEpoch, isUtc: true);

    Future<void> sync() => withClock(
      Clock.fixed(now),
      () => runGoogleCalendarSync(ref, google, email: "ja@example.com", active: _connected, onDeletesHeldBack: _ignore),
    );

    final dentist = await CalendarEvent.db.insertRow(
      session,
      CalendarEvent(
        title: "Dentysta",
        startsAt: DateTime.utc(2026, 12, 8, 9),
        allDay: false,
        memberId: fake.me.id,
        createdAt: now,
      ),
    );
    final furniture = await CalendarEvent.db.insertRow(
      session,
      CalendarEvent(title: "Odbiór komody", startsAt: DateTime.utc(2026, 12, 9, 15), allDay: false, createdAt: now),
    );
    final partners = await CalendarEvent.db.insertRow(
      session,
      CalendarEvent(
        title: "Joga",
        startsAt: DateTime.utc(2026, 12, 9, 17),
        allDay: false,
        memberId: fake.partner.id,
        createdAt: now,
      ),
    );
    final insurance = await Deadline.db.insertRow(
      session,
      Deadline(
        title: "OC auta",
        type: DeadlineType.carInsurance,
        dueOn: DateTime.utc(2027, 1, 15),
        repeat: DeadlineRepeat.yearly,
        createdAt: now,
      ),
    );

    // 1. First sync: "Dom" is created on the founder's account, everything of this person goes to Google.
    await sync();
    final household = (await Household.db.findFirstRow(session))!;
    final home = household.googleCalendarId!;
    expect((await Member.db.findById(session, fake.me.id!))!.googleEmail, "ja@example.com");
    expect(google.event("primary", googleIdOf(dentist.id!))?["summary"], "Dentysta");
    expect(google.event(home, googleIdOf(furniture.id!))?["summary"], "Odbiór komody");
    expect(google.event(home, googleIdOf(insurance.id!))?["start"], {"date": "2027-01-15"});
    expect(google.calendars.values.expand((events) => events.keys), isNot(contains(googleIdOf(partners.id!))));
    expect((await CalendarEvent.db.findById(session, dentist.id!))!.googleSyncedAt, now);

    // 2. Changes in Google come back: a moved deadline, a private event, a hand-added all-day event in "Dom".
    now = now.add(const Duration(seconds: 2));
    google
      ..put(home, {
        ...google.event(home, googleIdOf(insurance.id!))!,
        "start": {"date": "2027-01-20"},
      })
      ..put("primary", {
        "id": "gym1",
        "summary": "Siłownia",
        "visibility": "private",
        "start": {"dateTime": "2026-12-10T18:00:00Z"},
      })
      ..put(home, {
        "id": "stove1",
        "summary": "Przegląd pieca",
        "start": {"date": "2027-02-01"},
        "end": {"date": "2027-02-02"},
      });
    await sync();
    expect((await Deadline.db.findById(session, insurance.id!))!.dueOn, DateTime.utc(2027, 1, 20));
    final gym = (await CalendarEvent.db.findFirstRow(session, where: (t) => t.googleEventId.equals("gym1")))!;
    expect((gym.busyOnly, gym.title, gym.memberId), (true, "", fake.me.id));
    final stove = (await Deadline.db.findFirstRow(session, where: (t) => t.googleEventId.equals("stove1")))!;
    expect((stove.title, stove.type), ("Przegląd pieca", DeadlineType.other));

    // 3. Both changed the dentist: Google wins and the row says what was overwritten.
    now = now.add(const Duration(seconds: 2));
    await CalendarEvent.db.updateRow(
      session,
      (await CalendarEvent.db.findById(session, dentist.id!))!.copyWith(title: "Dentysta (kontrola)", updatedAt: now),
    );
    google.put("primary", {...google.event("primary", googleIdOf(dentist.id!))!, "summary": "Dentysta – przełożony"});
    now = now.add(const Duration(seconds: 1));
    await sync();
    final merged = (await CalendarEvent.db.findById(session, dentist.id!))!;
    expect(merged.title, "Dentysta – przełożony");
    expect(merged.conflictNote, t.calendar.google.overwritten(parts: t.calendar.google.parts.title));

    // 4. Deleted in the app → deleted in Google; a deadline deleted in Google waits for confirmation.
    now = now.add(const Duration(seconds: 2));
    await CalendarEvent.db.deleteRow(session, furniture);
    google.put(home, {...google.event(home, googleIdOf(insurance.id!))!, "status": "cancelled"});
    await sync();
    expect(google.event(home, googleIdOf(furniture.id!))?["status"], "cancelled");
    final waiting = (await Deadline.db.findById(session, insurance.id!))!;
    expect(waiting.deletedInGoogleAt, now);
  });

  test("a deadline changed on both sides keeps Google's version and reports the app's", () async {
    final fake = await FakeHousehold.create();
    final google = FakeGoogleCalendar();
    final ref = fake.container().read(_ref);
    var now = DateTime.fromMillisecondsSinceEpoch(DateTime.now().millisecondsSinceEpoch, isUtc: true);
    Future<List<OverwrittenDeadline>> sync() => withClock(
      Clock.fixed(now),
      () => runGoogleCalendarSync(ref, google, email: "ja@example.com", active: _connected, onDeletesHeldBack: _ignore),
    );
    final insurance = await Deadline.db.insertRow(
      fake.session,
      Deadline(
        title: "OC auta",
        type: DeadlineType.carInsurance,
        dueOn: DateTime.utc(2027, 1, 15),
        repeat: DeadlineRepeat.yearly,
        createdAt: now,
      ),
    );
    expect(await sync(), isEmpty);
    final home = (await Household.db.findFirstRow(fake.session))!.googleCalendarId!;

    now = now.add(const Duration(seconds: 2));
    await Deadline.db.updateRow(
      fake.session,
      (await Deadline.db.findById(
        fake.session,
        insurance.id!,
      ))!.copyWith(dueOn: DateTime.utc(2027, 1, 10), updatedAt: now),
    );
    google.put(home, {
      ...google.event(home, googleIdOf(insurance.id!))!,
      "start": {"date": "2027-01-20"},
    });
    now = now.add(const Duration(seconds: 1));

    expect(await sync(), [(title: "OC auta", previousTitle: "OC auta", previousDay: DateTime(2027, 1, 10))]);
    expect((await Deadline.db.findById(fake.session, insurance.id!))!.dueOn, DateTime.utc(2027, 1, 20));
  });

  test("disconnecting during a run stops it: nothing more is sent or remembered", () async {
    final fake = await FakeHousehold.create();
    final google = FakeGoogleCalendar();
    final ref = fake.container().read(_ref);
    await CalendarEvent.db.insertRow(
      fake.session,
      CalendarEvent(
        title: "Dentysta",
        startsAt: DateTime.utc(2026, 12, 8, 9),
        allDay: false,
        memberId: fake.me.id,
        createdAt: DateTime.now().toUtc(),
      ),
    );
    var checks = 0;

    await runGoogleCalendarSync(
      ref,
      google,
      email: "ja@example.com",
      active: () => ++checks < 3,
      onDeletesHeldBack: _ignore,
    );

    expect(google.calendars["primary"], isEmpty);
    expect((await SharedPreferences.getInstance()).getString(GoogleCalendarConfig.knownKey), isNull);
  });

  test("moving to another household leaves the previous one's events in Google", () async {
    final fake = await FakeHousehold.create();
    final google = FakeGoogleCalendar();
    final ref = fake.container().read(_ref);
    ref.read(syncStatusProvider.notifier).report(SyncStatus.synced);
    final session = fake.session;
    final now = DateTime.now().toUtc();
    final event = await CalendarEvent.db.insertRow(
      session,
      CalendarEvent(title: "Odbiór komody", startsAt: DateTime.utc(2026, 12, 9, 15), allDay: false, createdAt: now),
    );
    await runGoogleCalendarSync(ref, google, email: "ja@example.com", active: _connected, onDeletesHeldBack: _ignore);
    final old = (await Household.db.findFirstRow(session))!;
    final home = old.googleCalendarId!;
    expect(google.event(home, googleIdOf(event.id!))?["summary"], "Odbiór komody");

    // After leaving, the previous household's rows are gone from this phone and another household is there.
    await CalendarEvent.db.deleteRow(session, event);
    await Household.db.deleteRow(session, old);
    await Household.db.insertRow(session, Household(name: "Nowy dom", createdAt: now));
    await runGoogleCalendarSync(ref, google, email: "ja@example.com", active: _connected, onDeletesHeldBack: _ignore);

    expect(google.event(home, googleIdOf(event.id!))?["status"], isNot("cancelled"));
    expect((await Household.db.findFirstRow(session))!.googleCalendarId, isNot(home));
  });

  test("the partner's account gets access to Dom once their e-mail is known", () async {
    final fake = await FakeHousehold.create();
    final google = FakeGoogleCalendar();
    final ref = fake.container().read(_ref);
    await Member.db.updateRow(fake.session, fake.partner.copyWith(googleEmail: "Ola@Example.com"));

    await runGoogleCalendarSync(ref, google, email: "ja@example.com", active: _connected, onDeletesHeldBack: _ignore);

    final home = (await Household.db.findFirstRow(fake.session))!.googleCalendarId!;
    expect(google.acl[home], {"ola@example.com"});
  });

  test("an expired sync token reads the calendar again", () async {
    final fake = await FakeHousehold.create();
    final google = FakeGoogleCalendar();
    final ref = fake.container().read(_ref);
    Future<void> sync() =>
        runGoogleCalendarSync(ref, google, email: "ja@example.com", active: _connected, onDeletesHeldBack: _ignore);

    await sync();
    google
      ..put("primary", {
        "id": "fromgoogle1",
        "summary": "Fryzjer",
        "start": {"dateTime": "2026-12-10T10:00:00Z"},
        "end": {"dateTime": "2026-12-10T11:00:00Z"},
      })
      ..expireToken = true;
    await sync();

    final pulled = await CalendarEvent.db.findFirstRow(
      fake.session,
      where: (t) => t.googleEventId.equals("fromgoogle1"),
    );
    expect(pulled?.title, "Fryzjer");
  });

  test("an event Google refuses does not hold back the others, and Google's own events are updated", () async {
    final fake = await FakeHousehold.create();
    final google = FakeGoogleCalendar()..refused.add("Zepsute");
    final ref = fake.container().read(_ref);
    var now = DateTime.fromMillisecondsSinceEpoch(DateTime.now().millisecondsSinceEpoch, isUtc: true);
    Future<void> sync() => withClock(
      Clock.fixed(now),
      () => runGoogleCalendarSync(ref, google, email: "ja@example.com", active: _connected, onDeletesHeldBack: _ignore),
    );
    Future<CalendarEvent> add(String title) => CalendarEvent.db.insertRow(
      fake.session,
      CalendarEvent(
        title: title,
        startsAt: DateTime.utc(2026, 12, 8, 9),
        allDay: false,
        memberId: fake.me.id,
        createdAt: now,
      ),
    );
    // Ids Google gives itself are not ones it lets the app insert.
    google.put("primary", {
      "id": "abc_R20261208T090000",
      "summary": "Joga",
      "start": {"dateTime": "2026-12-10T18:00:00Z"},
    });
    final broken = await add("Zepsute");
    final dentist = await add("Dentysta");

    await sync();
    expect(google.event("primary", googleIdOf(dentist.id!))?["summary"], "Dentysta");
    expect((await CalendarEvent.db.findById(fake.session, broken.id!))!.googleSyncedAt, isNull);

    now = now.add(const Duration(seconds: 2));
    final yoga = (await CalendarEvent.db.findFirstRow(fake.session, where: (t) => t.title.equals("Joga")))!;
    await CalendarEvent.db.updateRow(fake.session, yoga.copyWith(title: "Joga z Olą", updatedAt: now));
    google.refused.clear();
    await sync();
    expect(google.event("primary", "abc_R20261208T090000")?["summary"], "Joga z Olą");
    expect(google.event("primary", googleIdOf(broken.id!))?["summary"], "Zepsute");
  });
}
