import "package:domownik_client/domownik_client.dart";

import "../../../config/household_config.dart";
import "../../../models/person_slot.dart";

/// One number of the step-by-step breakdown for both persons, with the expenses it comes from.
typedef PerPerson = ({int a, int b, List<Expense> expensesA, List<Expense> expensesB});

/// A shared category: total, and person A's share when every expense in it was split the same way
/// (null when they differ).
typedef CategoryTotal = ({ExpenseCategory category, int amount, int? ratioA, List<Expense> expenses});

/// The month's settlement, the same steps as in the spec: S_A = P_A − U_A + Z_A→B − Z_B→A.
class MonthBreakdown {
  MonthBreakdown._({
    required this.paidShared,
    required this.shareShared,
    required this.forOther,
    required this.categories,
    required this.joint,
    required this.sharedTotal,
  });

  /// Splits [expenses]; [slotOf] says whose member id is A or B (null: the joint account).
  factory MonthBreakdown.of(Iterable<Expense> expenses, PersonSlot? Function(UuidValue? memberId) slotOf) {
    final paidA = <Expense>[];
    final paidB = <Expense>[];
    final forB = <Expense>[];
    final forA = <Expense>[];
    final joint = <Expense>[];
    final shared = <Expense>[];
    for (final expense in expenses) {
      final payer = slotOf(expense.payerId);
      final isShared =
          expense.split == SplitKind.household || expense.split == SplitKind.custom || expense.split == SplitKind.items;
      switch ((payer, expense.split)) {
        case (null, _):
          joint.add(expense);
        case (PersonSlot.a, SplitKind.onlyB):
          forB.add(expense);
        case (PersonSlot.b, SplitKind.onlyA):
          forA.add(expense);
        case (PersonSlot.a, _) when isShared:
          paidA.add(expense);
          shared.add(expense);
        case (PersonSlot.b, _) when isShared:
          paidB.add(expense);
          shared.add(expense);
        case _:
          // Personal expense paid by its own person: outside the settlement.
          break;
      }
    }
    int sum(Iterable<Expense> items, int Function(Expense) value) => items.fold(0, (total, e) => total + value(e));
    final byCategory = <ExpenseCategory, List<Expense>>{};
    for (final expense in shared) {
      byCategory.putIfAbsent(expense.category, () => []).add(expense);
    }
    final categories = [
      for (final MapEntry(key: category, value: items) in byCategory.entries)
        (category: category, amount: sum(items, (e) => e.amount), ratioA: _commonRatio(items), expenses: items),
    ]..sort((x, y) => y.amount.compareTo(x.amount));
    return MonthBreakdown._(
      paidShared: (a: sum(paidA, (e) => e.amount), b: sum(paidB, (e) => e.amount), expensesA: paidA, expensesB: paidB),
      shareShared: (
        a: sum(shared, (e) => e.shareA),
        b: sum(shared, (e) => e.shareB),
        expensesA: shared,
        expensesB: shared,
      ),
      forOther: (a: sum(forB, (e) => e.amount), b: sum(forA, (e) => e.amount), expensesA: forB, expensesB: forA),
      categories: categories,
      joint: (amount: sum(joint, (e) => e.amount), expenses: joint),
      sharedTotal: sum(shared, (e) => e.amount),
    );
  }

  /// P: shared expenses each person paid.
  final PerPerson paidShared;

  /// U: each person's share of them (ratio, custom splits).
  final PerPerson shareShared;

  /// Z: what each person paid for the other one alone.
  final PerPerson forOther;
  final List<CategoryTotal> categories;

  /// From the joint account: in reports, outside the balance.
  final ({int amount, List<Expense> expenses}) joint;
  final int sharedTotal;

  int get differenceA => paidShared.a - shareShared.a;

  int get differenceB => paidShared.b - shareShared.b;

  /// Positive: B transfers this to A.
  int get balanceA => differenceA + forOther.a - forOther.b;

  /// Person A's share of every shared expense when it is the same for all of them, else null.
  int? get commonRatioA {
    final ratios = {for (final category in categories) category.ratioA};
    return ratios.length == 1 ? ratios.single : null;
  }
}

/// The split used by all [expenses] (rounded to the ratio step, as grosze are rounded), or null when they differ.
int? _commonRatio(List<Expense> expenses) {
  final ratios = {
    for (final expense in expenses)
      if (expense.amount > 0)
        (expense.shareA * HouseholdConfig.ratioScale / expense.amount / HouseholdConfig.ratioStep).round() *
            HouseholdConfig.ratioStep,
  };
  return ratios.length == 1 ? ratios.single : null;
}
