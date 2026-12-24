import "package:clock/clock.dart";
import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";
import "package:serverpod_database/serverpod_database.dart";

import "../../../providers/attachments_provider.dart";
import "../../../providers/household_provider.dart";
import "../../../providers/sync_session_provider.dart";
import "../../../utils/dates.dart";
import "../../../utils/store_changes.dart";
import "../models/recipe_detail.dart";
import "../models/recipe_draft.dart";
import "../utils/match_rows.dart";
import "../utils/parse_recipe_text.dart";

part "recipes_repository.g.dart";

/// All recipes from the local database, by title. Ingredients and steps are written with their recipe in one
/// transaction.
///
/// Kept alive: a dish is rated and a deleted recipe brought back also where no list of recipes is open below (a recipe
/// opened from the search or a shared link).
@Riverpod(keepAlive: true)
class RecipesRepository extends _$RecipesRepository {
  @override
  Stream<IList<Recipe>> build() async* {
    final session = await ref.watch(syncSessionProvider.future);
    yield* Recipe.db.watch(session, orderBy: (t) => t.title).map((rows) => rows.toIList());
  }

  /// Creates the recipe from [draft], or stores what [draft] changes in [existing], and returns its id.
  ///
  /// Ingredients and steps nobody touched keep their rows: rewriting them all would leave the recipe with two sets when
  /// the other person edited it at the same time.
  Future<UuidValue> save(RecipeDraft draft, {RecipeDetail? existing}) {
    final now = clock.now().toUtc();
    return writeInHousehold(ref, (session, transaction) async {
      final before = existing?.recipe;
      final blank = Recipe(
        title: "",
        servings: draft.servings,
        tags: "",
        favorite: false,
        createdAt: now,
        updatedAt: now,
      );
      final edited = (before ?? blank).copyWith(
        title: draft.title.trim(),
        servings: draft.servings,
        totalMinutes: draft.totalMinutes,
        source: draft.source,
        sourceUrl: draft.sourceUrl,
        tags: draft.tags,
        notes: draft.notes,
        updatedAt: now,
      );
      final recipe = before == null
          ? await Recipe.db.insertRow(session, edited, transaction: transaction)
          : await edited.storeChanges(session, since: before, transaction: transaction);
      final id = recipe.id!;
      await _storeLines(
        session,
        transaction,
        rows: existing?.ingredients.toList() ?? const <Ingredient>[],
        lines: draft.ingredients,
        same: _sameIngredient,
        build: (row, line, position) => (row ?? Ingredient(recipeId: id, name: "", position: position)).copyWith(
          name: line.name,
          // The form shows four decimals of a third.
          quantity: row != null && _sameQuantity(row.quantity, line.quantity) ? row.quantity : line.quantity,
          unit: line.unit,
          section: line.section,
          position: position,
        ),
        together: const {"name", "quantity", "unit"},
      );
      await _storeLines(
        session,
        transaction,
        rows: existing?.steps.toList() ?? const <RecipeStep>[],
        lines: draft.steps,
        same: (row, text) => row.text == text,
        build: (row, text, position) =>
            (row ?? RecipeStep(recipeId: id, text: "", position: position)).copyWith(text: text, position: position),
      );
      return id;
    });
  }

  /// Turns the stored [rows] into [lines]: changes the ones that differ, adds the new ones, deletes the rest.
  Future<void> _storeLines<R extends TableRow<UuidValue?>, L>(
    DatabaseSession session,
    Transaction transaction, {
    required List<R> rows,
    required List<L> lines,
    required bool Function(R row, L line) same,
    required R Function(R? row, L line, int position) build,
    Set<String> together = const {},
  }) async {
    final matched = matchRows(rows, lines, same);
    final added = <R>[];
    for (final (index, line) in lines.indexed) {
      final row = matched[index];
      if (row == null) {
        added.add(build(null, line, index));
      } else if (await session.db.findById<R>(row.id!, transaction: transaction) != null) {
        await build(row, line, index).storeChanges(session, since: row, together: together, transaction: transaction);
      } else if (!same(row, line)) {
        // Deleted on the other phone while the form was open, and changed here: what was typed stays.
        added.add(build(null, line, index));
      }
    }
    if (added.isNotEmpty) await session.db.insert<R>(added, transaction: transaction);
    final removed = rows.where((row) => !matched.contains(row)).toList();
    if (removed.isNotEmpty) await session.db.delete<R>(removed, transaction: transaction);
  }

  Future<void> setFavorite(Recipe recipe, {required bool favorite}) => writeInHousehold(
    ref,
    (session, transaction) =>
        recipe.changeStored(session, (stored) => stored.copyWith(favorite: favorite), transaction: transaction),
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

bool _sameIngredient(Ingredient row, IngredientLine line) =>
    row.name == line.name &&
    row.unit == line.unit &&
    row.section == line.section &&
    _sameQuantity(row.quantity, line.quantity);

bool _sameQuantity(double? a, double? b) => a == null || b == null ? a == b : (a - b).abs() < 0.0001;
