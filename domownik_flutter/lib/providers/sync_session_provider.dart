import "dart:async";

import "package:flutter/foundation.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";
import "package:serverpod_offline_sync_client/serverpod_offline_sync_client.dart"
    show OfflineSyncClientExtension, OfflineSyncDatabaseSession, OfflineSyncSubscription;

import "../config/sync_config.dart";
import "../core/logger.dart";
import "../core/serverpod_client.dart";
import "../utils/resolve_database_path.dart";
import "auth_provider.dart";
import "sync_status_provider.dart";

part "sync_session_provider.g.dart";

class SignedOutException implements Exception {
  const SignedOutException();

  @override
  String toString() => "SignedOutException: the local database needs a signed-in user";
}

/// The local SQLite database, wrapped by the offline sync engine. All reads and writes go here.
///
/// Opened once a user is signed in; continuous sync runs in the background and reconnects after
/// [SyncConfig.retryDelay] whenever the stream ends. Closed (after cancelling sync) on sign-out.
@Riverpod(keepAlive: true)
Future<OfflineSyncDatabaseSession> syncSession(Ref ref) async {
  final userId = ref.watch(authProvider.select((auth) => auth?.authUserId));
  if (userId == null) throw const SignedOutException();

  final client = ref.watch(serverpodClientProvider);
  final path = await resolveDatabasePath(SyncConfig.databaseFileName);
  final session = await client.createSyncSession(path, isDebugMode: kDebugMode, persistentUserId: userId);

  final status = ref.read(syncStatusProvider.notifier);
  var disposed = false;
  OfflineSyncSubscription? subscription;

  Future<void> syncLoop() async {
    while (!disposed) {
      status.report(SyncStatus.pending);
      final current = client.offlineSync.syncContinuously(
        session,
        onMergeSuccess: (_, _, _) => status.report(SyncStatus.synced),
      );
      subscription = current;
      try {
        await current.done;
      } on Exception catch (error, stackTrace) {
        appLogger.warning("Sync stream closed", error, stackTrace);
      }
      if (disposed) return;
      status.report(SyncStatus.offline);
      await Future<void>.delayed(SyncConfig.retryDelay);
    }
  }

  unawaited(syncLoop());

  ref.onDispose(() {
    disposed = true;
    unawaited(() async {
      await subscription?.cancel();
      await session.close();
    }());
  });

  return session;
}
