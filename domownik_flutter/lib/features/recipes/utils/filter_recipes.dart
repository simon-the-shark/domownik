import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";

import "split_tags.dart";

/// Recipes matching [query] in the title, a tag or an ingredient, optionally only with [tag] or only favourites.
IList<Recipe> filterRecipes(
  IList<Recipe> recipes, {
  required IMap<UuidValue, String> ingredients,
  required String query,
  required String? tag,
  required bool favoritesOnly,
}) {
  final words = query.toLowerCase().split(RegExp(r"\s+")).where((word) => word.isNotEmpty).toList();
  return recipes.where((recipe) {
    if (favoritesOnly && !recipe.favorite) return false;
    final tags = splitTags(recipe.tags);
    if (tag != null && !tags.contains(tag)) return false;
    final haystack = "${recipe.title.toLowerCase()} ${tags.join(" ")} ${ingredients.get(recipe.id!) ?? ""}";
    return words.every(haystack.contains);
  }).toIList();
}
