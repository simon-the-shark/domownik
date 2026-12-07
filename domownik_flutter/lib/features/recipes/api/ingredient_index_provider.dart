import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";

import "../../../providers/sync_session_provider.dart";
import "../../../utils/fold_text.dart";

part "ingredient_index_provider.g.dart";

/// Recipe id → its ingredient names folded (see [foldText]), for searching recipes by ingredient.
@riverpod
Stream<IMap<UuidValue, String>> ingredientIndex(Ref ref) async* {
  final session = await ref.watch(syncSessionProvider.future);
  yield* Ingredient.db.watch(session).map((rows) {
    final index = <UuidValue, List<String>>{};
    for (final row in rows) {
      (index[row.recipeId] ??= []).add(foldText(row.name));
    }
    return {for (final MapEntry(:key, :value) in index.entries) key: value.join(" ")}.lock;
  });
}
