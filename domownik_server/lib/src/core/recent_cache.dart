/// The last [maxEntries] answers of an outside service, each for [keepFor]. In memory and bounded, as the keys come
/// from what people type.
class RecentCache<T extends Object> {
  RecentCache({required this.maxEntries, this.keepFor});

  final int maxEntries;

  /// Null keeps an answer until newer ones push it out.
  final Duration? keepFor;

  final _entries = <String, ({T value, DateTime at})>{};

  T? get(String key, DateTime now) {
    final entry = _entries[key];
    if (entry == null) return null;
    final lifetime = keepFor;
    if (lifetime == null || now.difference(entry.at) < lifetime) return entry.value;
    _entries.remove(key);
    return null;
  }

  void put(String key, T value, DateTime now) {
    // Removed first, so the entry moves to the end: the map keeps the order of insertion, the oldest in front.
    _entries.remove(key);
    while (_entries.length >= maxEntries) {
      _entries.remove(_entries.keys.first);
    }
    _entries[key] = (value: value, at: now);
  }
}
