/// Counts uses per person (or household) and day, in memory: a stop for a runaway client, not billing.
class DailyLimit {
  DailyLimit(this.max);

  final int max;
  final _used = <String, int>{};
  DateTime? _day;

  /// Counts one use of [who]; false when today's are used up.
  bool take(String who, DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    if (today != _day) {
      _day = today;
      _used.clear();
    }
    final used = _used[who] ?? 0;
    if (used >= max) return false;
    _used[who] = used + 1;
    return true;
  }

  /// Takes back one use of [who] that turned out not to count.
  void giveBack(String who) {
    final used = _used[who] ?? 0;
    if (used > 0) _used[who] = used - 1;
  }
}
