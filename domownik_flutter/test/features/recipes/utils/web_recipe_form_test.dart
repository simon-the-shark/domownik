import "package:domownik/features/recipes/models/recipe_form.dart";
import "package:domownik/features/recipes/utils/web_recipe_form.dart";
import "package:domownik_client/domownik_client.dart";
import "package:flutter_test/flutter_test.dart";

void main() {
  test("what the page doesn't have keeps what was typed", () {
    const typed = RecipeForm(title: "Żurek babci", servings: "3", ingredients: "1 l zakwasu", steps: "Zagotuj.");
    final form = webRecipeForm(
      WebRecipe(name: "", sourceUrl: "https://www.example.com/a", ingredients: ["2 jajka"], steps: []),
      typed,
    );
    expect((form.title, form.servings, form.ingredients, form.steps), ("Żurek babci", "3", "2 jajka", "Zagotuj."));
    expect(form.source, "example.com");
  });
}
