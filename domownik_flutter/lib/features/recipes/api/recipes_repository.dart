import "package:clock/clock.dart";
import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";

import "../../../providers/attachments_provider.dart";
import "../../../providers/household_provider.dart";
import "../../../providers/sync_session_provider.dart";
import "../../../utils/dates.dart";
import "../../../utils/store_changes.dart";
import "../models/recipe_detail.dart";
import "../models/recipe_draft.dart";

part "recipes_repository.g.dart";

/// All recipes from the local database, by title. Ingredients and steps are written with their recipe in one
/// transaction.
@riverpod
class RecipesRepository extends _$RecipesRepository {
  @override
  Stream<IList<Recipe>> build() async* {
    final session = await ref.watch(syncSessionProvider.future);
    yield* Recipe.db.watch(session, orderBy: (t) => t.title).map((rows) => rows.toIList());
  }

  /// Creates or updates the recipe from [draft] (ingredients and steps are replaced) and returns its id.
  Future<UuidValue> save(RecipeDraft draft, {Recipe? existing}) {
    final now = clock.now().toUtc();
    return writeInHousehold(ref, (session, transaction) async {
      final fields = (
        title: draft.title.trim(),
        servings: draft.servings,
        totalMinutes: draft.totalMinutes,
        source: draft.source,
        sourceUrl: draft.sourceUrl,
        tags: draft.tags,
        notes: draft.notes,
      );
      final Recipe recipe;
      if (existing == null) {
        recipe = await Recipe.db.insertRow(
          session,
          Recipe(
            title: fields.title,
            servings: fields.servings,
            totalMinutes: fields.totalMinutes,
            source: fields.source,
            sourceUrl: fields.sourceUrl,
            tags: fields.tags,
            notes: fields.notes,
            favorite: false,
            createdAt: now,
            updatedAt: now,
          ),
          transaction: transaction,
        );
      } else {
        recipe = await existing
            .copyWith(
              title: fields.title,
              servings: fields.servings,
              totalMinutes: fields.totalMinutes,
              source: fields.source,
              sourceUrl: fields.sourceUrl,
              tags: fields.tags,
              notes: fields.notes,
              updatedAt: now,
            )
            .storeChanges(session, since: existing, transaction: transaction);
        await Ingredient.db.deleteWhere(session, where: (t) => t.recipeId.equals(recipe.id), transaction: transaction);
        await RecipeStep.db.deleteWhere(session, where: (t) => t.recipeId.equals(recipe.id), transaction: transaction);
      }
      final id = recipe.id!;
      await Ingredient.db.insert(session, [
        for (final (index, item) in draft.ingredients.indexed)
          Ingredient(
            recipeId: id,
            name: item.name,
            quantity: item.quantity,
            unit: item.unit,
            section: item.section,
            position: index,
          ),
      ], transaction: transaction);
      await RecipeStep.db.insert(session, [
        for (final (index, text) in draft.steps.indexed) RecipeStep(recipeId: id, text: text, position: index),
      ], transaction: transaction);
      return id;
    });
  }

  Future<void> setFavorite(Recipe recipe, {required bool favorite}) => writeInHousehold(
    ref,
    (session, transaction) =>
        recipe.copyWith(favorite: favorite).storeChanges(session, since: recipe, transaction: transaction),
  );

  /// Deletes the recipe with its ingredients, steps and history; [restore] puts it back (under a new id).
  /// Returns the recipe's files for [restore].
  Future<List<Attachment>> delete(RecipeDetail detail) async {
    final owned = detail.recipe.id;
    final files = owned == null
        ? const <Attachment>[]
        : await ref.read(attachmentWriterProvider.notifier).deleteOwned(owned);
    await writeInHousehold(ref, (session, transaction) async {
      final id = detail.recipe.id!;
      await Ingredient.db.deleteWhere(session, where: (t) => t.recipeId.equals(id), transaction: transaction);
      await RecipeStep.db.deleteWhere(session, where: (t) => t.recipeId.equals(id), transaction: transaction);
      await CookLog.db.deleteWhere(session, where: (t) => t.recipeId.equals(id), transaction: transaction);
      await Recipe.db.deleteRow(session, detail.recipe, transaction: transaction);
    });
    return files;
  }

  Future<void> restore(RecipeDetail detail, [List<Attachment> files = const []]) async {
    final id = await writeInHousehold(ref, (session, transaction) async {
      final recipe = await Recipe.db.insertRow(session, detail.recipe.copyWith(id: null), transaction: transaction);
      final id = recipe.id!;
      await Ingredient.db.insert(session, [
        for (final item in detail.ingredients) item.copyWith(id: null, recipeId: id),
      ], transaction: transaction);
      await RecipeStep.db.insert(session, [
        for (final step in detail.steps) step.copyWith(id: null, recipeId: id),
      ], transaction: transaction);
      await CookLog.db.insert(session, [
        for (final log in detail.cookLogs) log.copyWith(id: null, recipeId: id),
      ], transaction: transaction);
      return id;
    });
    await ref.read(attachmentWriterProvider.notifier).restoreOwned(files, ownerId: id);
  }

  /// "Cooked it today", with the cook's optional 1–5 rating.
  Future<void> logCooked(UuidValue recipeId, {int? rating}) => writeInHousehold(ref, (session, transaction) async {
    final me = await myMemberId(ref, session, transaction: transaction);
    await CookLog.db.insertRow(
      session,
      CookLog(recipeId: recipeId, cookedOn: storeDay(today()), cookedBy: me, rating: rating),
      transaction: transaction,
    );
  });
}
