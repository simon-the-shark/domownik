import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";

import "../../../utils/fold_text.dart";
import "split_tags.dart";

/// Recipes matching [query] in the title, a tag or an ingredient (without Polish diacritics, so "zurek" finds
/// "Żurek"), optionally only with [tag] or only favourites.
IList<Recipe> filterRecipes(
  IList<Recipe> recipes, {
  required IMap<UuidValue, String> ingredients,
  required String query,
  required String? tag,
  required bool favoritesOnly,
}) {
  final words = foldText(query).split(RegExp(r"\s+")).where((word) => word.isNotEmpty).toList();
  return recipes.where((recipe) {
    if (favoritesOnly && !recipe.favorite) return false;
    final tags = splitTags(recipe.tags);
    if (tag != null && !tags.contains(tag)) return false;
    final haystack = "${foldText(recipe.title)} ${foldText(tags.join(" "))} ${ingredients.get(recipe.id!) ?? ""}";
    return words.every(haystack.contains);
  }).toIList();
}
