import "package:domownik/config/reminder_config.dart";
import "package:domownik/i18n/strings.g.dart";
import "package:domownik/utils/reminders.dart";
import "package:domownik_client/domownik_client.dart";
import "package:flutter_test/flutter_test.dart";

final _me = UuidValue.fromString("01900000-0000-7000-8000-0000000000a1");
final _partner = UuidValue.fromString("01900000-0000-7000-8000-0000000000b1");
final _created = DateTime.utc(2026);

Deadline _deadline(String title, DateTime due, {UuidValue? member, DateTime? doneAt}) => Deadline(
  title: title,
  type: DeadlineType.carInsurance,
  dueOn: due,
  memberId: member,
  repeat: DeadlineRepeat.yearly,
  doneAt: doneAt,
  createdAt: _created,
);

void main() {
  test("deadlines 30, 7 and 1 day before at 9:00; only future ones and not the partner's", () {
    final now = DateTime(2026, 12, 5, 12);
    final planned = plannedReminders(
      deadlines: [
        _deadline("OC", DateTime.utc(2027, 1, 10)),
        _deadline("Paszport Oli", DateTime.utc(2027, 1, 20), member: _partner),
        _deadline("Załatwione", DateTime.utc(2027, 1, 12), doneAt: DateTime.utc(2026, 12)),
      ],
      medicines: const [],
      me: _me,
      now: now,
      deadlineDays: (_) => ReminderConfig.deadlineDaysBefore,
      shoppingItems: 0,
    );
    final oc = planned.where((reminder) => reminder.title == "OC").map((reminder) => reminder.at);
    expect(oc, [DateTime(2026, 12, 11, 9), DateTime(2027, 1, 3, 9), DateTime(2027, 1, 9, 9)]);
    expect(planned.where((reminder) => reminder.title.startsWith("Paszport")), isEmpty);
    expect(planned.where((reminder) => reminder.title == "Załatwione"), isEmpty);
    // Settling December on 1 January.
    expect(
      planned.where((reminder) => reminder.title == t.reminders.settlementTitle(month: "grudzień 2026")).single.at,
      DateTime(2027, 1, 1, 9),
    );
    expect(planned.map((reminder) => reminder.at).toList(), [...planned.map((reminder) => reminder.at)]..sort());
  });

  test("diabetes supplies: prescription, purchase, change; medicines 30 days before expiry", () {
    final now = DateTime(2026, 12, 5, 12);
    final planned = plannedReminders(
      deadlines: const [],
      medicines: [
        Medicine(
          name: "Sensory",
          kind: MedicineKind.diabetes,
          memberId: _me,
          prescriptionExpiresOn: DateTime.utc(2027, 2),
          nextPurchaseOn: DateTime.utc(2026, 12, 20),
          inUseSince: DateTime.utc(2026, 12),
          wearDays: 14,
          expiresOn: DateTime.utc(2027, 4),
          createdAt: _created,
        ),
        Medicine(name: "Apap", kind: MedicineKind.medicine, expiresOn: DateTime.utc(2027, 3), createdAt: _created),
      ],
      me: _me,
      now: now,
      deadlineDays: (_) => ReminderConfig.deadlineDaysBefore,
      shoppingItems: 0,
    );
    String titled(DateTime at) => planned.where((reminder) => reminder.at == at).map((r) => r.title).join("|");
    expect(titled(DateTime(2026, 12, 15, 9)), t.reminders.changeTitle(name: "Sensory"));
    expect(titled(DateTime(2026, 12, 17, 9)), t.reminders.purchaseTitle(name: "Sensory", when: "za 3 dni"));
    expect(titled(DateTime(2026, 12, 20, 9)), t.reminders.purchaseTitle(name: "Sensory", when: "dziś"));
    expect(titled(DateTime(2027, 1, 2, 9)), t.reminders.prescriptionTitle(name: "Sensory"));
    expect(titled(DateTime(2027, 1, 25, 9)), t.reminders.prescriptionTitle(name: "Sensory"));
    expect(titled(DateTime(2027, 1, 30, 9)), "Apap");
    expect(titled(DateTime(2027, 3, 2, 9)), "Sensory", reason: "its batch expires");
  });

  test("days set per deadline type, buttons on deadline reminders, the review and a closed Sunday", () {
    final now = DateTime(2026, 12, 5, 12);
    final planned = plannedReminders(
      deadlines: [_deadline("OC", DateTime.utc(2027, 1, 10))],
      medicines: [Medicine(name: "Apap", kind: MedicineKind.medicine, createdAt: _created)],
      me: _me,
      now: now,
      deadlineDays: (deadline) => deadline.type == DeadlineType.carInsurance ? const [14, 0] : const [],
      shoppingItems: 6,
    );
    final oc = planned.where((reminder) => reminder.title == "OC").toList();
    expect(oc.map((reminder) => reminder.at), [DateTime(2026, 12, 27, 9), DateTime(2027, 1, 10, 9)]);
    expect(planned.where((reminder) => reminder.title == t.reminders.reviewTitle).map((reminder) => reminder.at), [
      DateTime(2027, 4, 1, 9),
      DateTime(2027, 10, 1, 9),
    ]);
    // 6, 13 and 20 December are trading Sundays; 27 December is not.
    expect(
      planned.where((reminder) => reminder.title == t.reminders.sundayTitle).single.at,
      DateTime(2026, 12, 25, 16),
    );
  });
}
