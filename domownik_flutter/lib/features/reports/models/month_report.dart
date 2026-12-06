import "package:domownik_client/domownik_client.dart";

/// A category's spending this month and last month.
typedef CategorySpend = ({ExpenseCategory category, int amount, int previous});

/// A store's spending this month.
typedef StoreSpend = ({String store, int amount, int count});

/// The month in numbers. Personal spending only as sums, so each person sees the other's total, not the details.
class MonthReport {
  const MonthReport({
    required this.month,
    required this.total,
    required this.previousTotal,
    required this.shared,
    required this.joint,
    required this.personalA,
    required this.personalB,
    required this.categories,
    required this.stores,
    required this.balanceA,
    required this.settlement,
    required this.doneDeadlines,
    required this.expiringMedicines,
    required this.topRecipe,
  });

  /// "2026-11".
  final String month;
  final int total;
  final int previousTotal;

  /// Split between both (shared ratio, custom, per line), paid by one of them.
  final int shared;

  /// Paid from the joint account.
  final int joint;

  /// Only for A / only for B (including what one paid for the other).
  final int personalA;
  final int personalB;

  /// Every category with spending this or last month, largest first.
  final List<CategorySpend> categories;
  final List<StoreSpend> stores;

  /// The month's balance: frozen when closed, else as it stands.
  final int balanceA;
  final Settlement? settlement;
  final int doneDeadlines;
  final int expiringMedicines;
  final ({String name, int times})? topRecipe;

  /// Categories that grew the most since last month, then those that shrank the most.
  List<CategorySpend> get rising =>
      (categories.where((c) => c.amount > c.previous).toList()
        ..sort((x, y) => (y.amount - y.previous).compareTo(x.amount - x.previous)));

  List<CategorySpend> get falling =>
      (categories.where((c) => c.amount < c.previous).toList()
        ..sort((x, y) => (x.amount - x.previous).compareTo(y.amount - y.previous)));
}
