import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";

/// What the household usually does at a store: the category and split it picked most often.
typedef StoreHint = ({ExpenseCategory category, SplitKind split});

String _key(String store) => store.trim().toLowerCase();

/// The usual category and split at [store], learned from [history]; null for a store not seen before.
StoreHint? storeHint(String store, IList<Expense> history) {
  final key = _key(store);
  if (key.isEmpty) return null;
  final matching = history.where((expense) => _key(expense.store ?? "") == key).toList();
  if (matching.isEmpty) return null;
  T mostCommon<T>(Iterable<T> values) {
    final counts = <T, int>{};
    for (final value in values) {
      counts[value] = (counts[value] ?? 0) + 1;
    }
    return counts.entries.reduce((a, b) => b.value > a.value ? b : a).key;
  }

  return (
    category: mostCommon(matching.map((expense) => expense.category)),
    // Its own ratio, amounts or lines belong to one receipt, so such a split is suggested as shared.
    split: mostCommon(
      matching.map(
        (expense) => switch (expense.split) {
          SplitKind.custom || SplitKind.items => SplitKind.household,
          final split => split,
        },
      ),
    ),
  );
}

/// Store names from [history], most recent first, without repeats (ignoring case).
List<String> knownStores(IList<Expense> history) {
  final seen = <String>{};
  return [
    for (final expense in history)
      if (expense.store case final store? when seen.add(_key(store))) store.trim(),
  ];
}

/// The saved scheme for [store] (ignoring case), the newest when there are several.
SplitScheme? schemeFor(String store, IList<SplitScheme> schemes) {
  final key = _key(store);
  if (key.isEmpty) return null;
  final matching = schemes.where((scheme) => _key(scheme.store ?? "") == key).toList()
    ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  return matching.firstOrNull;
}

/// The split a scheme's line rules give a receipt line: the first keyword found in [name] (ignoring case).
SplitKind? ruleSplit(String name, String? rules) {
  final text = name.toLowerCase();
  for (final rule in (rules ?? "").split("\n")) {
    final [keyword, split] = rule.split("\t").followedBy(["", ""]).take(2).toList();
    if (keyword.trim().isEmpty || !text.contains(keyword.trim())) continue;
    return SplitKind.values.where((kind) => kind.name == split.trim()).firstOrNull;
  }
  return null;
}

/// Line rules to save in a scheme: every line not split by the household ratio, as `name<TAB>split`.
String? encodeRules(Iterable<({String name, SplitKind split})> lines) {
  final rules = [
    for (final line in lines)
      if (line.split != SplitKind.household && line.name.trim().isNotEmpty)
        "${line.name.trim().toLowerCase()}\t${line.split.name}",
  ];
  return rules.isEmpty ? null : rules.join("\n");
}
