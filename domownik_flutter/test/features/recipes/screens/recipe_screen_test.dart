import "dart:async";

import "package:domownik/core/link_opener.dart";
import "package:domownik/features/recipes/api/recipe_detail_provider.dart";
import "package:domownik/features/recipes/models/recipe_detail.dart";
import "package:domownik/features/recipes/recipes.dart";
import "package:domownik/features/recipes/widgets/ingredient_row.dart";
import "package:domownik/i18n/strings.g.dart";
import "package:domownik/providers/attachments_provider.dart";
import "package:domownik/providers/shopping_list_keys_provider.dart";
import "package:domownik/providers/shopping_list_writer.dart";
import "package:domownik/theme/app_icons.dart";
import "package:domownik/utils/add_shopping_items.dart";
import "package:domownik/utils/product_key.dart";
import "package:domownik/widgets/undo_snackbar.dart";
import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter_test/flutter_test.dart";
import "package:spot/spot.dart";

import "../../../testing/fake_household.dart";
import "../../../testing/pump_app.dart";

final _at = DateTime.utc(2026, 12, 5);
final _id = UuidValue.fromString("01900000-0000-7000-8000-000000000301");

class _FakeWriter extends ShoppingListWriter {
  final added = <NewShoppingItem>[];

  @override
  Future<List<ShoppingItem>> add(
    List<NewShoppingItem> items, {
    required ShoppingSource source,
    String? sourceLabel,
  }) async {
    added.addAll(items);
    return const [];
  }
}

void main() {
  testWidgets("shows the whole recipe and sends the missing ingredients for the chosen servings", (tester) async {
    usePhoneSize(tester);
    final writer = _FakeWriter();
    Ingredient ingredient(int index, String name, {String? section}) => Ingredient(
      id: UuidValue.fromString("01900000-0000-7000-8000-00000000040$index"),
      recipeId: _id,
      name: name,
      quantity: 1,
      unit: "l",
      section: section,
      position: index,
    );
    final detail = RecipeDetail(
      recipe: Recipe(
        id: _id,
        title: "Żurek",
        servings: 4,
        totalMinutes: 60,
        tags: "zupa",
        notes: "Mniej soli",
        favorite: false,
        createdAt: _at,
        updatedAt: _at,
      ),
      ingredients: [ingredient(1, "Zakwas"), ingredient(2, "Śmietana", section: "Do podania")].toIList(),
      steps: [RecipeStep(recipeId: _id, text: "Podsmaż cebulę.", position: 0)].toIList(),
      cookLogs: [CookLog(recipeId: _id, cookedOn: _at, cookedBy: fixtureHouseholdState().members.first.id, rating: 5)]
          .toIList(),
    );
    int? cooked;
    await pumpApp(
      tester,
      RecipeScreen(id: _id, onBack: () {}, onEdit: () {}, onCook: (servings) => cooked = servings),
      overrides: [
        ...widgetTestOverrides(),
        recipeDetailProvider(_id).overrideWith((ref) => Stream.value(detail)),
        shoppingListKeysProvider.overrideWith((ref) => Stream.value({productKey("Śmietana")}.lock)),
        shoppingListWriterProvider.overrideWith(() => writer),
        recordAttachmentsProvider(_id.uuid).overrideWith((ref) => Stream.value(const IListConst([]))),
      ],
    );
    await tester.pumpAndSettle();
    for (final text in [
      "zupa",
      t.recipes.minutes(n: 60),
      "DO PODANIA",
      "Podsmaż cebulę.",
      "Mniej soli",
      t.recipes.rating(name: "Szymon", rating: 5),
    ]) {
      spotText(text).existsOnce();
    }
    spot<IngredientRow>().withChild(spotText("Śmietana")).spotText(t.recipes.onList).existsOnce();

    await tester.tap(find.bySemanticsLabel(t.recipes.moreServings));
    await tester.pumpAndSettle();
    await tester.tap(find.text("Zakwas"));
    await tester.pumpAndSettle();
    await act.tap(spotText(t.recipes.addMissing(n: 1)));
    await tester.pump();
    expect(writer.added.single.name, "Zakwas");
    expect(writer.added.single.quantity, 1.25);
    hideUndoSnackbar();
    await tester.pumpAndSettle();
    spotText(t.recipes.addMissing(n: 1)).doesNotExist();

    await tester.ensureVisible(find.text(t.recipes.cook));
    await tester.tap(find.text(t.recipes.cook));
    expect(cooked, 5);
  });

  testWidgets(
    "servings follow an edited recipe; the link opens or copies; an ingredient on the list can be missing too",
    (tester) async {
      usePhoneSize(tester);
      RecipeDetail detail(int servings) => RecipeDetail(
        recipe: Recipe(
          id: _id,
          title: "Żurek",
          servings: servings,
          tags: "",
          sourceUrl: "https://example.com/zurek",
          favorite: false,
          createdAt: _at,
          updatedAt: _at,
        ),
        ingredients: [
          Ingredient(
            id: UuidValue.fromString("01900000-0000-7000-8000-000000000401"),
            recipeId: _id,
            name: "Mąka",
            quantity: 600,
            unit: "g",
            position: 0,
          ),
        ].toIList(),
      );
      final details = StreamController<RecipeDetail?>();
      addTearDown(details.close);
      final opened = <Uri>[];
      await pumpApp(
        tester,
        RecipeScreen(id: _id, onBack: () {}, onEdit: () {}, onCook: (_) {}),
        overrides: [
          ...widgetTestOverrides(),
          linkOpenerProvider.overrideWithValue((uri) async {
            opened.add(uri);
            return true;
          }),
          recipeDetailProvider(_id).overrideWith((ref) => details.stream),
          shoppingListKeysProvider.overrideWith((ref) => Stream.value({productKey("mąki")}.lock)),
          recordAttachmentsProvider(_id.uuid).overrideWith((ref) => Stream.value(const IListConst([]))),
        ],
      );
      details.add(detail(4));
      await tester.pump();
      await tester.pumpAndSettle();
      details.add(detail(6));
      await tester.pumpAndSettle();
      spotText("600 g").existsOnce();

      spot<IngredientRow>().spotText(t.recipes.onList).existsOnce();
      await tester.tap(find.text("Mąka"));
      await tester.pumpAndSettle();
      spotText(t.recipes.addMissing(n: 1)).existsOnce();

      await tester.ensureVisible(find.text("https://example.com/zurek"));
      await tester.tap(find.text("https://example.com/zurek"));
      await tester.pump();
      expect(opened, [Uri.parse("https://example.com/zurek")]);
      spotText(t.common.copied).doesNotExist();
      await tester.tap(find.byIcon(AppIcons.copy));
      await tester.pump();
      spotText(t.common.copied).existsOnce();
      hideUndoSnackbar();
      await tester.pumpAndSettle();
    },
  );
}
