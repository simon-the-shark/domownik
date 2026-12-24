import "dart:async";

import "package:flutter/foundation.dart";
import "package:flutter/widgets.dart" show AppLifecycleListener;
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";
import "package:serverpod_offline_sync_client/serverpod_offline_sync_client.dart"
    show OfflineSyncClientExtension, OfflineSyncDatabaseSession, OfflineSyncSubscription;

import "../config/sync_config.dart";
import "../core/logger.dart";
import "../core/serverpod_client.dart";
import "../utils/resolve_database_path.dart";
import "auth_provider.dart";
import "sync_request_provider.dart";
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
  // Completes to cut the pause between attempts short (the app came back to the foreground).
  var wake = Completer<void>()..complete();
  // The stream was closed on purpose to reconnect at once.
  var reconnecting = false;

  Future<void> syncLoop() async {
    var attempt = 0;
    var failure = SyncStatus.offline;
    while (!disposed) {
      attempt++;
      subscription = null;
      // A version that doesn't match stays shown between the attempts.
      if (failure != SyncStatus.outdated) status.report(SyncStatus.pending);
      Object? failedWith;
      try {
        // A finite round first: it ends once both sides have each other's changes, so "synced" is known for sure
        // (a continuous stream stays silent while nothing changes).
        await client.offlineSync.syncOnce(session);
        if (disposed) return;
        status.report(SyncStatus.synced);
        if (attempt > 1) appLogger.info("Sync is back after $attempt attempts");
        attempt = 0;
        final current = client.offlineSync.syncContinuously(
          session,
          onMergeSuccess: (_) => status.report(SyncStatus.synced),
        );
        subscription = current;
        await current.done;
        appLogger.info("Sync stream ended");
      } on Object catch (error, stackTrace) {
        // Not only Exceptions: an Error here must not stop syncing for good.
        failedWith = error;
        appLogger.warning("Sync failed (attempt $attempt, ${error.runtimeType})", error, stackTrace);
      }
      if (disposed) return;
      failure = syncStatusAfter(failedWith);
      if (reconnecting) {
        reconnecting = false;
        continue;
      }
      status.report(failure);
      wake = Completer<void>();
      await Future.any([Future<void>.delayed(SyncConfig.retryDelay), wake.future]);
    }
  }

  unawaited(syncLoop());

  // Cuts the pause between attempts short, or closes the continuous stream so the loop connects again. A round
  // already starting needs neither: the continuous stream after it opens with a fresh handshake.
  void syncNow() {
    if (disposed) return;
    if (!wake.isCompleted) {
      wake.complete();
      return;
    }
    final current = subscription;
    if (current == null) return;
    reconnecting = true;
    unawaited(current.cancel());
  }

  // iOS closes the connection while the app is in the background; reconnect as soon as it is back instead of waiting
  // for a dead stream to notice.
  final lifecycle = AppLifecycleListener(onResume: syncNow);
  ref.listen(syncRequestsProvider, (_, _) => syncNow());

  ref.onDispose(() {
    disposed = true;
    lifecycle.dispose();
    if (!wake.isCompleted) wake.complete();
    unawaited(() async {
      await subscription?.cancel();
      await session.close();
    }());
  });

  return session;
}
