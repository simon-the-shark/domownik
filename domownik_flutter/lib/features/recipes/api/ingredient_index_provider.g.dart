// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ingredient_index_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Recipe id → its ingredient names in lowercase, for searching recipes by ingredient.

@ProviderFor(ingredientIndex)
final ingredientIndexProvider = IngredientIndexProvider._();

/// Recipe id → its ingredient names in lowercase, for searching recipes by ingredient.

final class IngredientIndexProvider
    extends
        $FunctionalProvider<
          AsyncValue<IMap<UuidValue, String>>,
          IMap<UuidValue, String>,
          Stream<IMap<UuidValue, String>>
        >
    with $FutureModifier<IMap<UuidValue, String>>, $StreamProvider<IMap<UuidValue, String>> {
  /// Recipe id → its ingredient names in lowercase, for searching recipes by ingredient.
  IngredientIndexProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'ingredientIndexProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$ingredientIndexHash();

  @$internal
  @override
  $StreamProviderElement<IMap<UuidValue, String>> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<IMap<UuidValue, String>> create(Ref ref) {
    return ingredientIndex(ref);
  }
}

String _$ingredientIndexHash() => r'39e8c00470a1a205e236fbb94bbce36ad87fd742';
