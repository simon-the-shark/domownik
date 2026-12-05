// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'settlement_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The closed settlement of a month ("2026-11"), or null while it is open.

@ProviderFor(monthSettlement)
final monthSettlementProvider = MonthSettlementFamily._();

/// The closed settlement of a month ("2026-11"), or null while it is open.

final class MonthSettlementProvider
    extends $FunctionalProvider<AsyncValue<Settlement?>, Settlement?, Stream<Settlement?>>
    with $FutureModifier<Settlement?>, $StreamProvider<Settlement?> {
  /// The closed settlement of a month ("2026-11"), or null while it is open.
  MonthSettlementProvider._({required MonthSettlementFamily super.from, required String super.argument})
    : super(
        retry: null,
        name: r'monthSettlementProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$monthSettlementHash();

  @override
  String toString() {
    return r'monthSettlementProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<Settlement?> $createElement($ProviderPointer pointer) => $StreamProviderElement(pointer);

  @override
  Stream<Settlement?> create(Ref ref) {
    final argument = this.argument as String;
    return monthSettlement(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is MonthSettlementProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$monthSettlementHash() => r'3f6ec33274bdeb5a4f59fcca52f04451e26668b5';

/// The closed settlement of a month ("2026-11"), or null while it is open.

final class MonthSettlementFamily extends $Family with $FunctionalFamilyOverride<Stream<Settlement?>, String> {
  MonthSettlementFamily._()
    : super(
        retry: null,
        name: r'monthSettlementProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The closed settlement of a month ("2026-11"), or null while it is open.

  MonthSettlementProvider call(String month) => MonthSettlementProvider._(argument: month, from: this);

  @override
  String toString() => r'monthSettlementProvider';
}
