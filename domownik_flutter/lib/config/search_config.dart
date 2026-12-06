/// The global search.
abstract class SearchConfig {
  /// Fewer characters than this show the hint instead of results.
  static const minLength = 2;

  /// How long typing must pause before searching.
  static const debounce = Duration(milliseconds: 250);

  /// At most this many results of one kind.
  static const perKind = 20;
}
