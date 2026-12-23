import "package:domownik_server/src/web/recipe_page.dart";
import "package:test/test.dart";

void main() {
  final url = Uri.parse("https://example.com/przepisy/pierogi");

  test("reads a schema.org recipe from JSON-LD inside a graph", () {
    const html = """
<html><head>
<script type="application/ld+json">
{"@context":"https://schema.org","@graph":[{"@type":"WebPage","name":"x"},
 {"@type":["Recipe"],"name":"Pierogi &amp; ruskie","image":[{"url":"/img/p.jpg"}],"recipeYield":["4 porcje"],
  "totalTime":"PT1H30M","recipeIngredient":["500 g mąki","<b>2</b> jajka"],
  "recipeInstructions":[{"@type":"HowToSection","itemListElement":[{"@type":"HowToStep","text":"Zagnieć ciasto."}]},
   {"@type":"HowToStep","text":"Lep pierogi."}]}]}
</script></head></html>""";
    final draft = parseRecipePage(html, url)!;
    expect(draft.name, "Pierogi & ruskie");
    expect(draft.imageUrl, "https://example.com/img/p.jpg");
    expect(draft.servings, 4);
    expect(draft.minutes, 90);
    expect(draft.ingredients, ["500 g mąki", "2 jajka"]);
    expect(draft.steps, ["Zagnieć ciasto.", "Lep pierogi."]);
  });

  test("adds prep and cook time and splits instructions given as text", () {
    const html = r"""
<script type='application/ld+json'>{"@type":"Recipe","name":"Zupa","prepTime":"PT10M","cookTime":"PT20M",
"recipeInstructions":"Pokrój.\nGotuj."}</script>""";
    final draft = parseRecipePage(html, url)!;
    expect(draft.minutes, 30);
    expect(draft.steps, ["Pokrój.", "Gotuj."]);
  });

  test("a picture address that can't be read leaves the recipe without a picture", () {
    const html = """
<script type="application/ld+json">{"@type":"Recipe","name":"Zupa","image":"https://[zepsuty/x.jpg"}</script>""";
    final draft = parseRecipePage(html, url)!;
    expect(draft.name, "Zupa");
    expect(draft.imageUrl, isNull);
  });

  test("falls back to the Open Graph title and picture", () {
    const html = """
<head><meta property="og:title" content="Sernik babci"><meta property="og:image" content="https://cdn.example.com/s.jpg">
</head>""";
    final draft = parseRecipePage(html, url)!;
    expect(draft.name, "Sernik babci");
    expect(draft.imageUrl, "https://cdn.example.com/s.jpg");
    expect(draft.ingredients, isEmpty);
  });

  test("a character number that doesn't exist doesn't break the page", () {
    const html = "<title>Zupa &#x110000; &#xD800; &amp;amp; ry&#380;</title>";
    expect(parseRecipePage(html, url)!.name, "Zupa &amp; ryż");
  });

  test("gives up on a page without a recipe or a title", () {
    expect(parseRecipePage("<html><body>nic</body></html>", url), isNull);
  });
}
