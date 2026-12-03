abstract class SyncConfig {
  static const databaseFileName = "domownik.db";

  /// Pause before reopening the sync stream after it closed or failed (offline, server restart).
  static const retryDelay = Duration(seconds: 10);
}
