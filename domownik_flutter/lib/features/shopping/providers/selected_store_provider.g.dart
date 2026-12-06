// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'selected_store_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The store you're shopping in now; defaults to the first one. In memory only.

@ProviderFor(SelectedStore)
final selectedStoreProvider = SelectedStoreProvider._();

/// The store you're shopping in now; defaults to the first one. In memory only.
final class SelectedStoreProvider extends $NotifierProvider<SelectedStore, Store?> {
  /// The store you're shopping in now; defaults to the first one. In memory only.
  SelectedStoreProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'selectedStoreProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$selectedStoreHash();

  @$internal
  @override
  SelectedStore create() => SelectedStore();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Store? value) {
    return $ProviderOverride(origin: this, providerOverride: $SyncValueProvider<Store?>(value));
  }
}

String _$selectedStoreHash() => r'37dc790ec4538c192fc49bba1faa650a8a763163';

/// The store you're shopping in now; defaults to the first one. In memory only.

abstract class _$SelectedStore extends $Notifier<Store?> {
  Store? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<Store?, Store?>;
    final element = ref.element as $ClassProviderElement<AnyNotifier<Store?, Store?>, Store?, Object?, Object?>;
    return element.handleCreate(ref, build);
  }
}
