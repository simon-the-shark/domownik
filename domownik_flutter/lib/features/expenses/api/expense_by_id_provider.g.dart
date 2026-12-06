// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'expense_by_id_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// One expense for the editor; null once it is gone (deleted on the other phone).

@ProviderFor(expenseById)
final expenseByIdProvider = ExpenseByIdFamily._();

/// One expense for the editor; null once it is gone (deleted on the other phone).

final class ExpenseByIdProvider extends $FunctionalProvider<AsyncValue<Expense?>, Expense?, FutureOr<Expense?>>
    with $FutureModifier<Expense?>, $FutureProvider<Expense?> {
  /// One expense for the editor; null once it is gone (deleted on the other phone).
  ExpenseByIdProvider._({required ExpenseByIdFamily super.from, required UuidValue super.argument})
    : super(
        retry: null,
        name: r'expenseByIdProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$expenseByIdHash();

  @override
  String toString() {
    return r'expenseByIdProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<Expense?> $createElement($ProviderPointer pointer) => $FutureProviderElement(pointer);

  @override
  FutureOr<Expense?> create(Ref ref) {
    final argument = this.argument as UuidValue;
    return expenseById(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ExpenseByIdProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$expenseByIdHash() => r'0c3202999528381793529531ba7eeaa17cd9e533';

/// One expense for the editor; null once it is gone (deleted on the other phone).

final class ExpenseByIdFamily extends $Family with $FunctionalFamilyOverride<FutureOr<Expense?>, UuidValue> {
  ExpenseByIdFamily._()
    : super(
        retry: null,
        name: r'expenseByIdProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// One expense for the editor; null once it is gone (deleted on the other phone).

  ExpenseByIdProvider call(UuidValue id) => ExpenseByIdProvider._(argument: id, from: this);

  @override
  String toString() => r'expenseByIdProvider';
}
