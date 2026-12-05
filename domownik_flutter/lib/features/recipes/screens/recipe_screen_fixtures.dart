import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";

import "../models/recipe_detail.dart";

final _at = DateTime.utc(2026);
final _id = UuidValue.fromString("01900000-0000-7000-8000-000000000000");

/// A fake recipe rendered under the skeleton while the real one loads.
final recipeScreenFixture = RecipeDetail(
  recipe: Recipe(
    id: _id,
    title: "Żurek z jajkiem",
    servings: 4,
    tags: "zupa",
    favorite: false,
    createdAt: _at,
    updatedAt: _at,
  ),
  ingredients: [
    for (final (index, name) in ["biała kiełbasa", "zakwas na żurek", "jajka", "cebula"].indexed)
      Ingredient(
        id: UuidValue.fromString("01900000-0000-7000-8000-00000000001$index"),
        recipeId: _id,
        name: name,
        quantity: 2,
        unit: "szt.",
        position: index,
      ),
  ].toIList(),
  steps: [RecipeStep(recipeId: _id, text: "Cebulę i czosnek podsmaż na maśle do zeszklenia.", position: 0)].toIList(),
);
