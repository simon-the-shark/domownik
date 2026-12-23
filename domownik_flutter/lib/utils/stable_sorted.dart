extension StableSortedX<T> on Iterable<T> {
  /// Sorted by [compare]; equal elements keep their order. `List.sort` isn't stable for longer lists (over 32).
  List<T> stableSorted(int Function(T a, T b) compare) {
    final indexed = this.indexed.toList()
      ..sort(
        (a, b) => switch (compare(a.$2, b.$2)) {
          0 => a.$1.compareTo(b.$1),
          final order => order,
        },
      );
    return [for (final (_, element) in indexed) element];
  }

  /// [stableSorted] by one key.
  List<T> stableSortedBy(Comparable<Object?> Function(T element) key) =>
      stableSorted((a, b) => key(a).compareTo(key(b)));
}
