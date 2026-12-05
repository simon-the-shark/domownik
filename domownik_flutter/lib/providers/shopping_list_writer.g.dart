// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'shopping_list_writer.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Adding to the shared shopping list from any module (recipes, medicine, the list itself).

@ProviderFor(ShoppingListWriter)
final shoppingListWriterProvider = ShoppingListWriterProvider._();

/// Adding to the shared shopping list from any module (recipes, medicine, the list itself).
final class ShoppingListWriterProvider extends $NotifierProvider<ShoppingListWriter, void> {
  /// Adding to the shared shopping list from any module (recipes, medicine, the list itself).
  ShoppingListWriterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'shoppingListWriterProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$shoppingListWriterHash();

  @$internal
  @override
  ShoppingListWriter create() => ShoppingListWriter();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(origin: this, providerOverride: $SyncValueProvider<void>(value));
  }
}

String _$shoppingListWriterHash() => r'b2a1b8dafc3afb783735f79ff63fcd0e0318294d';

/// Adding to the shared shopping list from any module (recipes, medicine, the list itself).

abstract class _$ShoppingListWriter extends $Notifier<void> {
  void build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<void, void>;
    final element = ref.element as $ClassProviderElement<AnyNotifier<void, void>, void, Object?, Object?>;
    return element.handleCreate(ref, build);
  }
}
