import "package:domownik_client/domownik_client.dart";

import "../../../i18n/strings.g.dart";
import "../../../models/household_state.dart";
import "../../../utils/dates.dart";
import "../../../utils/expense_labels.dart";
import "../../../utils/money.dart";
import "settlement_math.dart";

/// The month as CSV for a spreadsheet: every expense, then the breakdown and the balance. Polish Excel reads
/// ";" with decimal commas, English "," with dots; the byte order mark makes it read UTF-8.
String settlementCsv({
  required String monthName,
  required List<Expense> expenses,
  required MonthBreakdown breakdown,
  required int balanceA,
  required HouseholdState? household,
}) {
  final separator = LocaleSettings.currentLocale == AppLocale.pl ? ";" : ",";
  final labels = t.settlement.export;
  final a = household?.memberBySlot(MemberSlot.a)?.name ?? "A";
  final b = household?.memberBySlot(MemberSlot.b)?.name ?? "B";
  String money(int grosze) => formatMoneyInput(grosze);
  String cell(String value) {
    final needsQuotes = value.contains(separator) || value.contains('"') || value.contains("\n");
    return needsQuotes ? '"${value.replaceAll('"', '""')}"' : value;
  }

  String row(List<String> cells) => cells.map(cell).join(separator);
  String split(SplitKind kind) => switch (kind) {
    SplitKind.household => labels.splitShared,
    SplitKind.onlyA => labels.splitOnly(name: a),
    SplitKind.onlyB => labels.splitOnly(name: b),
    SplitKind.custom => labels.splitCustom,
    SplitKind.items => labels.splitItems,
  };

  final lines = [
    row([labels.title(month: monthName)]),
    "",
    row([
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
    "",
    row(["", a, b]),
    row([labels.paid, money(breakdown.paidShared.a), money(breakdown.paidShared.b)]),
    row([labels.shareOfShared, money(breakdown.shareShared.a), money(breakdown.shareShared.b)]),
    row([labels.forOther, money(breakdown.forOther.a), money(breakdown.forOther.b)]),
    row([labels.balance, money(balanceA), money(-balanceA)]),
    row([labels.joint, money(breakdown.joint.amount)]),
  ];
  return "﻿${lines.join("\r\n")}\r\n";
}
