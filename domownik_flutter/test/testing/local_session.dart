import "dart:io";

import "package:domownik_client/domownik_client.dart";
import "package:flutter_test/flutter_test.dart";
import "package:serverpod_offline_sync_client/serverpod_offline_sync_client.dart"
    show OfflineSyncDatabaseSession, UuidValue;

/// A real local SQLite sync session in a temporary directory, closed and deleted after the test.
Future<OfflineSyncDatabaseSession> createLocalSession(UuidValue userId) async {
  final dir = await Directory.systemTemp.createTemp("domownik_test_");
  final client = Client("http://localhost:0/");
  final session = await client.createSyncSession("${dir.path}/test.db", persistentUserId: userId);
  addTearDown(() async {
    await session.close();
    client.close();
    await dir.delete(recursive: true);
  });
  return session;
}
