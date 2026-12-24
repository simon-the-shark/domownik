/// For each of the edited [lines] the stored row it came from, or null for a new one: rows whose line is still there
/// as it was, then the ones left over, in order. A row given to no line was removed.
List<R?> matchRows<R extends Object, L>(List<R> rows, List<L> lines, bool Function(R row, L line) same) {
  final left = [...rows];
  final matched = List<R?>.filled(lines.length, null);
  for (final (index, line) in lines.indexed) {
    final at = left.indexWhere((row) => same(row, line));
    if (at >= 0) matched[index] = left.removeAt(at);
  }
  for (final index in Iterable<int>.generate(lines.length)) {
    if (matched[index] == null && left.isNotEmpty) matched[index] = left.removeAt(0);
  }
  return matched;
}
