// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'shopping_list_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The list as the screen shows it: merged, in the selected store's section order.

@ProviderFor(shoppingList)
final shoppingListProvider = ShoppingListProvider._();

/// The list as the screen shows it: merged, in the selected store's section order.

final class ShoppingListProvider
    extends
        $FunctionalProvider<AsyncValue<ShoppingListView>, AsyncValue<ShoppingListView>, AsyncValue<ShoppingListView>>
    with $Provider<AsyncValue<ShoppingListView>> {
  /// The list as the screen shows it: merged, in the selected store's section order.
  ShoppingListProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'shoppingListProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$shoppingListHash();

  @$internal
  @override
  $ProviderElement<AsyncValue<ShoppingListView>> $createElement($ProviderPointer pointer) => $ProviderElement(pointer);

  @override
  AsyncValue<ShoppingListView> create(Ref ref) {
    return shoppingList(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<ShoppingListView> value) {
    return $ProviderOverride(origin: this, providerOverride: $SyncValueProvider<AsyncValue<ShoppingListView>>(value));
  }
}

String _$shoppingListHash() => r'daf8c475b52b96d72491967bfb44625caec8f5d1';
