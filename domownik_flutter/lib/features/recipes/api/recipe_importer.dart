import "package:domownik_client/domownik_client.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";

import "../../../core/serverpod_client.dart";

part "recipe_importer.g.dart";

/// Reads a recipe from a web page. The server fetches and parses the page, so this needs to be online.
@Riverpod(keepAlive: true)
class RecipeImporter extends _$RecipeImporter {
  @override
  void build() {}

  Future<WebRecipe> fromUrl(String url) => ref.read(serverpodClientProvider).recipeImport.fromUrl(url.trim());
}
