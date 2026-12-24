import "dart:typed_data";

import "package:domownik_client/domownik_client.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";

import "../../../i18n/strings.g.dart";
import "../../../providers/household_provider.dart";
import "../../../providers/sync_session_provider.dart";
import "../../../utils/dates.dart";
import "../../../utils/expense_currency.dart";
import "../../../utils/month_key.dart";
import "../../../utils/settlement_correction.dart";
import "../utils/settlement_xlsx.dart";

part "settlement_exporter.g.dart";

/// Builds the spreadsheet of a range of months, open or closed.
@Riverpod(keepAlive: true)
class SettlementExporter extends _$SettlementExporter {
  @override
  void build() {}

  /// The months [from]..[to] ("2026-01".."2026-11", in either order, the same one for a single month) as one workbook,
  /// with the correction from [rangeCorrection].
  Future<Uint8List> rangeXlsx(String from, String to) async {
    final (first, last) = from.compareTo(to) <= 0 ? (from, to) : (to, from);
    final session = await ref.read(syncSessionProvider.future);
    final household = await ref.read(householdStateProvider.future);
    final end = storeDay(monthStart(shiftMonth(last, 1)));
    final all = zlotyExpenses(await Expense.db.find(session, where: (t) => t.spentOn < end, orderBy: (t) => t.spentOn))
        .toList();
    final settlements = await Settlement.db.find(session);
    final firstDay = storeDay(monthStart(first));
    return settlementXlsx(
      title: first == last
          ? t.settlement.export.title(month: formatMonthYear(monthStart(first)))
          : t.settlement.export.monthsTitle(
              from: formatMonthYear(monthStart(first)),
              to: formatMonthYear(monthStart(last)),
            ),
      expenses: all.where((expense) => !expense.spentOn.isBefore(firstDay)).toList(),
      correctionA: rangeCorrection(
        first: first,
        last: last,
        settlements: settlements,
        expenses: all,
        slotOf: household.slotOf,
      ),
      household: household,
    );
  }
}
