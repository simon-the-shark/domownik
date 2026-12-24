abstract class ExpensesConfig {
  /// How many stores used lately the expense form offers.
  static const storeSuggestions = 6;

  /// How many recent expenses the hints (category, payer, split of a store) learn from.
  static const hintHistory = 300;

  /// How far ahead a new household ratio can start.
  static const ratioMonthsAhead = 12;
}
