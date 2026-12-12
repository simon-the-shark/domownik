/// Bank sync (settings → Bank).
abstract class BankSyncConfig {
  /// "Connect again" shows this long before the bank consent ends.
  static const reconnectBefore = Duration(days: 7);
}
