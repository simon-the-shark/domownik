// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'settlement_correction_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Late changes of earlier closed months that [month] ("2026-12") carries as a correction (grosze, for person A).

@ProviderFor(settlementCorrection)
final settlementCorrectionProvider = SettlementCorrectionFamily._();

/// Late changes of earlier closed months that [month] ("2026-12") carries as a correction (grosze, for person A).

final class SettlementCorrectionProvider extends $FunctionalProvider<AsyncValue<int>, int, Stream<int>>
    with $FutureModifier<int>, $StreamProvider<int> {
  /// Late changes of earlier closed months that [month] ("2026-12") carries as a correction (grosze, for person A).
  SettlementCorrectionProvider._({required SettlementCorrectionFamily super.from, required String super.argument})
    : super(
        retry: null,
        name: r'settlementCorrectionProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$settlementCorrectionHash();

  @override
  String toString() {
    return r'settlementCorrectionProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<int> $createElement($ProviderPointer pointer) => $StreamProviderElement(pointer);

  @override
  Stream<int> create(Ref ref) {
    final argument = this.argument as String;
    return settlementCorrection(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is SettlementCorrectionProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$settlementCorrectionHash() => r'a6a6054985aa46ffcf9e9340b8af37f5de598c54';

/// Late changes of earlier closed months that [month] ("2026-12") carries as a correction (grosze, for person A).

final class SettlementCorrectionFamily extends $Family with $FunctionalFamilyOverride<Stream<int>, String> {
  SettlementCorrectionFamily._()
    : super(
        retry: null,
        name: r'settlementCorrectionProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Late changes of earlier closed months that [month] ("2026-12") carries as a correction (grosze, for person A).

  SettlementCorrectionProvider call(String month) => SettlementCorrectionProvider._(argument: month, from: this);

  @override
  String toString() => r'settlementCorrectionProvider';
}
