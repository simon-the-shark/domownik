import "package:fast_immutable_collections/fast_immutable_collections.dart";

/// "obiad, szybkie" → ["obiad", "szybkie"]. Tags are stored comma-separated on the recipe.
IList<String> splitTags(String tags) =>
    tags.split(",").map((tag) => tag.trim().toLowerCase()).where((tag) => tag.isNotEmpty).toISet().toIList();

String joinTags(Iterable<String> tags) => splitTags(tags.join(",")).join(", ");
