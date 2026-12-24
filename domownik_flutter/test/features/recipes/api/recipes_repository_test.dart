import "package:domownik/features/recipes/api/recipe_detail_provider.dart";
import "package:domownik/features/recipes/api/recipes_repository.dart";
import "package:domownik/features/recipes/models/recipe_detail.dart";
import "package:domownik/features/recipes/models/recipe_draft.dart";
import "package:domownik/providers/auth_provider.dart";
import "package:domownik/providers/sync_session_provider.dart";
import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter_test/flutter_test.dart";
import "package:serverpod_database/serverpod_database.dart" show DatabaseSession;
import "package:serverpod_offline_sync_client/serverpod_offline_sync_client.dart" show OfflineSyncDatabaseSession;

import "../../../testing/create_container.dart";
import "../../../testing/fake_household.dart";
import "../../../testing/local_session.dart";
import "../../../testing/sync_phones.dart";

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
    ), existing: detail);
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

  test("rates and restores a recipe that no list is open for", () async {
    final fake = await FakeHousehold.create();
    final container = fake.container();
    final id = await container.read(recipesRepositoryProvider.notifier).save(_draft(["Mąka"], ["Zagnieć."]));
    final repository = container.read(recipesRepositoryProvider.notifier);
    await Future<void>.delayed(Duration.zero);

    await repository.logCooked(id, rating: 4);
    final detail = await _stored(fake.session, id);
    await repository.delete(detail);
    await repository.restore(detail);
    expect((await Recipe.db.find(fake.session)).single.title, "Ciasto");
    expect(await CookLog.db.count(fake.session), 1);
  });

  test("an edit keeps the rows it does not touch and the exact amounts", () async {
    final fake = await FakeHousehold.create();
    final repository = fake.container().read(recipesRepositoryProvider.notifier);
    final id = await repository.save(_draft(["Mąka", "Cukier", "Jajka"], ["Zagnieć.", "Piecz."]));
    final flour = (await _stored(fake.session, id)).ingredients.first;
    await Ingredient.db.updateRow(fake.session, flour.copyWith(quantity: 1 / 3));
    final before = await _stored(fake.session, id);

    final lines = [
      for (final item in before.ingredients)
        if (item.name != "Cukier")
          (
            name: item.name,
            quantity: item.name == "Mąka" ? 0.3333 : item.quantity,
            unit: item.unit,
            section: item.section,
          ),
      (name: "Sól", quantity: null, unit: null, section: null),
    ];
    await repository.save((
      title: "Ciasto",
      servings: 4,
      totalMinutes: null,
      source: null,
      sourceUrl: null,
      tags: "",
      notes: null,
      ingredients: lines,
      steps: ["Zagnieć.", "Piecz 20 minut."],
    ), existing: before);

    final after = await _stored(fake.session, id);
    expect(after.ingredients.map((item) => item.name), ["Mąka", "Jajka", "Sól"]);
    expect(after.ingredients.first.quantity, 1 / 3);
    expect(after.ingredients[1].id, before.ingredients[2].id);
    expect(after.steps.map((step) => step.text), ["Zagnieć.", "Piecz 20 minut."]);
    expect(after.steps.map((step) => step.id), before.steps.map((step) => step.id));
  });

  test("two people editing one recipe at once don't double it", () async {
    final userId = const Uuid().v7obj();
    final server = await createLocalSession(userId);
    final mine = await createLocalSession(userId);
    final theirs = await createLocalSession(userId);
    RecipesRepository repositoryOn(OfflineSyncDatabaseSession session) => createContainer(
      overrides: [
        authProvider.overrideWith(() => FakeAuth(userId)),
        syncSessionProvider.overrideWith((ref) => Future.syncValue(session)),
      ],
    ).read(recipesRepositoryProvider.notifier);
    final id = await repositoryOn(mine).save(_draft(["Mąka", "Jajka"], ["Zagnieć."]));
    await syncPhones(mine, server);
    await syncPhones(theirs, server);

    final (mineBefore, theirsBefore) = (await _stored(mine, id), await _stored(theirs, id));
    await repositoryOn(mine).save(_draft(["Mąka", "Jajka"], ["Zagnieć mocno."]), existing: mineBefore);
    await repositoryOn(theirs).save(_draft(["Mąka tortowa", "Jajka"], ["Zagnieć."]), existing: theirsBefore);
    await syncPhones(mine, server);
    await syncPhones(theirs, server);
    await syncPhones(mine, server);

    for (final session in [mine, theirs]) {
      final merged = await _stored(session, id);
      expect(merged.ingredients.map((item) => item.name), ["Mąka tortowa", "Jajka"]);
      expect(merged.steps.map((step) => step.text), ["Zagnieć mocno."]);
    }
  });
}

RecipeDraft _draft(List<String> ingredients, List<String> steps) => (
  title: "Ciasto",
  servings: 4,
  totalMinutes: null,
  source: null,
  sourceUrl: null,
  tags: "",
  notes: null,
  ingredients: [for (final name in ingredients) (name: name, quantity: 1, unit: null, section: null)],
  steps: steps,
);

Future<RecipeDetail> _stored(DatabaseSession session, UuidValue id) async => RecipeDetail(
  recipe: (await Recipe.db.findById(session, id))!,
  ingredients: (await Ingredient.db.find(session, orderBy: (t) => t.position)).toIList(),
  steps: (await RecipeStep.db.find(session, orderBy: (t) => t.position)).toIList(),
  cookLogs: (await CookLog.db.find(session)).toIList(),
);
