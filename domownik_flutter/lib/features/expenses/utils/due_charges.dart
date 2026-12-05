import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";

import "../../../utils/month_key.dart";

/// The day [charge] falls on in [month], moved to the last day of shorter months (31 → 28 February).
DateTime chargeDay(RecurringCharge charge, String month) {
  final start = monthStart(month);
  final lastDay = DateTime(start.year, start.month + 1, 0).day;
  return DateTime(start.year, start.month, charge.dayOfMonth.clamp(1, lastDay));
}

/// Active charges whose day in [today]'s month has come and which have no expense for that month yet.
List<RecurringCharge> dueCharges(IList<RecurringCharge> charges, DateTime today) {
  final month = monthKey(today);
  return charges
      .where((charge) => charge.active && charge.lastCreatedMonth != month && !chargeDay(charge, month).isAfter(today))
      .toList();
}
