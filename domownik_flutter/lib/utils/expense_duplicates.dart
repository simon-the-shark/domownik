import "package:domownik_client/domownik_client.dart";

String _key(String store) => store.trim().toLowerCase();

/// True when [expenses] already hold the same receipt: same store, day and amount (e.g. added by both).
bool isDuplicate({
  required String? store,
  required DateTime spentOn,
  required int amount,
  required UuidValue? id,
  required Iterable<Expense> expenses,
}) {
  if (store == null || _key(store).isEmpty) return false;
  return expenses.any(
    (expense) =>
        (id == null || expense.id != id) &&
        expense.amount == amount &&
        expense.spentOn == spentOn &&
        _key(expense.store ?? "") == _key(store),
  );
}

/// Expenses in [expenses] that look like a second copy of an earlier one (counted once per extra copy).
int duplicateCount(List<Expense> expenses) {
  var count = 0;
  for (var index = 0; index < expenses.length; index++) {
    final expense = expenses[index];
    if (isDuplicate(
      store: expense.store,
      spentOn: expense.spentOn,
      amount: expense.amount,
      id: expense.id,
      expenses: expenses.take(index),
    )) {
      count++;
    }
  }
  return count;
}
