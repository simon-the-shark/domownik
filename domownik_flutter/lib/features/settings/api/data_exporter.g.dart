// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'data_exporter.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Everything of the household as one zip: every synced table as JSON and every attached photo and PDF (downloaded
/// first when only the other phone has it). The other person's personal expenses stay out, as on screen.

@ProviderFor(DataExporter)
final dataExporterProvider = DataExporterProvider._();

/// Everything of the household as one zip: every synced table as JSON and every attached photo and PDF (downloaded
/// first when only the other phone has it). The other person's personal expenses stay out, as on screen.
final class DataExporterProvider extends $NotifierProvider<DataExporter, void> {
  /// Everything of the household as one zip: every synced table as JSON and every attached photo and PDF (downloaded
  /// first when only the other phone has it). The other person's personal expenses stay out, as on screen.
  DataExporterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'dataExporterProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$dataExporterHash();

  @$internal
  @override
  DataExporter create() => DataExporter();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(origin: this, providerOverride: $SyncValueProvider<void>(value));
  }
}

String _$dataExporterHash() => r'2852a0ace812706ff44260448a35ed66b1693d84';

/// Everything of the household as one zip: every synced table as JSON and every attached photo and PDF (downloaded
/// first when only the other phone has it). The other person's personal expenses stay out, as on screen.

abstract class _$DataExporter extends $Notifier<void> {
  void build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<void, void>;
    final element = ref.element as $ClassProviderElement<AnyNotifier<void, void>, void, Object?, Object?>;
    return element.handleCreate(ref, build);
  }
}
