import "package:domownik/features/recipes/utils/recipe_photo_text.dart";
import "package:flutter_test/flutter_test.dart";

void main() {
  test("a cookbook page: title, servings, time, ingredients and steps joined across lines", () {
    final photo = parseRecipePhoto("""
Zupa krem z dyni
4 porcje · 45 min
Składniki:
• 1 kg dyni
- 2 marchewki
1 l bulionu
Przygotowanie
1. Dynię obierz i pokrój
w kostkę.
2. Gotuj w bulionie
20 minut, zmiksuj.
""");
    expect(photo.title, "Zupa krem z dyni");
    expect(photo.servings, 4);
    expect(photo.minutes, 45);
    expect(photo.ingredients, "1 kg dyni\n2 marchewki\n1 l bulionu");
    expect(photo.steps, "Dynię obierz i pokrój w kostkę.\nGotuj w bulionie 20 minut, zmiksuj.");
  });

  test("without headings: lines with an amount are ingredients", () {
    final photo = parseRecipePhoto("Placki\n2 jajka\n300 g mąki\nWymieszaj wszystko.\nSmaż na złoto.");
    expect(photo.title, "Placki");
    expect(photo.ingredients, "2 jajka\n300 g mąki");
    expect(photo.steps, "Wymieszaj wszystko.\nSmaż na złoto.");
    expect(photo.servings, isNull);
  });
}
