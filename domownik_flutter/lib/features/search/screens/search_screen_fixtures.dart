import "package:fast_immutable_collections/fast_immutable_collections.dart";

import "../models/search_hit.dart";

/// Placeholder results shimmered while searching.
final searchFixture = IList<SearchHit>([
  for (final kind in [SearchKind.recipe, SearchKind.expense])
    for (var i = 0; i < 2; i++)
      (kind: kind, id: "$kind$i", title: "Wyszukiwanie", extra: "Placeholder", day: null, amount: null, done: false),
]);
