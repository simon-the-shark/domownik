import "package:domownik_client/domownik_client.dart";

import "../config/reminder_config.dart";
import "../i18n/strings.g.dart";
import "../models/reminder.dart";
import "dates.dart";
import "month_key.dart";
import "trading_sundays.dart";

/// What a reminder shown [daysLeft] days before [deadline] says (negative: after it).
String deadlineReminderBody(Deadline deadline, {required int daysLeft}) {
  final day = formatDay(readDay(deadline.dueOn));
  return daysLeft < 0
      ? t.reminders.deadlineOverdue(day: day)
      : t.reminders.deadline(
          when: t.common.inDays(n: daysLeft),
          day: day,
        );
}

/// Every reminder this phone should show, soonest first: deadlines, prescriptions, purchases and changes of
/// diabetes supplies, expiring medicines and settling the month. Items of the other person are left to their phone.
List<Reminder> plannedReminders({
  required Iterable<Deadline> deadlines,
  required Iterable<Medicine> medicines,
  required UuidValue? me,
  required DateTime now,
  required Iterable<int> Function(Deadline deadline) deadlineDays,
  required int shoppingItems,
}) {
  final r = t.reminders;
  bool mine(UuidValue? owner) => owner == null || owner == me;
  final planned = <Reminder>[];

  void on(DateTime stored, int daysBefore, String title, String body, {String? deadlineId, int? hour}) {
    final day = readDay(stored);
    final at = DateTime(day.year, day.month, day.day - daysBefore, hour ?? ReminderConfig.hour);
    if (at.isAfter(now)) planned.add((at: at, title: title, body: body, deadlineId: deadlineId));
  }

  String inDays(int days) => t.common.inDays(n: days);

  for (final deadline in deadlines) {
    if (deadline.doneAt != null || !mine(deadline.memberId)) continue;
    for (final days in deadlineDays(deadline)) {
      on(
        deadline.dueOn,
        days,
        deadline.title,
        deadlineReminderBody(deadline, daysLeft: days),
        deadlineId: deadline.id?.uuid,
      );
    }
  }

  for (final medicine in medicines) {
    if (!mine(medicine.memberId)) continue;
    final name = medicine.name;
    if (medicine.expiresOn case final expires?) {
      on(expires, ReminderConfig.expiryDaysBefore, name, r.expiry(day: formatDay(readDay(expires))));
    }
    if (medicine.kind == MedicineKind.medicine) continue;
    if (medicine.prescriptionExpiresOn case final ends?) {
      for (final days in ReminderConfig.prescriptionDaysBefore) {
        on(ends, days, r.prescriptionTitle(name: name), r.prescription(day: formatDay(readDay(ends))));
      }
    }
    if (medicine.nextPurchaseOn case final next?) {
      on(
        next,
        ReminderConfig.purchaseDaysBefore,
        r.purchaseTitle(name: name, when: inDays(ReminderConfig.purchaseDaysBefore)),
        r.purchase,
      );
      on(next, 0, r.purchaseTitle(name: name, when: inDays(0)), r.purchase);
    }
    if ((medicine.inUseSince, medicine.wearDays) case (final since?, final wear?) when wear > 0) {
      final day = readDay(since);
      on(storeDay(DateTime(day.year, day.month, day.day + wear)), 0, r.changeTitle(name: name), r.change);
    }
  }

  final month = monthKey(now);
  on(
    storeDay(monthStart(shiftMonth(month, 1))),
    0,
    r.settlementTitle(month: formatMonthYear(monthStart(month))),
    r.settlement,
  );

  if (medicines.any((medicine) => medicine.kind == MedicineKind.medicine)) {
    for (final year in [now.year, now.year + 1]) {
      for (final month in ReminderConfig.reviewMonths) {
        on(DateTime.utc(year, month), 0, r.reviewTitle, r.review);
      }
    }
  }

  if (shoppingItems >= ReminderConfig.fullListItems) {
    var closed = nextClosedSunday(dateOnly(now));
    if (!DateTime(
      closed.friday.year,
      closed.friday.month,
      closed.friday.day,
      ReminderConfig.shoppingHour,
    ).isAfter(now)) {
      closed = nextClosedSunday(closed.sunday);
    }
    on(storeDay(closed.friday), 0, r.sundayTitle, r.sunday(n: shoppingItems), hour: ReminderConfig.shoppingHour);
  }

  planned.sort((a, b) => a.at.compareTo(b.at));
  return planned.take(ReminderConfig.maxScheduled).toList();
}
