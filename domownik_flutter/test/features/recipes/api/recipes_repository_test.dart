import "package:domownik/features/recipes/api/recipe_detail_provider.dart";
import "package:domownik/features/recipes/api/recipes_repository.dart";
import "package:domownik/features/recipes/models/recipe_detail.dart";
import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter_test/flutter_test.dart";

import "../../../testing/create_container.dart";
import "../../../testing/fake_household.dart";

void main() {
  test("saves, edits, rates, deletes and restores a recipe", () async {
    final fake = await FakeHousehold.create();
    final container = fake.container();
    final repository = container.read(recipesRepositoryProvider.notifier);
    container.listen(recipesRepositoryProvider, (_, _) {});

    final id = await repository.save((
      title: "Żurek",
      servings: 4,
      totalMinutes: 45,
      source: null,
      sourceUrl: null,
      tags: "zupa",
      notes: null,
      ingredients: [
        (name: "Kiełbasa", quantity: 300, unit: "g", section: null),
        (name: "Jajka", quantity: 4, unit: "szt.", section: null),
      ],
      steps: ["Gotuj 20 minut."],
    ));

    final detail = await readAsync(
      container,
      recipeDetailProvider(id),
      container.read(recipeDetailProvider(id).future),
    );
    expect(detail!.ingredients.map((item) => item.name), ["Kiełbasa", "Jajka"]);
    expect(detail.steps.single.text, "Gotuj 20 minut.");

    await repository.save((
      title: "Żurek z jajkiem",
      servings: 2,
      totalMinutes: null,
      source: "od mamy",
      sourceUrl: null,
      tags: "zupa, obiad",
      notes: "mniej soli",
      ingredients: [(name: "Zakwas", quantity: 0.5, unit: "l", section: null)],
      steps: const [],
    ), existing: detail.recipe);
    await repository.logCooked(id, rating: 5);

    expect((await Recipe.db.findById(fake.session, id))?.title, "Żurek z jajkiem");
    expect((await Ingredient.db.find(fake.session)).map((item) => item.name), ["Zakwas"]);
    expect(await RecipeStep.db.count(fake.session), 0);
    final log = (await CookLog.db.find(fake.session)).single;
    expect((log.cookedBy, log.rating), (fake.me.id, 5));

    final snapshot = RecipeDetail(
      recipe: (await Recipe.db.findById(fake.session, id))!,
      ingredients: (await Ingredient.db.find(fake.session)).toIList(),
      cookLogs: (await CookLog.db.find(fake.session)).toIList(),
    );
    await repository.delete(snapshot);
    expect(await Recipe.db.count(fake.session), 0);
    expect(await Ingredient.db.count(fake.session), 0);

    await repository.restore(snapshot);
    final restored = (await Recipe.db.find(fake.session)).single;
    expect(restored.title, "Żurek z jajkiem");
    expect(await Ingredient.db.count(fake.session, where: (t) => t.recipeId.equals(restored.id)), 1);
    expect(await CookLog.db.count(fake.session, where: (t) => t.recipeId.equals(restored.id)), 1);
  });
}
