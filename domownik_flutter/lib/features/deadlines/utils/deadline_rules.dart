import "package:domownik_client/domownik_client.dart";

import "../../../config/deadlines_config.dart";
import "../../../utils/dates.dart";
import "../../../utils/deadline_labels.dart";

/// When a repeating deadline comes back after being dealt with; null for a one-off. 29 February moves to the 28th in a
/// common year, and one that [startedOnLeapDay] goes back to the 29th in the next leap year.
DateTime? nextDeadline(DateTime dueOn, DeadlineRepeat repeat, {bool startedOnLeapDay = false}) {
  final years = switch (repeat) {
    DeadlineRepeat.once => null,
    DeadlineRepeat.yearly => 1,
    DeadlineRepeat.everyTwoYears => 2,
  };
  if (years == null) return null;
  final day = startedOnLeapDay ? DateTime.utc(dueOn.year + years, DateTime.february, _leapDay) : null;
  if (day != null && day.month == DateTime.february) return day;
  return storeDay(addMonths(dueOn, years * DateTime.monthsPerYear));
}

const _leapDay = 29;

/// The last 29 February before [dueOn] when that is 28 February of a common year, null for any other day.
DateTime? leapDayBefore(DateTime dueOn) {
  if (dueOn.month != DateTime.february || dueOn.day != _leapDay - 1) return null;
  for (var year = dueOn.year; ; year--) {
    final day = DateTime.utc(year, DateTime.february, _leapDay);
    if (day.month == DateTime.february) return year == dueOn.year ? null : day;
  }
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

enum DeadlineGroup { overdue, week, soon, later }

/// Overdue, the next 7 days, then the next ~2 months, then the rest.
DeadlineGroup deadlineGroup(Deadline deadline) => switch (daysFromToday(readDay(deadline.dueOn))) {
  < 0 => DeadlineGroup.overdue,
  <= deadlineWarningDays => DeadlineGroup.week,
  <= DeadlinesConfig.soonDays => DeadlineGroup.soon,
  _ => DeadlineGroup.later,
};
