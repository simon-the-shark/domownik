// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'stores_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Store profiles: the order of sections on your route through the store.

@ProviderFor(StoresRepository)
final storesRepositoryProvider = StoresRepositoryProvider._();

/// Store profiles: the order of sections on your route through the store.
final class StoresRepositoryProvider extends $StreamNotifierProvider<StoresRepository, IList<Store>> {
  /// Store profiles: the order of sections on your route through the store.
  StoresRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'storesRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$storesRepositoryHash();

  @$internal
  @override
  StoresRepository create() => StoresRepository();
}

String _$storesRepositoryHash() => r'c52459a23b5cc93c1416c01fc837baa65f8d70bd';

/// Store profiles: the order of sections on your route through the store.

abstract class _$StoresRepository extends $StreamNotifier<IList<Store>> {
  Stream<IList<Store>> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<IList<Store>>, IList<Store>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<IList<Store>>, IList<Store>>,
              AsyncValue<IList<Store>>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
