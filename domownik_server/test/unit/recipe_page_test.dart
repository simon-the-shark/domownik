import "package:domownik_server/src/generated/protocol.dart";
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

  group("pages that don't keep to the rules", () {
    WebRecipe? recipe(String json) => parseRecipePage("""<script type="application/ld+json">$json</script>""", url);

    test("line breaks inside texts, CDATA and a semicolon at the end", () {
      expect(recipe('{"@type":"Recipe","name":"Zupa\n\tdnia"}')?.name, "Zupa dnia");
      expect(recipe('//<![CDATA[\n{"@type":"Recipe","name":"Zupa"}\n//]]>')?.name, "Zupa");
      expect(recipe('<!-- [{"@type":"Recipe","name":"Zupa"}]; -->')?.name, "Zupa");
    });

    test("instructions as HTML split into steps", () {
      for (final html in [
        r"<ol><li>Pokrój\ncebulę.</li><li>Gotuj.</li></ol>",
        "<p>Pokrój cebulę.</p><p>Gotuj.</p>",
        "Pokrój cebulę.<br/>Gotuj.",
        "&lt;p&gt;Pokrój cebulę.&lt;/p&gt;&lt;p&gt;Gotuj.&lt;/p&gt;",
      ]) {
        final json = '{"@type":"Recipe","name":"Zupa","recipeInstructions":"$html"}';
        expect(recipe(json)?.steps, ["Pokrój cebulę.", "Gotuj."], reason: html);
      }
    });

    test("entities of recipes", () {
      final draft = recipe(
        '{"@type":"Recipe","name":"Zupa","recipeIngredient":["&frac12; szklanki mleka","180&deg;C &ndash; 5 &lt; 6"]}',
      );
      expect(draft?.ingredients, ["½ szklanki mleka", "180°C – 5 < 6"]);
    });

    test("servings", () {
      const expected = {
        '"Blacha 24x28 cm, 12 porcji"': 12,
        '"4-6 osób"': 4,
        '"4"': 4,
        '["4", "4 porcje"]': 4,
        "6": 6,
        "4.0": 4,
        "0": null,
        '"tortownica 26 cm"': null,
        '"99999999999999999999999"': null,
      };
      for (final MapEntry(key: value, value: servings) in expected.entries) {
        final json = '{"@type":"Recipe","name":"Zupa","recipeYield":$value}';
        expect(recipe(json)?.servings, servings, reason: value);
      }
    });

    test("a duration with every part", () {
      expect(recipe('{"@type":"Recipe","name":"Zupa","totalTime":"P0Y0M0DT0H45M0.000S"}')?.minutes, 45);
    });

    test("an apostrophe in the title of the page", () {
      const html = """<meta content="Placek d'Artagnan" property="og:title">""";
      expect(parseRecipePage(html, url)?.name, "Placek d'Artagnan");
    });
  });

  test("a hostile page is read in no time", () {
    const size = 1024 * 1024;
    String many(String part) => part * (size ~/ part.length);
    final watch = Stopwatch()..start();
    for (final html in [
      many("<meta "),
      "${many("<meta ")}>",
      many("<meta property="),
      many("<script "),
      many("<script type='application/ld+json'>"),
      "<title>${many("<")}</title>",
      "<title>${many("&lt;a")}</title>",
      '<script type="application/ld+json">${many("[")}${many("]")}</script>',
      '<script type="application/ld+json">{"@type":"Recipe","name":"${many("<")}","image":${many("[")}${many("]")}}</script>',
    ]) {
      parseRecipePage(html, url);
    }
    expect(watch.elapsed, lessThan(const Duration(seconds: 10)));
  });
}
