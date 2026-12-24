import "package:domownik_client/domownik_client.dart";

import "../../../models/person_slot.dart";
import "../../../utils/expense_split.dart";

/// An expense and its receipt lines split by another household ratio.
typedef ReratioedExpense = ({Expense expense, List<ExpenseItem> items});

/// [expense] with its [items] when what it splits by the household ratio goes by [to] instead of [from]. Null when
/// nothing in it changes, also when somebody split it differently: its shares are then not what [from] gives.
ReratioedExpense? withHouseholdRatio(
  Expense expense,
  List<ExpenseItem> items, {
  required int from,
  required int to,
  required PersonSlot? payer,
}) {
  Shares? again(Shares saved) {
    Shares by(int ratioA) =>
        splitAmount(amount: saved.a + saved.b, split: SplitKind.household, ratioA: ratioA, payer: payer);
    return by(from) == saved ? by(to) : null;
  }

  final saved = (a: expense.shareA, b: expense.shareB);
  switch (expense.split) {
    case SplitKind.onlyA || SplitKind.onlyB || SplitKind.custom:
      return null;
    case SplitKind.household:
      final shares = again(saved);
      if (shares == null || shares == saved) return null;
      return (expense: expense.copyWith(shareA: shares.a, shareB: shares.b), items: items);
    case SplitKind.items:
      var listed = (a: 0, b: 0);
      var total = (a: 0, b: 0);
      final lines = <ExpenseItem>[];
      for (final item in items) {
        final line = (a: item.shareA, b: item.shareB);
        final shares = item.split == SplitKind.household ? again(line) : line;
        if (shares == null) return null;
        listed = (a: listed.a + line.a, b: listed.b + line.b);
        total = (a: total.a + shares.a, b: total.b + shares.b);
        lines.add(shares == line ? item : item.copyWith(shareA: shares.a, shareB: shares.b));
      }
      // What the lines leave is shared.
      final rest = again((a: saved.a - listed.a, b: saved.b - listed.b));
      if (rest == null) return null;
      total = (a: total.a + rest.a, b: total.b + rest.b);
      if (total == saved) return null;
      return (expense: expense.copyWith(shareA: total.a, shareB: total.b), items: lines);
  }
}
