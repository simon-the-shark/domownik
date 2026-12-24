abstract class SyncConfig {
  static const databaseFileName = "domownik.db";

  /// Where Serverpod keeps the versions of the local tables.
  static const migrationsTable = "serverpod_migrations";

  /// Pause before reopening the sync stream after it closed or failed (offline, server restart).
  static const retryDelay = Duration(seconds: 10);
}
