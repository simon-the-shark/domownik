import "package:domownik_client/domownik_client.dart";

import "dates.dart";
import "expense_currency.dart";
import "month_key.dart";

String _key(String store) => store.trim().toLowerCase();

/// True when [expenses] already hold the same receipt: same store, day, amount and currency of the amount
/// (e.g. added by both).
bool isDuplicate({
  required String? store,
  required DateTime spentOn,
  required int amount,
  required String currency,
  required UuidValue? id,
  required Iterable<Expense> expenses,
}) {
  if (store == null || _key(store).isEmpty) return false;
  return expenses.any(
    (expense) =>
        (id == null || expense.id != id) &&
        expense.amount == amount &&
        expense.amountCurrency == currency &&
        expense.spentOn == spentOn &&
        _key(expense.store ?? "") == _key(store),
  );
}

/// Expenses in [expenses] that look like a second copy of an earlier one (counted once per extra copy).
int duplicateCount(List<Expense> expenses) => [
  for (final (index, expense) in expenses.indexed)
    if (_hasCopy(expense, expenses.take(index))) expense,
].length;

/// The expenses counted by [duplicateCount] together with the ones they copy, copies next to each other.
List<Expense> possibleDuplicates(List<Expense> expenses) {
  final left = [...expenses];
  final found = <Expense>[];
  while (left.isNotEmpty) {
    final first = left.removeAt(0);
    final copies = left.where((expense) => _isCopy(expense, first)).toList();
    if (copies.isEmpty) continue;
    found.addAll([first, ...copies]);
    left.removeWhere(copies.contains);
  }
  return found;
}

bool _hasCopy(Expense expense, Iterable<Expense> others) => others.any((other) => _isCopy(expense, other));

/// The same receipt, or the same recurring charge added twice for one month (both phones offline).
bool _isCopy(Expense expense, Expense other) =>
    isDuplicate(
      store: expense.store,
      spentOn: expense.spentOn,
      amount: expense.amount,
      currency: expense.amountCurrency,
      id: expense.id,
      expenses: [other],
    ) ||
    (expense.recurringChargeId != null &&
        expense.recurringChargeId == other.recurringChargeId &&
        monthKey(readDay(expense.spentOn)) == monthKey(readDay(other.spentOn)));
