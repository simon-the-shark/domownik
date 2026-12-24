import "package:serverpod/serverpod.dart";
import "package:serverpod_offline_sync_server/serverpod_offline_sync_server.dart";

import "../attachments/attachment_storage.dart";
import "../generated/protocol.dart";
import "departed_members.dart";

/// Lets one change of the people in the household [space] run at a time, until [transaction] ends: a code is used once,
/// the household does not grow over its limit, and the last one out cleans up.
Future<void> lockHousehold(Session session, UuidValue space, Transaction transaction) =>
    OfflineSyncSpace.db.findFirstRow(
      session,
      where: (t) => t.uuidSpaceId.equals(space),
      lockMode: LockMode.forUpdate,
      transaction: transaction,
    );

/// Takes [user] out of the household [space]: their phones stop seeing its data on the next sync, and the codes they
/// made or came in with stop working. What they wrote stays with the others, who see them as gone ([Member.leftAt]).
/// When nobody is left, everything the household had goes away with them.
///
/// Returns false when [user] was not in the household (a retry after a lost answer). [check]
/// runs first, once nobody else can change the household, and stops it by throwing.
Future<bool> takeOutOfHousehold(
  Session session, {
  required UuidValue user,
  required UuidValue space,
  Future<void> Function(Transaction transaction)? check,
}) async {
  // The personal space is always the user's own; there is nothing to leave.
  if (space == user) return false;
  final files = <String>[];
  final left = await session.db.transaction((transaction) async {
    await lockHousehold(session, space, transaction);
    await check?.call(transaction);
    final spaces = session.offlineSync.spaces;
    if (await spaces.roleOf(user: user, space: space, transaction: transaction) == null) return false;
    await spaces.revoke(space: space, user: user, transaction: transaction);
    await HouseholdInvite.db.deleteWhere(
      session,
      where: (t) => t.spaceUuid.equals(space) & (t.createdBy.equals(user) | t.usedBy.equals(user)),
      transaction: transaction,
    );
    if ((await spaces.members(space, transaction: transaction)).isEmpty) {
      files.addAll(await deleteSpace(session, space, transaction));
    }
    return true;
  });
  if (!left) return false;
  await deleteFiles(session, files);
  // In its own transaction, after the access is gone: the person is out even when this fails, and the next server
  // start marks them (markAllDeparted).
  try {
    await markDeparted(session, space);
  } on Exception catch (error, stackTrace) {
    session.log(
      "Household: marking the departed member failed",
      level: LogLevel.warning,
      exception: error,
      stackTrace: stackTrace,
    );
  }
  return true;
}

/// Deletes the sync space [space] with everything in it: the rows (they go with the space, `ON DELETE CASCADE`), their
/// history, the invitations and the connections (ToMojDom, Cookidoo, e-mail). Returns the paths of its files, for
/// [deleteFiles] once the transaction is through.
Future<List<String>> deleteSpace(Session session, UuidValue space, Transaction transaction) async {
  final files = await Attachment.db.find(session, where: (t) => t.spaceEquals(space), transaction: transaction);
  await HouseholdInvite.db.deleteWhere(session, where: (t) => t.spaceUuid.equals(space), transaction: transaction);
  await TomojdomLink.db.deleteWhere(session, where: (t) => t.spaceUuid.equals(space), transaction: transaction);
  await TomojdomAccount.db.deleteWhere(session, where: (t) => t.spaceUuid.equals(space), transaction: transaction);
  await CookidooAccount.db.deleteWhere(session, where: (t) => t.spaceUuid.equals(space), transaction: transaction);
  await HouseholdMailbox.db.deleteWhere(session, where: (t) => t.spaceUuid.equals(space), transaction: transaction);
  await OfflineSyncSpace.db.deleteWhere(session, where: (t) => t.uuidSpaceId.equals(space), transaction: transaction);
  return [for (final file in files) file.storagePath];
}

/// Deletes [paths] from the storage of attachments. One that can't be deleted now is only logged.
Future<void> deleteFiles(Session session, Iterable<String> paths) async {
  for (final path in paths) {
    try {
      await session.storage.deleteFile(storageId: attachmentStorageId, path: path);
    } on Exception catch (error, stackTrace) {
      session.log("Could not delete a file", level: LogLevel.warning, exception: error, stackTrace: stackTrace);
    }
  }
}
