import "package:domownik/features/recipes/utils/parse_recipe_text.dart";
import "package:domownik/features/recipes/utils/split_tags.dart";
import "package:domownik/utils/product_key.dart";
import "package:flutter_test/flutter_test.dart";

void main() {
  test("parses ingredients with groups", () {
    final items = parseIngredients("300 g białej kiełbasy\n- 2 szt. cebuli\n\nSos:\n1 łyżka miodu\nsól");
    expect(items.map((item) => (item.name, item.quantity, item.unit, item.section)), [
      ("Białej kiełbasy", 300, "g", null),
      ("Cebuli", 2, "szt.", null),
      ("Miodu", 1, "łyżka", "Sos"),
      ("Sól", null, null, "Sos"),
    ]);
  });

  test("ingredients survive a round trip through the edit text", () {
    const text = "300 g Kiełbasa\nSos:\n2 Jajka";
    final items = parseIngredients(text);
    expect(ingredientsToText(items), text);
    expect(ingredientsToText(parseIngredients("1500 g Mąka\n0,125 l Mleko")), "1500 g Mąka\n0,125 l Mleko");
  });

  test("steps drop numbering and empty lines", () {
    expect(parseSteps("1. Podsmaż cebulę.\n\n2) Gotuj 20 minut."), ["Podsmaż cebulę.", "Gotuj 20 minut."]);
    expect(parseSteps("1.5 szklanki mleka zagotuj."), ["1.5 szklanki mleka zagotuj."]);
  });

  test("finds timers in steps", () {
    expect(findTimer("Gotuj 20 minut na małym ogniu."), const Duration(minutes: 20));
    expect(findTimer("Piecz 45 min."), const Duration(minutes: 45));
    expect(findTimer("Simmer for 10 minutes"), const Duration(minutes: 10));
    expect(findTimer("Odstaw na 2 godziny"), const Duration(hours: 2));
    expect(findTimer("Piecz 1,5 h"), const Duration(minutes: 90));
    expect(findTimer("Piecz 1 godzinę 30 minut"), const Duration(minutes: 90));
    expect(findTimer("Gotuj 1 h 20 min."), const Duration(minutes: 80));
    expect(findTimer("Duś 1 godz. 15 min"), const Duration(minutes: 75));
    expect(findTimer("Piecz godzinę i 10 minut"), const Duration(minutes: 70));
    expect(findTimer("Odstaw na pół godziny"), const Duration(minutes: 30));
    expect(findTimer("Odstaw na kwadrans"), const Duration(minutes: 15));
    expect(findTimer("Dodaj 2 jajka"), isNull);
    expect(findTimer("Mieszaj co godzinę"), isNull);
  });

  test("tags are trimmed, lowercased and unique", () {
    expect(splitTags(" Obiad, szybkie,,obiad "), ["obiad", "szybkie"]);
    expect(joinTags(["Zupa ", "obiad", "zupa"]), "zupa, obiad");
  });

  test("product keys match word forms", () {
    expect(productKey("Cebula"), productKey("cebule"));
    expect(productKey("jajka"), productKey("Jajko"));
    expect(productKey("mleko"), isNot(productKey("masło")));
  });
}
