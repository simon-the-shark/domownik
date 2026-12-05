// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'expense_items_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The receipt lines of one expense (split per line), in receipt order.

@ProviderFor(expenseItems)
final expenseItemsProvider = ExpenseItemsFamily._();

/// The receipt lines of one expense (split per line), in receipt order.

final class ExpenseItemsProvider
    extends $FunctionalProvider<AsyncValue<List<ExpenseItem>>, List<ExpenseItem>, FutureOr<List<ExpenseItem>>>
    with $FutureModifier<List<ExpenseItem>>, $FutureProvider<List<ExpenseItem>> {
  /// The receipt lines of one expense (split per line), in receipt order.
  ExpenseItemsProvider._({required ExpenseItemsFamily super.from, required UuidValue super.argument})
    : super(
        retry: null,
        name: r'expenseItemsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$expenseItemsHash();

  @override
  String toString() {
    return r'expenseItemsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<ExpenseItem>> $createElement($ProviderPointer pointer) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<ExpenseItem>> create(Ref ref) {
    final argument = this.argument as UuidValue;
    return expenseItems(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ExpenseItemsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$expenseItemsHash() => r'928b824b6c8b7d0561750ba9ad723fd78ebd8198';

/// The receipt lines of one expense (split per line), in receipt order.

final class ExpenseItemsFamily extends $Family with $FunctionalFamilyOverride<FutureOr<List<ExpenseItem>>, UuidValue> {
  ExpenseItemsFamily._()
    : super(
        retry: null,
        name: r'expenseItemsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The receipt lines of one expense (split per line), in receipt order.

  ExpenseItemsProvider call(UuidValue expenseId) => ExpenseItemsProvider._(argument: expenseId, from: this);

  @override
  String toString() => r'expenseItemsProvider';
}
