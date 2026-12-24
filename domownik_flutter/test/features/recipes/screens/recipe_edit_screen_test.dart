import "package:domownik/core/photo_taker.dart";
import "package:domownik/features/recipes/api/recipe_importer.dart";
import "package:domownik/features/recipes/api/recipes_repository.dart";
import "package:domownik/features/recipes/models/recipe_detail.dart";
import "package:domownik/features/recipes/models/recipe_draft.dart";
import "package:domownik/features/recipes/recipes.dart";
import "package:domownik/i18n/strings.g.dart";
import "package:domownik/models/pending_attachment.dart";
import "package:domownik/widgets/undo_snackbar.dart";
import "package:domownik_client/domownik_client.dart";
import "package:flutter/widgets.dart";
import "package:flutter_test/flutter_test.dart";
import "package:spot/spot.dart";

import "../../../testing/fake_assistant.dart";
import "../../../testing/fake_household.dart";
import "../../../testing/pump_app.dart";

class _FakeImporter extends RecipeImporter {
  @override
  Future<WebRecipe> fromUrl(String url) async => switch (url) {
    "https://www.kwestiasmaku.com/zurek" => WebRecipe(
      name: "Żurek",
      sourceUrl: url,
      imageUrl: "https://www.kwestiasmaku.com/zurek.jpg",
      servings: 6,
      ingredients: ["1 l zakwasu", "2 jajka"],
      steps: ["Zagotuj.", "Podaj."],
    ),
    _ => throw WebFetchException(reason: WebFetchError.notFound),
  };

  @override
  Future<PendingAttachment?> picture(String url) async => fakePhoto("zurek.jpg");
}

class _BrokenRepository extends RecipesRepository {
  @override
  Future<UuidValue> save(RecipeDraft draft, {RecipeDetail? existing}) async => throw Exception("no database");
}

void main() {
  testWidgets("a recipe that could not be saved says so and stays open", (tester) async {
    usePhoneSize(tester);
    var saved = false;
    await pumpApp(
      tester,
      RecipeEditScreen(id: null, onSaved: (_) => saved = true, onCancel: () {}, onDeleted: () {}),
      overrides: [...widgetTestOverrides(), recipesRepositoryProvider.overrideWith(_BrokenRepository.new)],
    );
    await tester.pump();
    await tester.enterText(find.byType(EditableText).at(1), "Szarlotka");
    await act.tap(spotText(t.common.save));
    await tester.pump();
    await tester.pump();
    spotText(t.common.saveError).existsOnce();
    expect(saved, isFalse);
    hideUndoSnackbar();
    await tester.pumpAndSettle();
  });

  testWidgets("a shared link fills the new recipe; a page without one says so", (tester) async {
    usePhoneSize(tester);
    await pumpApp(
      tester,
      RecipeEditScreen(
        id: null,
        importUrl: "https://www.kwestiasmaku.com/zurek",
        onSaved: (_) {},
        onCancel: () {},
        onDeleted: () {},
      ),
      overrides: [...widgetTestOverrides(), recipeImporterProvider.overrideWith(_FakeImporter.new)],
    );
    await tester.pump();
    await tester.pump();

    String field(int index) =>
        tester.widgetList<EditableText>(find.byType(EditableText)).elementAt(index).controller.text;
    expect(field(1), "Żurek");
    expect(field(2), "6");
    expect(field(4), "1 l zakwasu\n2 jajka");
    expect(
      tester.widgetList<EditableText>(find.byType(EditableText)).map((e) => e.controller.text),
      contains("kwestiasmaku.com"),
    );
    expect(find.bySemanticsLabel(RegExp("zurek.jpg")), findsWidgets);

    await tester.enterText(find.byType(EditableText).first, "https://example.com/blog");
    await act.tap(spotText(t.recipes.edit.import.button));
    await tester.pump();
    spotText(t.recipes.edit.import.notFound).existsOnce();
  });

  testWidgets("a photo of a recipe fills the empty fields and leaves what is not on it", (tester) async {
    usePhoneSize(tester);
    await pumpApp(
      tester,
      RecipeEditScreen(id: null, onSaved: (_) {}, onCancel: () {}, onDeleted: () {}),
      overrides: [
        ...widgetTestOverrides(
          assistant: FakeAssistant(
            () => RecipeReading(
              name: "Szarlotka",
              ingredients: ["1 kg jabłek", "3 jajka"],
              steps: ["Zagnieć.", "Piecz."],
            ),
          ),
        ),
        photoTakerProvider.overrideWithValue(FakePhotoTaker()),
      ],
    );
    await tester.pump();
    String field(int index) =>
        tester.widgetList<EditableText>(find.byType(EditableText)).elementAt(index).controller.text;
    final servings = field(2);
    await tester.tap(find.bySemanticsLabel(t.recipes.edit.photo).first);
    await tester.pumpAndSettle();
    expect(field(1), "Szarlotka");
    expect(field(2), servings);
    expect(field(4), "1 kg jabłek\n3 jajka");
    expect(field(5), "Zagnieć.\nPiecz.");
    spotTextWhere((text) => text.contains(t.recipes.edit.ingredientsShort)).existsAtLeastOnce();
  });
}
