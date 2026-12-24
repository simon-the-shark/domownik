import "package:domownik_client/domownik_client.dart";
import "package:serverpod_database/serverpod_database.dart" show DatabaseSession;

import "../config/sync_config.dart";
import "../utils/resolve_database_path.dart";
import "logger.dart";

/// Empties this device's database for good, after its person has deleted their account. The tables stay, so the next
/// account signing in here starts as on a new phone. Works on web too, where the database isn't a file to delete.
Future<void> eraseLocalDatabase(Client client) async {
  final session = await client.createSession(await resolveDatabasePath(SyncConfig.databaseFileName));
  try {
    await eraseTables(session);
  } finally {
    await session.close();
  }
}

/// Deletes every row in every table but the list of applied migrations, also from the free space of the file.
Future<void> eraseTables(DatabaseSession session) async {
  final tables = await session.db.unsafeQuery(
    "SELECT name FROM sqlite_master WHERE type = 'table' AND name NOT LIKE 'sqlite_%'",
  );
  await session.db.unsafeExecute("PRAGMA secure_delete = ON");
  await session.db.transaction((transaction) async {
    await session.db.unsafeExecute("PRAGMA defer_foreign_keys = ON", transaction: transaction);
    for (final [name as String, ...] in tables) {
      if (name == SyncConfig.migrationsTable) continue;
      await session.db.unsafeExecute('DELETE FROM "$name"', transaction: transaction);
    }
  });
  try {
    await session.db.unsafeExecute("PRAGMA wal_checkpoint(TRUNCATE)");
  } on Exception catch (error, stackTrace) {
    // Another tab still has it open; the log is emptied when the last one closes.
    appLogger.warning("Could not empty the database log", error, stackTrace);
  }
}
