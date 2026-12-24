import "package:domownik/features/recipes/api/recipe_detail_provider.dart";
import "package:domownik/features/recipes/models/recipe_detail.dart";
import "package:domownik/features/recipes/recipes.dart";
import "package:domownik/i18n/strings.g.dart";
import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter/widgets.dart";
import "package:flutter_test/flutter_test.dart";
import "package:spot/spot.dart";

import "../../../testing/fake_household.dart";
import "../../../testing/fake_notifications.dart";
import "../../../testing/pump_app.dart";

final _at = DateTime.utc(2026, 12, 5);
final _id = UuidValue.fromString("01900000-0000-7000-8000-000000000301");

void main() {
  testWidgets("walks through the steps and runs the timer", (tester) async {
    usePhoneSize(tester);
    final detail = RecipeDetail(
      recipe: Recipe(id: _id, title: "Żurek", servings: 4, tags: "", favorite: false, createdAt: _at, updatedAt: _at),
      ingredients: [
        Ingredient(recipeId: _id, name: "Zakwas", quantity: 1, unit: "l", position: 0),
        Ingredient(recipeId: _id, name: "sól", position: 1),
        Ingredient(recipeId: _id, name: "Chleb", section: "Grzanki", position: 2),
      ].toIList(),
      steps: [
        RecipeStep(recipeId: _id, text: "Podsmaż cebulę.", position: 0),
        RecipeStep(recipeId: _id, text: "Gotuj 2 minuty.", position: 1),
      ].toIList(),
    );
    final notifications = FakeNotifications();
    await pumpApp(
      tester,
      CookingScreen(id: _id, servings: 8, onClose: () {}),
      overrides: [
        ...widgetTestOverrides(notifications: notifications),
        recipeDetailProvider(_id).overrideWith((ref) => Stream.value(detail)),
      ],
    );
    await tester.pump();
    expect(find.textContaining("2 l", findRichText: true), findsOneWidget);
    expect(find.text("sól", findRichText: true), findsOneWidget);
    spotText("GRZANKI").existsOnce();

    await act.tap(spotText(t.recipes.cooking.next));
    await tester.pumpAndSettle();
    spotText("Podsmaż cebulę.").existsOnce();
    expect(find.textContaining(t.recipes.cooking.startTimer), findsNothing);

    await act.tap(spotText(t.recipes.cooking.next));
    await tester.pumpAndSettle();
    await act.tap(spotText("${t.recipes.cooking.startTimer} · 2:00"));
    expect(notifications.timer?.title, t.recipes.cooking.timerDone);
    expect(notifications.timer?.body, "Żurek");
    await tester.pump(const Duration(seconds: 61));
    expect(notifications.rung, isEmpty);
    spotText("0:59 · ${t.recipes.cooking.stopTimer}").existsOnce();
    await tester.pump(const Duration(seconds: 60));
    spotText(t.recipes.cooking.timerDone).existsOnce();
    spotText(t.recipes.cooking.finish).existsOnce();
    expect(notifications.rung, hasLength(1));

    await act.tap(spotText(t.recipes.cooking.timerDone));
    await tester.pump();
    await act.tap(spotText("${t.recipes.cooking.startTimer} · 2:00"));
    await tester.pump();
    expect(notifications.timer, isNotNull);
    await tester.pumpWidget(const SizedBox.shrink());
    expect(notifications.timer, isNull, reason: "closing the screen takes the notice back");
  });

  testWidgets("cooks from the notes when the recipe has no steps", (tester) async {
    usePhoneSize(tester);
    final detail = RecipeDetail(
      recipe: Recipe(
        id: _id,
        title: "Rosół",
        servings: 5,
        tags: "",
        notes: "Gotuj na małym ogniu 3 godziny.",
        favorite: false,
        createdAt: _at,
        updatedAt: _at,
      ),
    );
    await pumpApp(
      tester,
      CookingScreen(id: _id, servings: null, onClose: () {}),
      overrides: [...widgetTestOverrides(), recipeDetailProvider(_id).overrideWith((ref) => Stream.value(detail))],
    );
    await tester.pump();
    spotText("Gotuj na małym ogniu 3 godziny.").existsOnce();
    spotText(t.recipes.notes).existsOnce();
    spotText(t.recipes.cooking.finish).existsOnce();
  });

  testWidgets("says what is missing when the recipe is empty", (tester) async {
    usePhoneSize(tester);
    final detail = RecipeDetail(
      recipe: Recipe(id: _id, title: "Rosół", servings: 5, tags: "", favorite: false, createdAt: _at, updatedAt: _at),
    );
    await pumpApp(
      tester,
      CookingScreen(id: _id, servings: null, onClose: () {}),
      overrides: [...widgetTestOverrides(), recipeDetailProvider(_id).overrideWith((ref) => Stream.value(detail))],
    );
    await tester.pump();
    spotText(t.recipes.cooking.empty).existsOnce();
  });
}
