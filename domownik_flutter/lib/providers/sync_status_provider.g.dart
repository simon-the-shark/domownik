// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sync_status_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Background sync state for a subtle indicator. Never block UI on it.

@ProviderFor(SyncStatusNotifier)
final syncStatusProvider = SyncStatusNotifierProvider._();

/// Background sync state for a subtle indicator. Never block UI on it.
final class SyncStatusNotifierProvider extends $NotifierProvider<SyncStatusNotifier, SyncStatus> {
  /// Background sync state for a subtle indicator. Never block UI on it.
  SyncStatusNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'syncStatusProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$syncStatusNotifierHash();

  @$internal
  @override
  SyncStatusNotifier create() => SyncStatusNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SyncStatus value) {
    return $ProviderOverride(origin: this, providerOverride: $SyncValueProvider<SyncStatus>(value));
  }
}

String _$syncStatusNotifierHash() => r'f5d30e7594ff578f11fdafe83a95197d4abe6ab6';

/// Background sync state for a subtle indicator. Never block UI on it.

abstract class _$SyncStatusNotifier extends $Notifier<SyncStatus> {
  SyncStatus build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<SyncStatus, SyncStatus>;
    final element =
        ref.element as $ClassProviderElement<AnyNotifier<SyncStatus, SyncStatus>, SyncStatus, Object?, Object?>;
    return element.handleCreate(ref, build);
  }
}
