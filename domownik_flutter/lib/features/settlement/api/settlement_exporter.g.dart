// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'settlement_exporter.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Builds the spreadsheet of a range of months, open or closed.

@ProviderFor(SettlementExporter)
final settlementExporterProvider = SettlementExporterProvider._();

/// Builds the spreadsheet of a range of months, open or closed.
final class SettlementExporterProvider extends $NotifierProvider<SettlementExporter, void> {
  /// Builds the spreadsheet of a range of months, open or closed.
  SettlementExporterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'settlementExporterProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$settlementExporterHash();

  @$internal
  @override
  SettlementExporter create() => SettlementExporter();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(origin: this, providerOverride: $SyncValueProvider<void>(value));
  }
}

String _$settlementExporterHash() => r'5d7d95c805cfcd01cc7f392f2202005e9a31ae1c';

/// Builds the spreadsheet of a range of months, open or closed.

abstract class _$SettlementExporter extends $Notifier<void> {
  void build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<void, void>;
    final element = ref.element as $ClassProviderElement<AnyNotifier<void, void>, void, Object?, Object?>;
    return element.handleCreate(ref, build);
  }
}
