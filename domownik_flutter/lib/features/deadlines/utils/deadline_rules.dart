import "package:domownik_client/domownik_client.dart";

import "../../../utils/dates.dart";
import "../../../utils/deadline_labels.dart";

/// When a repeating deadline comes back after being dealt with; null for a one-off.
DateTime? nextDeadline(DateTime dueOn, DeadlineRepeat repeat) => switch (repeat) {
  DeadlineRepeat.once => null,
  DeadlineRepeat.yearly => _addYears(dueOn, 1),
  DeadlineRepeat.everyTwoYears => _addYears(dueOn, 2),
};

/// 29 February moves to 28 February in a common year.
DateTime _addYears(DateTime day, int years) {
  final lastDay = DateTime.utc(day.year + years, day.month + 1, 0).day;
  return DateTime.utc(day.year + years, day.month, day.day > lastDay ? lastDay : day.day);
}

/// How often a deadline of [type] usually comes back, until the person picks it. An ID, a warranty, a lease or a bill
/// ends once, on its date; a new one gets a date of its own.
DeadlineRepeat usualRepeat(DeadlineType? type) => switch (type) {
  DeadlineType.idCard ||
  DeadlineType.passport ||
  DeadlineType.drivingLicence ||
  DeadlineType.warranty ||
  DeadlineType.lease ||
  DeadlineType.invoice => DeadlineRepeat.once,
  _ => DeadlineRepeat.yearly,
};

enum DeadlineGroup { week, soon, later }

/// Overdue and the next 7 days, then the next ~2 months, then the rest.
DeadlineGroup deadlineGroup(Deadline deadline) => switch (daysFromToday(readDay(deadline.dueOn))) {
  <= deadlineWarningDays => DeadlineGroup.week,
  <= _soonDays => DeadlineGroup.soon,
  _ => DeadlineGroup.later,
};

const _soonDays = 60;
