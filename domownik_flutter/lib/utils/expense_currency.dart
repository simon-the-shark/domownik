import "package:domownik_client/domownik_client.dart";

import "../config/currency_config.dart";
import "../models/person_slot.dart";
import "expense_split.dart";

/// A foreign expense is either converted to złoty (`originalAmount` keeps what was paid) or kept in its own
/// currency (no `originalAmount`; `amount` and the shares are then in that currency's cents).
extension ExpenseCurrencyX on Expense {
  /// The currency of `amount`, `shareA` and `shareB`.
  String get amountCurrency => originalAmount == null ? currency : CurrencyConfig.home;

  /// Counted in złoty: the balance, the settlement and the reports.
  bool get inZloty => amountCurrency == CurrencyConfig.home;
}

/// The expenses counted in złoty, without those kept in a foreign currency.
Iterable<Expense> zlotyExpenses(Iterable<Expense> expenses) => expenses.where((expense) => expense.inZloty);

/// Person A's balance per foreign currency the expenses were kept in (see [balanceA]), without the settled ones.
Map<String, int> foreignBalancesA(Iterable<Expense> expenses, PersonSlot? Function(UuidValue? memberId) slotOf) {
  final byCurrency = <String, List<Expense>>{};
  for (final expense in expenses) {
    if (!expense.inZloty) byCurrency.putIfAbsent(expense.amountCurrency, () => []).add(expense);
  }
  return {
    for (final MapEntry(key: currency, value: items) in byCurrency.entries)
      if (balanceA(items, slotOf) case final balance when balance != 0) currency: balance,
  };
}

/// What was spent in each foreign currency the expenses were kept in.
Map<String, int> foreignTotals(Iterable<Expense> expenses) {
  final totals = <String, int>{};
  for (final expense in expenses) {
    if (expense.inZloty) continue;
    totals.update(expense.amountCurrency, (sum) => sum + expense.amount, ifAbsent: () => expense.amount);
  }
  return totals;
}

/// What was spent from the joint account per currency of `amount`: złoty first, then the currencies expenses were
/// kept in. Currencies with nothing spent are left out.
Map<String, int> jointTotals(Iterable<Expense> expenses) {
  final totals = <String, int>{CurrencyConfig.home: 0};
  for (final expense in expenses) {
    if (expense.payerId != null) continue;
    totals.update(expense.amountCurrency, (sum) => sum + expense.amount, ifAbsent: () => expense.amount);
  }
  return {
    for (final MapEntry(key: currency, value: sum) in totals.entries)
      if (sum > 0) currency: sum,
  };
}
