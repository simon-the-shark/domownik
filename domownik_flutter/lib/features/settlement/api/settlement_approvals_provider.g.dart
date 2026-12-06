// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'settlement_approvals_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Who approved the balance of [month] ("2026-11") and at what amount.

@ProviderFor(settlementApprovals)
final settlementApprovalsProvider = SettlementApprovalsFamily._();

/// Who approved the balance of [month] ("2026-11") and at what amount.

final class SettlementApprovalsProvider
    extends
        $FunctionalProvider<
          AsyncValue<IList<SettlementApproval>>,
          IList<SettlementApproval>,
          Stream<IList<SettlementApproval>>
        >
    with $FutureModifier<IList<SettlementApproval>>, $StreamProvider<IList<SettlementApproval>> {
  /// Who approved the balance of [month] ("2026-11") and at what amount.
  SettlementApprovalsProvider._({required SettlementApprovalsFamily super.from, required String super.argument})
    : super(
        retry: null,
        name: r'settlementApprovalsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$settlementApprovalsHash();

  @override
  String toString() {
    return r'settlementApprovalsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<IList<SettlementApproval>> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<IList<SettlementApproval>> create(Ref ref) {
    final argument = this.argument as String;
    return settlementApprovals(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is SettlementApprovalsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$settlementApprovalsHash() => r'52baf0a24659f5dd253737594775dafedea6da2b';

/// Who approved the balance of [month] ("2026-11") and at what amount.

final class SettlementApprovalsFamily extends $Family
    with $FunctionalFamilyOverride<Stream<IList<SettlementApproval>>, String> {
  SettlementApprovalsFamily._()
    : super(
        retry: null,
        name: r'settlementApprovalsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Who approved the balance of [month] ("2026-11") and at what amount.

  SettlementApprovalsProvider call(String month) => SettlementApprovalsProvider._(argument: month, from: this);

  @override
  String toString() => r'settlementApprovalsProvider';
}
