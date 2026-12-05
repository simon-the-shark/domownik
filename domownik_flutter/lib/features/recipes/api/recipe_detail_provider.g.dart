// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recipe_detail_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// One recipe with ingredients, steps and history; null when it doesn't exist (deleted, or a bad link).

@ProviderFor(recipeDetail)
final recipeDetailProvider = RecipeDetailFamily._();

/// One recipe with ingredients, steps and history; null when it doesn't exist (deleted, or a bad link).

final class RecipeDetailProvider
    extends $FunctionalProvider<AsyncValue<RecipeDetail?>, RecipeDetail?, Stream<RecipeDetail?>>
    with $FutureModifier<RecipeDetail?>, $StreamProvider<RecipeDetail?> {
  /// One recipe with ingredients, steps and history; null when it doesn't exist (deleted, or a bad link).
  RecipeDetailProvider._({required RecipeDetailFamily super.from, required UuidValue super.argument})
    : super(
        retry: null,
        name: r'recipeDetailProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$recipeDetailHash();

  @override
  String toString() {
    return r'recipeDetailProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<RecipeDetail?> $createElement($ProviderPointer pointer) => $StreamProviderElement(pointer);

  @override
  Stream<RecipeDetail?> create(Ref ref) {
    final argument = this.argument as UuidValue;
    return recipeDetail(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is RecipeDetailProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$recipeDetailHash() => r'939aaa1d3fa0dd6a80fba2320f3390698ab5450d';

/// One recipe with ingredients, steps and history; null when it doesn't exist (deleted, or a bad link).

final class RecipeDetailFamily extends $Family with $FunctionalFamilyOverride<Stream<RecipeDetail?>, UuidValue> {
  RecipeDetailFamily._()
    : super(
        retry: null,
        name: r'recipeDetailProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// One recipe with ingredients, steps and history; null when it doesn't exist (deleted, or a bad link).

  RecipeDetailProvider call(UuidValue id) => RecipeDetailProvider._(argument: id, from: this);

  @override
  String toString() => r'recipeDetailProvider';
}
