import "dart:typed_data";

import "package:domownik_client/domownik_client.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";

import "../../../i18n/strings.g.dart";
import "../../../providers/household_provider.dart";
import "../../../providers/sync_session_provider.dart";
import "../../../utils/dates.dart";
import "../../../utils/month_key.dart";
import "../utils/settlement_correction.dart";
import "../utils/settlement_csv.dart";
import "../utils/settlement_math.dart";
import "../utils/settlement_xlsx.dart";

part "settlement_exporter.g.dart";

/// Builds the spreadsheet of a range of months, open or closed.
@riverpod
class SettlementExporter extends _$SettlementExporter {
  @override
  void build() {}

  /// CSV of the months [from]..[to] ("2026-01".."2026-11"), in either order.
  Future<String> rangeCsv(String from, String to) async {
    final (first, last) = from.compareTo(to) <= 0 ? (from, to) : (to, from);
    final session = await ref.read(syncSessionProvider.future);
    final household = await ref.read(householdStateProvider.future);
    final end = storeDay(monthStart(shiftMonth(last, 1)));
    final all = await Expense.db.find(session, where: (t) => t.spentOn < end, orderBy: (t) => t.spentOn);
    final settlements = await Settlement.db.find(session);
    final byMonth = <String, List<Expense>>{};
    for (final expense in all) {
      byMonth.putIfAbsent(monthKey(readDay(expense.spentOn)), () => []).add(expense);
    }
    final months = <ExportMonth>[];
    for (var month = first; month.compareTo(last) <= 0; month = shiftMonth(month, 1)) {
      final start = storeDay(monthStart(month));
      final settlement = settlements.where((settlement) => settlement.month == month).firstOrNull;
      months.add((
        month: month,
        breakdown: MonthBreakdown.of(byMonth[month] ?? const [], household.slotOf),
        // A closed month shows what it carried; an open one what it would carry now.
        correctionA: settlement == null
            ? pendingCorrection(
                month: month,
                settlements: settlements,
                earlierExpenses: all.where((expense) => expense.spentOn.isBefore(start)),
                slotOf: household.slotOf,
              )
            : settlement.correctionA ?? 0,
        settlement: settlement,
      ));
    }
    final firstDay = storeDay(monthStart(first));
    return settlementRangeCsv(
      fromName: formatMonthYear(monthStart(first)),
      toName: formatMonthYear(monthStart(last)),
      months: months,
      expenses: all.where((expense) => !expense.spentOn.isBefore(firstDay)).toList(),
      household: household,
    );
  }

  /// The same months as [rangeCsv], as one workbook. The summary sums every month's correction.
  Future<Uint8List> rangeXlsx(String from, String to) async {
    final (first, last) = from.compareTo(to) <= 0 ? (from, to) : (to, from);
    final session = await ref.read(syncSessionProvider.future);
    final household = await ref.read(householdStateProvider.future);
    final end = storeDay(monthStart(shiftMonth(last, 1)));
    final all = await Expense.db.find(session, where: (t) => t.spentOn < end, orderBy: (t) => t.spentOn);
    final settlements = await Settlement.db.find(session);
    final firstDay = storeDay(monthStart(first));
    var correction = 0;
    for (var month = first; month.compareTo(last) <= 0; month = shiftMonth(month, 1)) {
      final start = storeDay(monthStart(month));
      final settlement = settlements.where((settlement) => settlement.month == month).firstOrNull;
      correction += settlement == null
          ? pendingCorrection(
              month: month,
              settlements: settlements,
              earlierExpenses: all.where((expense) => expense.spentOn.isBefore(start)),
              slotOf: household.slotOf,
            )
          : settlement.correctionA ?? 0;
    }
    return settlementXlsx(
      title: t.settlement.export.monthsTitle(
        from: formatMonthYear(monthStart(first)),
        to: formatMonthYear(monthStart(last)),
      ),
      expenses: all.where((expense) => !expense.spentOn.isBefore(firstDay)).toList(),
      correctionA: correction,
      household: household,
    );
  }
}
