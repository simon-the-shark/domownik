// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'shopping_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The shared shopping list from the local database. Writes go to the household space and sync in the background.

@ProviderFor(ShoppingRepository)
final shoppingRepositoryProvider = ShoppingRepositoryProvider._();

/// The shared shopping list from the local database. Writes go to the household space and sync in the background.
final class ShoppingRepositoryProvider extends $StreamNotifierProvider<ShoppingRepository, IList<ShoppingItem>> {
  /// The shared shopping list from the local database. Writes go to the household space and sync in the background.
  ShoppingRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'shoppingRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$shoppingRepositoryHash();

  @$internal
  @override
  ShoppingRepository create() => ShoppingRepository();
}

String _$shoppingRepositoryHash() => r'38332337e7603cb8091daaa86ee7834597b0c6c0';

/// The shared shopping list from the local database. Writes go to the household space and sync in the background.

abstract class _$ShoppingRepository extends $StreamNotifier<IList<ShoppingItem>> {
  Stream<IList<ShoppingItem>> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<IList<ShoppingItem>>, IList<ShoppingItem>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<IList<ShoppingItem>>, IList<ShoppingItem>>,
              AsyncValue<IList<ShoppingItem>>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
