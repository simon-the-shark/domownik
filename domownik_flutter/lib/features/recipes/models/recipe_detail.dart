import "package:clock/clock.dart";
import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:freezed_annotation/freezed_annotation.dart";

part "recipe_detail.freezed.dart";

/// A recipe with its ingredients, steps and cooking history, as the recipe card shows it.
@freezed
abstract class RecipeDetail with _$RecipeDetail {
  const factory RecipeDetail({
    required Recipe recipe,
    @Default(IListConst([])) IList<Ingredient> ingredients,
    @Default(IListConst([])) IList<RecipeStep> steps,
    @Default(IListConst([])) IList<CookLog> cookLogs,
  }) = _RecipeDetail;

  const RecipeDetail._();

  /// The ingredients by group ("Sos"; null = no group), in the recipe's order.
  Map<String?, List<Ingredient>> get ingredientsBySection {
    final sections = <String?, List<Ingredient>>{};
    for (final item in ingredients) {
      (sections[item.section] ??= []).add(item);
    }
    return sections;
  }

  int get timesCooked => cookLogs.length;

  /// Whole days since it was last cooked, or null if never.
  int? get daysSinceCooked {
    if (cookLogs.isEmpty) return null;
    final last = cookLogs.map((log) => log.cookedOn).reduce((a, b) => a.isAfter(b) ? a : b);
    final today = clock.now();
    // UTC days: a span of local days over a DST change is an hour short of whole days.
    return DateTime.utc(
      today.year,
      today.month,
      today.day,
    ).difference(DateTime.utc(last.year, last.month, last.day)).inDays;
  }

  /// Each person's latest rating (ids are UUIDv7, so they order logs of the same day).
  IMap<UuidValue, int> get ratings {
    final sorted = [...cookLogs]
      ..sort(
        (a, b) => switch (a.cookedOn.compareTo(b.cookedOn)) {
          0 => "${a.id}".compareTo("${b.id}"),
          final order => order,
        },
      );
    return {
      for (final log in sorted)
        if ((log.cookedBy, log.rating) case (final by?, final rating?)) by: rating,
    }.lock;
  }
}
