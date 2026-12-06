// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'month_expenses_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Expenses of one month ([monthKey]), newest first. Shared by the expense list and the month's settlement.

@ProviderFor(monthExpenses)
final monthExpensesProvider = MonthExpensesFamily._();

/// Expenses of one month ([monthKey]), newest first. Shared by the expense list and the month's settlement.

final class MonthExpensesProvider
    extends $FunctionalProvider<AsyncValue<IList<Expense>>, IList<Expense>, Stream<IList<Expense>>>
    with $FutureModifier<IList<Expense>>, $StreamProvider<IList<Expense>> {
  /// Expenses of one month ([monthKey]), newest first. Shared by the expense list and the month's settlement.
  MonthExpensesProvider._({required MonthExpensesFamily super.from, required String super.argument})
    : super(
        retry: null,
        name: r'monthExpensesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$monthExpensesHash();

  @override
  String toString() {
    return r'monthExpensesProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<IList<Expense>> $createElement($ProviderPointer pointer) => $StreamProviderElement(pointer);

  @override
  Stream<IList<Expense>> create(Ref ref) {
    final argument = this.argument as String;
    return monthExpenses(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is MonthExpensesProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$monthExpensesHash() => r'5772a2f19b2857eceebc043ec23b9b3fce325a6e';

/// Expenses of one month ([monthKey]), newest first. Shared by the expense list and the month's settlement.

final class MonthExpensesFamily extends $Family with $FunctionalFamilyOverride<Stream<IList<Expense>>, String> {
  MonthExpensesFamily._()
    : super(
        retry: null,
        name: r'monthExpensesProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Expenses of one month ([monthKey]), newest first. Shared by the expense list and the month's settlement.

  MonthExpensesProvider call(String month) => MonthExpensesProvider._(argument: month, from: this);

  @override
  String toString() => r'monthExpensesProvider';
}
