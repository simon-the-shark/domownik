import "package:domownik_client/domownik_client.dart";

import "../../../config/household_config.dart";
import "../../../i18n/strings.g.dart";
import "../../../models/household_state.dart";
import "../../../utils/expense_labels.dart";
import "../../../utils/format_ratio.dart";

/// "Rossmann · tylko Ola · Kosmetyki": what a split scheme sets.
String schemeSummary({
  required String? store,
  required SplitKind split,
  required int? customRatioA,
  required ExpenseCategory? category,
  required HouseholdState? household,
}) {
  final labels = t.expenses.row;
  final a = household?.memberBySlot(MemberSlot.a)?.name ?? "A";
  final b = household?.memberBySlot(MemberSlot.b)?.name ?? "B";
  return [
    ?store,
    switch (split) {
      SplitKind.household => t.expenses.ratios.byHousehold,
      SplitKind.onlyA => labels.only(name: a),
      SplitKind.onlyB => labels.only(name: b),
      SplitKind.custom => labels.custom(ratio: formatRatio(customRatioA ?? HouseholdConfig.defaultRatioA)),
      SplitKind.items => labels.items,
    },
    if (category != null) expenseCategoryName(category),
  ].join(" · ");
}
