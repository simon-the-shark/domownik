import "../../../utils/fold_text.dart";

/// What a photo of a recipe (a cookbook page, a card) holds, as text for the recipe form.
typedef RecipePhoto = ({String? title, int? servings, int? minutes, String ingredients, String steps});

const _ingredientHeadings = ["skladniki", "ingredients"];
const _stepHeadings = ["sposob przygotowania", "przygotowanie", "wykonanie", "instructions", "method", "directions"];
final _servings = RegExp(r"(?:(\d+)\s*(?:porcj|osob|os\.|servings)|(?:porcj\w*|dla|serves)\s*:?\s*(\d+))");
final _minutes = RegExp(r"(\d+)\s*(min|godz|h\b)");
final _bullet = RegExp(r"^[-•*·]\s*");
final _numbered = RegExp(r"^\d+[.)]\s*");
final _startsWithAmount = RegExp(r"^(\d|½|¼|¾)");

/// Splits the photo's text at the "Składniki" and "Przygotowanie" headings. Steps broken across lines by the page
/// layout are joined again: a new step starts at "1." numbering or after a line ending a sentence. Without
/// headings, lines starting with an amount are taken as ingredients and the rest as steps.
RecipePhoto parseRecipePhoto(String text) {
  final lines = [
    for (final raw in text.split("\n"))
      if (raw.trim() case final line when line.isNotEmpty) line,
  ];
  bool heading(String line, List<String> words) {
    final folded = foldText(line).replaceAll(RegExp(r"[:.]$"), "").trim();
    return words.any((word) => folded == word || folded.startsWith("$word:"));
  }

  final ingredientsAt = lines.indexWhere((line) => heading(line, _ingredientHeadings));
  final stepsAt = lines.indexWhere((line) => heading(line, _stepHeadings));
  final headerEnd = [ingredientsAt, stepsAt].where((index) => index >= 0).fold(lines.length, (a, b) => a < b ? a : b);
  final header = lines.take(headerEnd).toList();
  final folded = foldText(header.join("\n"));

  List<String> body;
  List<String> ingredients;
  if (ingredientsAt >= 0 || stepsAt >= 0) {
    ingredients = ingredientsAt < 0
        ? []
        : lines.sublist(ingredientsAt + 1, stepsAt > ingredientsAt ? stepsAt : lines.length);
    body = stepsAt < 0 ? [] : lines.sublist(stepsAt + 1, ingredientsAt > stepsAt ? ingredientsAt : lines.length);
  } else {
    final rest = lines.skip(1);
    ingredients = rest.where(_startsWithAmount.hasMatch).toList();
    body = rest.where((line) => !_startsWithAmount.hasMatch(line)).toList();
  }

  return (
    title: header.where((line) => RegExp(r"\p{L}{3}", unicode: true).hasMatch(line)).firstOrNull ?? lines.firstOrNull,
    servings: switch (_servings.firstMatch(folded)) {
      final match? => int.tryParse(match.group(1) ?? match.group(2) ?? ""),
      null => null,
    },
    minutes: switch (_minutes.firstMatch(folded)) {
      final match? => int.parse(match.group(1)!) * (match.group(2) == "min" ? 1 : Duration.minutesPerHour),
      null => null,
    },
    ingredients: ingredients.map((line) => line.replaceFirst(_bullet, "")).join("\n"),
    steps: _joinSteps(body).join("\n"),
  );
}

List<String> _joinSteps(List<String> lines) {
  final steps = <String>[];
  for (final line in lines) {
    final numbered = _numbered.hasMatch(line);
    final text = line.replaceFirst(_numbered, "").replaceFirst(_bullet, "");
    if (steps.isEmpty || numbered || RegExp(r"[.!?]$").hasMatch(steps.last)) {
      steps.add(text);
    } else {
      steps.last = "${steps.last} $text";
    }
  }
  return steps;
}
