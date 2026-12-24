import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";

import "../../../config/search_config.dart";
import "../../../providers/household_provider.dart";
import "../../../providers/sync_session_provider.dart";
import "../../../utils/expense_currency.dart";
import "../../../utils/personal_expense.dart";
import "../../../utils/stable_sorted.dart";
import "../models/search_hit.dart";
import "../utils/search_text.dart";

part "search_results_provider.g.dart";

/// Recipes (title, tags, notes, ingredients), medicines (name, substance, notes), deadlines, tasks,
/// expenses (title, store, notes) and notes (title, text, checklist) matching [query], read from the
/// local database. Title matches come first in each kind.
@riverpod
Future<IList<SearchHit>> searchResults(Ref ref, String query) async {
  final folded = foldForSearch(query);
  if (folded.length < SearchConfig.minLength) return const IListConst([]);
  final householdFuture = ref.watch(householdStateProvider.future);
  final session = await ref.watch(syncSessionProvider.future);
  final household = await householdFuture;
  bool title(String text) => matchesSearch(folded, text);
  bool any(Iterable<String?> texts) => texts.any((text) => matchesSearch(folded, text));

  final ingredients = <UuidValue, List<String>>{};
  for (final ingredient in await Ingredient.db.find(session)) {
    (ingredients[ingredient.recipeId] ??= []).add(ingredient.name);
  }
  final recipes = [
    for (final recipe in await Recipe.db.find(session, orderBy: (t) => t.title))
      if (title(recipe.title) || any([recipe.tags, recipe.notes]))
        _hit(SearchKind.recipe, recipe.id, recipe.title, titled: title(recipe.title))
      else if (ingredients[recipe.id]?.where((name) => matchesSearch(folded, name)).firstOrNull case final name?)
        _hit(SearchKind.recipe, recipe.id, recipe.title, extra: name, titled: false),
  ];
  final medicines = [
    for (final medicine in await Medicine.db.find(session, orderBy: (t) => t.name))
      if (title(medicine.name) || any([medicine.substance, medicine.notes]))
        _hit(
          SearchKind.medicine,
          medicine.id,
          medicine.name,
          extra: medicine.substance,
          day: medicine.expiresOn,
          titled: title(medicine.name),
        ),
  ];
  final deadlines = [
    for (final deadline in await Deadline.db.find(session, orderBy: (t) => t.dueOn))
      if (title(deadline.title) || any([deadline.notes]))
        _hit(
          SearchKind.deadline,
          deadline.id,
          deadline.title,
          day: deadline.dueOn,
          done: deadline.doneAt != null,
          titled: title(deadline.title),
        ),
  ];
  final departed = await departedMemberIds(session);
  final tasks = [
    for (final task in (await Task.db.find(session, orderBy: (t) => t.createdAt)).reversed)
      // The lists of people who left the household are not shown anywhere.
      if (!departed.contains(task.ownerId) && (title(task.title) || any([task.notes])))
        _hit(
          SearchKind.task,
          task.id,
          task.title,
          day: task.dueOn,
          done: task.doneAt != null,
          titled: title(task.title),
        ),
  ];
  final expenses = [
    for (final expense in (await Expense.db.find(session, orderBy: (t) => t.spentOn)).reversed)
      // Someone else's personal expense: only the month's sum is for everybody.
      if (!isPartnerPersonal(expense, household) && (title(expense.title) || any([expense.store, expense.notes])))
        _hit(
          SearchKind.expense,
          expense.id,
          expense.title,
          extra: expense.store,
          day: expense.spentOn,
          amount: (cents: expense.amount, currency: expense.amountCurrency),
          titled: title(expense.title),
        ),
  ];
  final noteItems = <UuidValue, List<String>>{};
  for (final item in await NoteItem.db.find(session)) {
    (noteItems[item.noteId] ??= []).add(item.text);
  }
  final notes = [
    for (final note in (await Note.db.find(session, orderBy: (t) => t.updatedAt)).reversed)
      if (title(note.title) || any([note.body, ...?noteItems[note.id]]))
        _hit(SearchKind.note, note.id, note.title, titled: title(note.title)),
  ];
  return [
    for (final hits in [recipes, medicines, deadlines, tasks, expenses, notes]) ..._ranked(hits),
  ].toIList();
}

typedef _Ranked = ({SearchHit hit, bool titled});

_Ranked _hit(
  SearchKind kind,
  UuidValue? id,
  String title, {
  required bool titled,
  String? extra,
  DateTime? day,
  ({int cents, String currency})? amount,
  bool done = false,
}) => (
  hit: (kind: kind, id: id.toString(), title: title, extra: extra, day: day, amount: amount, done: done),
  titled: titled,
);

/// Title matches first, open before done, otherwise the database order; at most [SearchConfig.perKind].
Iterable<SearchHit> _ranked(List<_Ranked> hits) {
  int rank(_Ranked entry) => (entry.titled ? 0 : 2) + (entry.hit.done ? 1 : 0);
  return hits.stableSortedBy(rank).take(SearchConfig.perKind).map((entry) => entry.hit);
}
