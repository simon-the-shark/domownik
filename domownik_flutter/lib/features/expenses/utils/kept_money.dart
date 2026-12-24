import "package:domownik_client/domownik_client.dart";

import "../../../config/household_config.dart";
import "../../../models/person_slot.dart";
import "../../../utils/expense_split.dart";
import "../models/expense_draft.dart";
import "entered_split.dart";

/// What of a saved expense's money stays as it was while the expense is edited. `amount`: nothing it comes from
/// changed, so a converted one needs no new exchange rate. `split`: the shares and receipt lines stay too. `ratioA`:
/// person A's share for "Wspólne" in this expense.
typedef KeptMoney = ({bool amount, bool split, int ratioA});

/// Compares the form ([now], with the amount and the parts typed the same or not) with the one opened ([before]). A
/// saved expense stays split as it was: with its own ratio, not the one the household has ([ratioOf]) today.
KeptMoney keptMoney({
  required Expense expense,
  required List<ExpenseItem> items,
  required ExpenseDraft before,
  required ExpenseDraft now,
  required bool sameAmount,
  required bool sameParts,
  required int Function(ExpenseCategory category) ratioOf,
}) {
  final current = ratioOf(now.category);
  final sameRatio = current == ratioOf(before.category);
  final amount =
      sameAmount &&
      now.currency == before.currency &&
      now.converted == before.converted &&
      (!now.converted || now.day == before.day);
  final byRatio = now.split == SplitKind.household || now.split == SplitKind.items;
  final split =
      amount &&
      sameParts &&
      now.payerId == before.payerId &&
      now.split == before.split &&
      now.lines == before.lines &&
      (now.split != SplitKind.custom ||
          (now.customRatioA == before.customRatioA && now.amountsMode == before.amountsMode)) &&
      (!byRatio || sameRatio);
  return (amount: amount, split: split, ratioA: sameRatio ? savedRatioA(expense, items, current: current) : current);
}

/// Person A's share for what [expense] splits by the household ratio, as it was when it was saved. [current] when it
/// gives the same shares (a small amount fits several ratios) or when nothing in it was split that way.
int savedRatioA(Expense expense, List<ExpenseItem> items, {required int current}) {
  int sum(int Function(ExpenseItem item) part) => items.fold(0, (total, item) => total + part(item));
  final parts = <Shares>[
    if (expense.split == SplitKind.household) (a: expense.shareA, b: expense.shareB),
    if (expense.split == SplitKind.items) ...[
      // What the lines leave is shared.
      (a: expense.shareA - sum((item) => item.shareA), b: expense.shareB - sum((item) => item.shareB)),
      for (final item in items)
        if (item.split == SplitKind.household) (a: item.shareA, b: item.shareB),
    ],
  ]..sort((x, y) => (y.a + y.b).compareTo(x.a + x.b));
  final largest = parts.firstOrNull;
  if (largest == null || largest.a + largest.b <= 0) return current;
  final amount = largest.a + largest.b;
  final fits = PersonSlot.values.any(
    (payer) => splitAmount(amount: amount, split: SplitKind.custom, ratioA: current, payer: payer) == largest,
  );
  return fits ? current : roundToRatioStep(largest.a * HouseholdConfig.ratioScale / amount);
}
