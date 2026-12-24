import "package:serverpod/serverpod.dart";
import "package:serverpod_auth_idp_server/core.dart";
import "package:serverpod_offline_sync_server/serverpod_offline_sync_server.dart";

import "../core/household_access.dart";
import "../core/store_changes.dart";
import "../generated/protocol.dart";
import "../household/household_exit.dart";

/// The signed-in person's account.
class AccountEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  /// Deletes the account for good: the person leaves their households (the last one out takes everything with them),
  /// their profile photo and Google address go, and so do the account, its sessions and their personal space.
  ///
  /// What they wrote into a shared household stays with the others, with the name they had there: the settlements would
  /// not add up without it. The account itself goes last, so a call that failed half-way can be made again.
  Future<void> delete(Session session) async {
    final user = session.authenticated!.authUserId;
    final memberships = await OfflineSyncSpaceMember.db.find(
      session,
      where: (t) => t.userUuid.equals(user),
      include: OfflineSyncSpaceMember.include(space: OfflineSyncSpace.include()),
    );
    for (final space in [for (final membership in memberships) ?membership.space?.uuidSpaceId]) {
      await takeOutOfHousehold(session, user: user, space: space);
    }
    // Also in households they had left before.
    final rows = await Member.db.find(session, where: (t) => t.userId.equals(user));
    for (final space in {for (final row in rows) row.spaceId!}) {
      await _forgetIn(session, user, space);
    }

    final files = await session.db.transaction((transaction) async {
      await _deleteProfileImage(session, user, transaction);
      await AuthServices.instance.authUsers.delete(session, authUserId: user, transaction: transaction);
      return deleteSpace(session, user, transaction);
    });
    await deleteFiles(session, files);
    // Other phones of this account stop syncing now, not when their token runs out.
    await session.messages.authenticationRevoked(user.uuid, RevokedAuthenticationUser());
  }

  /// Removes what is only about [user] from the household with the sync space [spaceId]: the profile photo and the
  /// Google address. Written as one of those who stayed, so it leaves their phones, too.
  Future<void> _forgetIn(Session session, UuidValue user, int spaceId) async {
    final space = (await OfflineSyncSpace.db.findById(session, spaceId))?.uuidSpaceId;
    final writer = space == null ? null : await householdWriter(session, space);
    if (space == null || writer == null) return;
    final files = await session.db.transactionForUser(writer, (transaction) async {
      final household = await Household.db.findFirstRow(
        session,
        where: (t) => t.spaceEquals(space),
        orderBy: (t) => t.createdAt,
        transaction: transaction,
      );
      final members = await Member.db.find(
        session,
        where: (t) => t.spaceEquals(space) & t.userId.equals(user),
        transaction: transaction,
      );
      final photos = await Attachment.db.find(
        session,
        where: (t) =>
            t.spaceEquals(space) &
            t.ownerKind.equals(AttachmentOwner.member) &
            t.ownerId.inSet({for (final member in members) member.id!}),
        transaction: transaction,
      );
      await Attachment.db.delete(session, photos, transaction: transaction);
      for (final member in members) {
        // While "Dom" is on someone else's Google account, their phone needs the address to stop sharing it; it forgets
        // the address then (GoogleCalendarSync).
        final owner = household?.googleCalendarOwnerId;
        final shared =
            household?.googleCalendarId != null && (owner == null ? member.slot != MemberSlot.a : owner != member.id);
        if (member.googleEmail == null || shared) continue;
        await (member.copyWith()..googleEmail = null).storeChanges(session, since: member, transaction: transaction);
      }
      return [for (final photo in photos) photo.storagePath];
    }, spaceId: space);
    await deleteFiles(session, files);
  }

  Future<void> _deleteProfileImage(Session session, UuidValue user, Transaction transaction) async {
    final profiles = AuthServices.instance.userProfiles;
    if (await profiles.maybeFindUserProfileByUserId(session, user, transaction: transaction) == null) return;
    await profiles.removeUserImage(session, user, transaction: transaction);
  }
}
