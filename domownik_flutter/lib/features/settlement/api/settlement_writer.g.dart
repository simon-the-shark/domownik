// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'settlement_writer.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Approves, closes and reopens months. Kept alive so an undo still works after leaving the screen.

@ProviderFor(SettlementWriter)
final settlementWriterProvider = SettlementWriterProvider._();

/// Approves, closes and reopens months. Kept alive so an undo still works after leaving the screen.
final class SettlementWriterProvider extends $NotifierProvider<SettlementWriter, void> {
  /// Approves, closes and reopens months. Kept alive so an undo still works after leaving the screen.
  SettlementWriterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'settlementWriterProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$settlementWriterHash();

  @$internal
  @override
  SettlementWriter create() => SettlementWriter();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(origin: this, providerOverride: $SyncValueProvider<void>(value));
  }
}

String _$settlementWriterHash() => r'd40d09f2cff3b60132bbb0cc4c798268f9b53952';

/// Approves, closes and reopens months. Kept alive so an undo still works after leaving the screen.

abstract class _$SettlementWriter extends $Notifier<void> {
  void build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<void, void>;
    final element = ref.element as $ClassProviderElement<AnyNotifier<void, void>, void, Object?, Object?>;
    return element.handleCreate(ref, build);
  }
}
