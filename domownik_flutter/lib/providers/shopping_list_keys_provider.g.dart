// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'shopping_list_keys_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// [productKey]s of everything still to buy, so other modules (recipes, medicine) can show "already on the list".

@ProviderFor(shoppingListKeys)
final shoppingListKeysProvider = ShoppingListKeysProvider._();

/// [productKey]s of everything still to buy, so other modules (recipes, medicine) can show "already on the list".

final class ShoppingListKeysProvider
    extends $FunctionalProvider<AsyncValue<ISet<String>>, ISet<String>, Stream<ISet<String>>>
    with $FutureModifier<ISet<String>>, $StreamProvider<ISet<String>> {
  /// [productKey]s of everything still to buy, so other modules (recipes, medicine) can show "already on the list".
  ShoppingListKeysProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'shoppingListKeysProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$shoppingListKeysHash();

  @$internal
  @override
  $StreamProviderElement<ISet<String>> $createElement($ProviderPointer pointer) => $StreamProviderElement(pointer);

  @override
  Stream<ISet<String>> create(Ref ref) {
    return shoppingListKeys(ref);
  }
}

String _$shoppingListKeysHash() => r'cb16359ff0675c195f15567e1dab1b1461b23d12';
