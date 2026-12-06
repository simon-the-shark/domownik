// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recipes_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// All recipes from the local database, by title. Ingredients and steps are written with their recipe in one
/// transaction.

@ProviderFor(RecipesRepository)
final recipesRepositoryProvider = RecipesRepositoryProvider._();

/// All recipes from the local database, by title. Ingredients and steps are written with their recipe in one
/// transaction.
final class RecipesRepositoryProvider extends $StreamNotifierProvider<RecipesRepository, IList<Recipe>> {
  /// All recipes from the local database, by title. Ingredients and steps are written with their recipe in one
  /// transaction.
  RecipesRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'recipesRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$recipesRepositoryHash();

  @$internal
  @override
  RecipesRepository create() => RecipesRepository();
}

String _$recipesRepositoryHash() => r'e1973e229a494a0e194ccde9f1e4d6ee7f8ea258';

/// All recipes from the local database, by title. Ingredients and steps are written with their recipe in one
/// transaction.

abstract class _$RecipesRepository extends $StreamNotifier<IList<Recipe>> {
  Stream<IList<Recipe>> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<IList<Recipe>>, IList<Recipe>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<IList<Recipe>>, IList<Recipe>>,
              AsyncValue<IList<Recipe>>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
