// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recipe_importer.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Reads a recipe from a web page. The server fetches and parses the page, so this needs to be online.

@ProviderFor(RecipeImporter)
final recipeImporterProvider = RecipeImporterProvider._();

/// Reads a recipe from a web page. The server fetches and parses the page, so this needs to be online.
final class RecipeImporterProvider extends $NotifierProvider<RecipeImporter, void> {
  /// Reads a recipe from a web page. The server fetches and parses the page, so this needs to be online.
  RecipeImporterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'recipeImporterProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$recipeImporterHash();

  @$internal
  @override
  RecipeImporter create() => RecipeImporter();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(origin: this, providerOverride: $SyncValueProvider<void>(value));
  }
}

String _$recipeImporterHash() => r'645ca810616ddfe6835394cffbffd7103b160e6a';

/// Reads a recipe from a web page. The server fetches and parses the page, so this needs to be online.

abstract class _$RecipeImporter extends $Notifier<void> {
  void build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<void, void>;
    final element = ref.element as $ClassProviderElement<AnyNotifier<void, void>, void, Object?, Object?>;
    return element.handleCreate(ref, build);
  }
}
