import "package:domownik_client/domownik_client.dart";

import "../models/recipe_form.dart";

/// The form filled from a recipe read off a web page; what the page didn't have keeps the value from [current].
RecipeForm webRecipeForm(WebRecipe recipe, RecipeForm current) => current.copyWith(
  title: recipe.name.trim().isEmpty ? current.title : recipe.name,
  servings: recipe.servings == null ? current.servings : "${recipe.servings}",
  minutes: recipe.minutes == null ? current.minutes : "${recipe.minutes}",
  source: _siteName(recipe.sourceUrl),
  sourceUrl: recipe.sourceUrl,
  ingredients: recipe.ingredients.isEmpty ? current.ingredients : recipe.ingredients.join("\n"),
  steps: recipe.steps.isEmpty ? current.steps : recipe.steps.join("\n"),
);

/// "www.kwestiasmaku.com" → "kwestiasmaku.com".
String _siteName(String url) => (Uri.tryParse(url)?.host ?? "").replaceFirst(RegExp(r"^www\."), "");
