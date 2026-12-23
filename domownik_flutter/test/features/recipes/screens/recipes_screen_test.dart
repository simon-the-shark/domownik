import "package:domownik/config/motion_config.dart";
import "package:domownik/features/recipes/api/ingredient_index_provider.dart";
import "package:domownik/features/recipes/api/recipe_detail_provider.dart";
import "package:domownik/features/recipes/api/recipes_repository.dart";
import "package:domownik/features/recipes/models/recipe_detail.dart";
import "package:domownik/features/recipes/recipes.dart";
import "package:domownik/i18n/strings.g.dart";
import "package:domownik/providers/shopping_list_keys_provider.dart";
import "package:domownik/providers/shopping_list_writer.dart";
import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter/widgets.dart";
import "package:flutter_test/flutter_test.dart";
import "package:spot/spot.dart";

import "../../../testing/fake_household.dart";
import "../../../testing/pump_app.dart";

final _at = DateTime.utc(2026, 12, 5);
final _zurekId = UuidValue.fromString("01900000-0000-7000-8000-000000000101");

Recipe _recipe(UuidValue id, String title, String tags, {bool favorite = false}) => Recipe(
  id: id,
  title: title,
  servings: 4,
  totalMinutes: 45,
  tags: tags,
  favorite: favorite,
  createdAt: _at,
  updatedAt: _at,
);

final _recipes = [
  _recipe(_zurekId, "Żurek z jajkiem", "zupa, obiad", favorite: true),
  _recipe(UuidValue.fromString("01900000-0000-7000-8000-000000000102"), "Leczo", "obiad"),
];

class _FakeRecipes extends RecipesRepository {
  @override
  Stream<IList<Recipe>> build() => Stream.value(_recipes.toIList());
}

class _FakeWriter extends ShoppingListWriter {
  final added = <String>[];

  /// How long the database takes.
  static const time = Duration(milliseconds: 50);

  @override
  Future<List<ShoppingItem>> add(
    List<({String name, double? quantity, String? unit, ShopSection section})> items, {
    required ShoppingSource source,
    String? sourceLabel,
  }) async {
    added.addAll(items.map((item) => "${item.quantity} ${item.unit} ${item.name} ($sourceLabel)"));
    await Future<void>.delayed(time);
    return const [];
  }
}

void main() {
  testWidgets("searches by ingredient and filters favourites", (tester) async {
    usePhoneSize(tester);
    await pumpApp(
      tester,
      RecipesScreen(onOpen: (_) {}, onAdd: () {}, onBack: () {}),
      overrides: [
        ...widgetTestOverrides(),
        recipesRepositoryProvider.overrideWith(_FakeRecipes.new),
        ingredientIndexProvider.overrideWith((ref) => Stream.value({_zurekId: "biala kielbasa zakwas"}.lock)),
      ],
    );
    await tester.pump();
    spotText("Leczo").existsOnce();

    await tester.enterText(find.byType(EditableText), "kiełbasa");
    await tester.pump();
    spotText("Leczo").doesNotExist();
    spotText("Żurek z jajkiem").existsOnce();

    await tester.enterText(find.byType(EditableText), "");
    await act.tap(spotText(t.recipes.favorites));
    await tester.pumpAndSettle();
    spotText("Leczo").doesNotExist();
  });

  testWidgets("scales servings and adds missing ingredients to the list", (tester) async {
    usePhoneSize(tester);
    final writer = _FakeWriter();
    final detail = RecipeDetail(
      recipe: _recipes.first,
      ingredients: [
        Ingredient(
          id: UuidValue.fromString("01900000-0000-7000-8000-000000000201"),
          recipeId: _zurekId,
          name: "Cebula",
          quantity: 2,
          unit: "szt.",
          position: 0,
        ),
        Ingredient(
          id: UuidValue.fromString("01900000-0000-7000-8000-000000000202"),
          recipeId: _zurekId,
          name: "Jajka",
          quantity: 4,
          unit: "szt.",
          position: 1,
        ),
      ].toIList(),
    );
    await pumpApp(
      tester,
      RecipeScreen(id: _zurekId, onBack: () {}, onEdit: () {}, onCook: (_) {}),
      overrides: [
        ...widgetTestOverrides(),
        recipeDetailProvider(_zurekId).overrideWith((ref) => Stream.value(detail)),
        shoppingListKeysProvider.overrideWith((ref) => Stream.value({"jajk"}.lock)),
        shoppingListWriterProvider.overrideWith(() => writer),
      ],
    );
    await tester.pump();

    spotText(t.recipes.onList).existsOnce();
    await tester.tap(find.bySemanticsLabel(t.recipes.moreServings).first);
    await tester.pumpAndSettle();
    spotText(t.recipes.servings(n: 5)).existsOnce();

    await act.tap(spotText("Cebula"));
    await tester.pumpAndSettle();
    // A double tap adds once.
    await tester.tap(find.text(t.recipes.addMissing(n: 1)));
    await tester.pump();
    await tester.tap(find.text(t.recipes.addMissing(n: 1)));
    await tester.pump(_FakeWriter.time);
    await tester.pumpAndSettle();
    expect(writer.added, ["2.5 szt. Cebula (Żurek z jajkiem)"]);
    spotText(t.recipes.addedToList(n: 0)).existsOnce();
    await tester.pump(MotionConfig.undoVisible);
    await tester.pumpAndSettle();
  });
}
