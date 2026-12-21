/// What a search result is; the order is the order of the sections.
enum SearchKind { recipe, medicine, deadline, task, expense, note }

/// One search result. `day`, `amount` and `extra` (the matched ingredient, substance or store) are shown under the
/// title when present (`amount` in cents of its currency); `done` marks a finished task.
typedef SearchHit = ({
  SearchKind kind,
  String id,
  String title,
  String? extra,
  DateTime? day,
  ({int cents, String currency})? amount,
  bool done,
});
