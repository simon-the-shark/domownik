import "package:serverpod_offline_sync_client/serverpod_offline_sync_client.dart";

/// One round of the real sync engine between two local sessions of the same person: [phone] syncs with [other], which
/// plays the server.
Future<void> syncPhones(OfflineSyncDatabaseSession phone, OfflineSyncDatabaseSession other) => OfflineSyncClient(
  ({required changes, required once}) =>
      other.offlineSyncDb.sync(inbound: changes, once: once, mode: OfflineSyncPeerMode.authoritative),
).syncOnce(phone);
