import "../../../core/local_ai.dart";
import "../../../models/scanned_photo.dart";
import "../../../utils/ai_review.dart";
import "recipe_photo_text.dart";

const _instruction =
    "You check what was read from a photo of a recipe (a cookbook page or a card), usually in Polish. Look at the photo "
    "and its text. Answer with the recipe's title, the number of servings and the total time in minutes (0 when not "
    "given), the ingredients (one per item, with the amount, as printed) and the steps (one per step, whole sentences "
    "joined across line breaks). Keep the recipe's language and wording; do not invent anything that is not on the "
    "photo. Use \"\" or [] for what you cannot read. Correct the rules' result when the photo shows something else.";

final _schema = objectSchema({
  "title": stringSchema,
  "servings": integerSchema,
  "minutes": integerSchema,
  "ingredients": {"type": "array", "items": stringSchema},
  "steps": {"type": "array", "items": stringSchema},
});

/// The on-device assistant's reading of a recipe photo, checked against what the rules found; null when it did not
/// answer. Ingredients and steps are one per line, as in the form.
Future<RecipePhoto?> reviewRecipePhoto(LocalAi ai, ScannedPhoto scan, RecipePhoto rules) async {
  final answer = await ai.ask(
    instruction: _instruction,
    prompt: reviewPrompt(
      text: scan.text,
      rules: {
        "title": rules.title,
        "servings": rules.servings,
        "minutes": rules.minutes,
        "ingredients": _lines(rules.ingredients),
        "steps": _lines(rules.steps),
      },
    ),
    schema: _schema,
    photo: scan.file.bytes,
  );
  if (answer == null) return null;
  return (
    title: aiText(answer["title"]),
    servings: aiPositiveInt(answer["servings"]),
    minutes: aiPositiveInt(answer["minutes"]),
    ingredients: _joined(answer["ingredients"]),
    steps: _joined(answer["steps"]),
  );
}

List<String> _lines(String text) => [
  for (final line in text.split("\n"))
    if (line.trim().isNotEmpty) line.trim(),
];

String _joined(Object? value) => switch (value) {
  final List<Object?> items => [for (final item in items) ?aiText(item)].join("\n"),
  _ => "",
};
