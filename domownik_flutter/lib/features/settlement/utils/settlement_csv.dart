import "package:domownik_client/domownik_client.dart";

import "../../../i18n/strings.g.dart";
import "../../../models/household_state.dart";
import "../../../utils/dates.dart";
import "../../../utils/expense_labels.dart";
import "../../../utils/money.dart";
import "../../../utils/month_key.dart";
import "settlement_math.dart";

/// One month of a multi-month export: its breakdown, the correction it carries and its closed settlement.
typedef ExportMonth = ({String month, MonthBreakdown breakdown, int correctionA, Settlement? settlement});

/// The month as CSV for a spreadsheet: every expense, then the breakdown and the balance. Polish Excel reads
/// ";" with decimal commas, English "," with dots; the byte order mark makes it read UTF-8.
String settlementCsv({
  required String monthName,
  required List<Expense> expenses,
  required MonthBreakdown breakdown,
  required int correctionA,
  required int balanceA,
  required HouseholdState? household,
}) {
  final csv = _Csv(household);
  final labels = t.settlement.export;
  return csv.file([
    csv.row([labels.title(month: monthName)]),
    "",
    ...csv.expenses(expenses),
    "",
    csv.row(["", csv.a, csv.b]),
    csv.row([labels.paid, csv.money(breakdown.paidShared.a), csv.money(breakdown.paidShared.b)]),
    csv.row([labels.shareOfShared, csv.money(breakdown.shareShared.a), csv.money(breakdown.shareShared.b)]),
    csv.row([labels.forOther, csv.money(breakdown.forOther.a), csv.money(breakdown.forOther.b)]),
    if (correctionA != 0) csv.row([labels.correction, csv.money(correctionA), csv.money(-correctionA)]),
    csv.row([labels.balance, csv.money(balanceA), csv.money(-balanceA)]),
    csv.row([labels.joint, csv.money(breakdown.joint.amount)]),
  ]);
}

/// Several months: one summary row per month (closed months with their frozen balance), then every expense.
String settlementRangeCsv({
  required String fromName,
  required String toName,
  required List<ExportMonth> months,
  required List<Expense> expenses,
  required HouseholdState household,
}) {
  final csv = _Csv(household);
  final labels = t.settlement.export;
  String amounts(PerPerson values) => [csv.money(values.a), csv.money(values.b)].map(csv.cell).join(csv.separator);
  return csv.file([
    csv.row([labels.monthsTitle(from: fromName, to: toName)]),
    "",
    csv.row([
      labels.month,
      labels.status,
      "${labels.paid}: ${csv.a}",
      "${labels.paid}: ${csv.b}",
      "${labels.shareOfShared}: ${csv.a}",
      "${labels.shareOfShared}: ${csv.b}",
      "${labels.forOther}: ${csv.a}",
      "${labels.forOther}: ${csv.b}",
      labels.correction,
      labels.balance,
      labels.joint,
    ]),
    for (final month in months)
      [
        csv.row([month.month, if (month.settlement == null) labels.statusOpen else labels.statusClosed]),
        amounts(month.breakdown.paidShared),
        amounts(month.breakdown.shareShared),
        amounts(month.breakdown.forOther),
        csv.row([
          csv.money(month.correctionA),
          csv.money(month.settlement?.balanceA ?? month.breakdown.balanceA + month.correctionA),
          csv.money(month.breakdown.joint.amount),
        ]),
      ].join(csv.separator),
    "",
    ...csv.expenses(expenses, withMonth: true),
  ]);
}

class _Csv {
  _Csv(this.household)
    : separator = LocaleSettings.currentLocale == AppLocale.pl ? ";" : ",",
      a = household?.memberBySlot(MemberSlot.a)?.name ?? "A",
      b = household?.memberBySlot(MemberSlot.b)?.name ?? "B";

  final HouseholdState? household;
  final String separator;
  final String a;
  final String b;

  String money(int grosze) => formatMoneyInput(grosze);

  String cell(String value) {
    final needsQuotes = value.contains(separator) || value.contains('"') || value.contains("\n");
    return needsQuotes ? '"${value.replaceAll('"', '""')}"' : value;
  }

  String row(List<String> cells) => cells.map(cell).join(separator);

  String split(SplitKind kind) {
    final labels = t.settlement.export;
    return switch (kind) {
      SplitKind.household => labels.splitShared,
      SplitKind.onlyA => labels.splitOnly(name: a),
      SplitKind.onlyB => labels.splitOnly(name: b),
      SplitKind.custom => labels.splitCustom,
      SplitKind.items => labels.splitItems,
    };
  }

  List<String> expenses(List<Expense> expenses, {bool withMonth = false}) {
    final labels = t.settlement.export;
    return [
      row([
        if (withMonth) labels.month,
        labels.date,
        labels.what,
        labels.store,
        labels.category,
        labels.payer,
        labels.split,
        labels.amount,
        labels.share(name: a),
        labels.share(name: b),
      ]),
      for (final expense in expenses)
        row([
          if (withMonth) monthKey(readDay(expense.spentOn)),
          formatDay(readDay(expense.spentOn)),
          expense.title,
          expense.store ?? "",
          expenseCategoryName(expense.category),
          household?.memberById(expense.payerId)?.name ?? labels.joint,
          split(expense.split),
          money(expense.amount),
          money(expense.shareA),
          money(expense.shareB),
        ]),
    ];
  }

  String file(List<String> lines) => "﻿${lines.join("\r\n")}\r\n";
}
