import "../utils/parse_recipe_text.dart";

/// What the edit form produces; the repository turns it into rows.
typedef RecipeDraft = ({
  String title,
  int servings,
  int? totalMinutes,
  String? source,
  String? sourceUrl,
  String tags,
  String? notes,
  List<IngredientLine> ingredients,
  List<String> steps,
});
