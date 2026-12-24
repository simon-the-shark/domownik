import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";

import "../../../utils/dates.dart";
import "../../../utils/month_key.dart";

/// The day [charge] falls on in [month], moved to the last day of shorter months (31 → 28 February).
DateTime chargeDay(RecurringCharge charge, String month) {
  final start = monthStart(month);
  final lastDay = DateTime(start.year, start.month + 1, 0).day;
  return DateTime(start.year, start.month, charge.dayOfMonth.clamp(1, lastDay));
}

/// A charge waiting to be added for `month` ("2026-12").
typedef DueCharge = ({RecurringCharge charge, String month});

/// Active charges whose day has come and which have no expense for that month yet: last month's when it was missed,
/// else this month's. A charge created after its day of last month starts with this one.
List<DueCharge> dueCharges(IList<RecurringCharge> charges, DateTime today) {
  final month = monthKey(today);
  final previous = shiftMonth(month, -1);
  bool isDue(RecurringCharge charge, String month) =>
      !isChargeDone(charge, month) && !chargeDay(charge, month).isAfter(today);
  bool existed(RecurringCharge charge) => !readDay(charge.createdAt.toLocal()).isAfter(chargeDay(charge, previous));
  return [
    for (final charge in charges)
      if (charge.active)
        if (isDue(charge, previous) && existed(charge))
          (charge: charge, month: previous)
        else if (isDue(charge, month))
          (charge: charge, month: month),
  ];
}

/// Whether [charge] was added or skipped for [month] or a later one.
bool isChargeDone(RecurringCharge charge, String month) => (charge.lastCreatedMonth ?? "").compareTo(month) >= 0;

/// The id of the expense of [chargeId] for [month]: the same on both phones, so a charge added on both before they sync
/// is one expense.
UuidValue chargeExpenseId(UuidValue chargeId, String month) => const Uuid().v5obj(chargeId.uuid, month);
