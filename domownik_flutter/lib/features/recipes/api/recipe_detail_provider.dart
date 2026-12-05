import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";

import "../../../providers/sync_session_provider.dart";
import "../models/recipe_detail.dart";

part "recipe_detail_provider.g.dart";

/// One recipe with ingredients, steps and history; null when it doesn't exist (deleted, or a bad link).
@riverpod
Stream<RecipeDetail?> recipeDetail(Ref ref, UuidValue id) async* {
  final session = await ref.watch(syncSessionProvider.future);
  yield* Recipe.db
      .watch(session, where: (t) => t.id.equals(id), alsoTriggerOnTables: [Ingredient.t, RecipeStep.t, CookLog.t])
      .asyncMap((rows) async {
        final recipe = rows.firstOrNull;
        if (recipe == null) return null;
        final ingredients = await Ingredient.db.find(
          session,
          where: (t) => t.recipeId.equals(id),
          orderBy: (t) => t.position,
        );
        final steps = await RecipeStep.db.find(
          session,
          where: (t) => t.recipeId.equals(id),
          orderBy: (t) => t.position,
        );
        final logs = await CookLog.db.find(session, where: (t) => t.recipeId.equals(id), orderBy: (t) => t.cookedOn);
        return RecipeDetail(
          recipe: recipe,
          ingredients: ingredients.toIList(),
          steps: steps.toIList(),
          cookLogs: logs.toIList(),
        );
      });
}
