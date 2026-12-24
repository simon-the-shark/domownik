import "dart:math";

import "package:serverpod/serverpod.dart";
import "package:serverpod_auth_idp_server/core.dart";
import "package:serverpod_offline_sync_server/serverpod_offline_sync_server.dart";

import "../ai/daily_limit.dart";
import "../core/household_access.dart";
import "../generated/protocol.dart";
import "departed_members.dart";

/// Household membership: the shared offline-sync space and invitations for new members.
/// The data itself (Household, Member, everything else) is written by the clients into that space and synced.
class HouseholdEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  static const _codeLength = 6;
  static const _codeAlphabet = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789";
  static const _inviteValidity = Duration(days: 7);

  /// The most people in one household. Only two of them (slots A and B) settle the expenses; the rest share everything
  /// else. Keep in step with `HouseholdConfig.maxMembers` in the app.
  static const maxMembers = 8;

  /// Unknown codes one person may try a day. A code is short and lets its finder see everything the household has.
  static const maxWrongCodes = 20;

  static final _wrongCodes = DailyLimit(maxWrongCodes);

  /// Creates the shared space of a new household for the signed-in user and returns its id.
  Future<UuidValue> createSpace(Session session) {
    final user = session.authenticated!.authUserId;
    return session.offlineSync.spaces.createFor(user);
  }

  /// Creates an invitation code for [spaceUuid]. Only a member of the space can invite, and only while the household
  /// is not full.
  Future<String> createInvite(Session session, UuidValue spaceUuid) async {
    final user = await requireMember(
      session,
      spaceUuid,
      refuse: () => HouseholdException(reason: HouseholdError.notAMember),
    );
    final members = await session.offlineSync.spaces.members(spaceUuid);
    if (members.length >= maxMembers) throw HouseholdException(reason: HouseholdError.householdFull);

    final random = Random.secure();
    final code = List.generate(_codeLength, (_) => _codeAlphabet[random.nextInt(_codeAlphabet.length)]).join();
    await HouseholdInvite.db.insertRow(
      session,
      HouseholdInvite(
        code: code,
        spaceUuid: spaceUuid,
        createdBy: user,
        expiresAt: DateTime.now().toUtc().add(_inviteValidity),
      ),
    );
    return code;
  }

  /// Joins the household of [code] with read-write access and returns its space id. Joining again with the same code
  /// (a retry after a lost answer) returns the same space.
  Future<UuidValue> joinWithCode(Session session, String code) async {
    final user = session.authenticated!.authUserId;
    // Counted before the code is looked up, so many tries at once don't get past the limit. Over it even the right code
    // is "invalid": saying more would tell a guesser to come back tomorrow.
    if (!_wrongCodes.take(user.uuid, DateTime.now())) throw HouseholdException(reason: HouseholdError.invalidCode);
    Future<HouseholdInvite?> find([Transaction? transaction]) => HouseholdInvite.db.findFirstRow(
      session,
      where: (t) => t.code.equals(code.trim().toUpperCase()),
      transaction: transaction,
    );
    final found = await find();
    if (found == null) throw HouseholdException(reason: HouseholdError.invalidCode);
    _wrongCodes.giveBack(user.uuid);

    return session.db.transaction((transaction) async {
      await _lockSpace(session, found.spaceUuid, transaction);
      // Read again under the lock: someone else may have used the code meanwhile.
      final invite = await find(transaction);
      if (invite == null) throw HouseholdException(reason: HouseholdError.invalidCode);
      if (invite.usedBy != null && invite.usedBy != user) throw HouseholdException(reason: HouseholdError.codeUsed);
      if (invite.expiresAt.isBefore(DateTime.now().toUtc())) {
        throw HouseholdException(reason: HouseholdError.codeExpired);
      }

      final members = await session.offlineSync.spaces.members(invite.spaceUuid, transaction: transaction);
      if (members.containsKey(user)) return invite.spaceUuid;
      if (members.length >= maxMembers) throw HouseholdException(reason: HouseholdError.householdFull);

      await session.offlineSync.spaces.grant(
        space: invite.spaceUuid,
        user: user,
        role: OfflineSyncSpaceRole.readWrite,
        transaction: transaction,
      );
      await HouseholdInvite.db.updateRow(session, invite.copyWith(usedBy: user), transaction: transaction);
      return invite.spaceUuid;
    });
  }

  /// Takes the signed-in user out of the household [spaceUuid]: their phones stop seeing its data on the next sync.
  /// What they wrote stays with the others, who see them as gone ([Member.leftAt]). Leaving again (a retry after a lost
  /// answer) changes nothing more.
  ///
  /// The codes they made or came in with stop working, so coming back takes a new invitation. When nobody is left,
  /// the household's connections (ToMojDom, Cookidoo, e-mail) are forgotten too.
  Future<void> leave(Session session, UuidValue spaceUuid) async {
    final user = session.authenticated!.authUserId;
    final left = await _revokeAccess(session, user, spaceUuid);
    if (!left) return;
    // In its own transaction, after the access is gone: the person is out even when this fails, and the next server
    // start marks them (markAllDeparted).
    try {
      await markDeparted(session, spaceUuid);
    } on Exception catch (error, stackTrace) {
      session.log(
        "Household: marking the departed member failed",
        level: LogLevel.warning,
        exception: error,
        stackTrace: stackTrace,
      );
    }
  }

  /// Lets one change of the people in the household [space] run at a time, until [transaction] ends: a code is used
  /// once, the household does not grow over [maxMembers], and the last one out cleans up.
  Future<void> _lockSpace(Session session, UuidValue space, Transaction transaction) =>
      OfflineSyncSpace.db.findFirstRow(
        session,
        where: (t) => t.uuidSpaceId.equals(space),
        lockMode: LockMode.forUpdate,
        transaction: transaction,
      );

  /// The access part of [leave]. Returns false when [user] was not in the household.
  Future<bool> _revokeAccess(Session session, UuidValue user, UuidValue spaceUuid) {
    return session.db.transaction((transaction) async {
      await _lockSpace(session, spaceUuid, transaction);
      final spaces = session.offlineSync.spaces;
      final role = await spaces.roleOf(user: user, space: spaceUuid, transaction: transaction);
      // The personal space is always the user's own; there is nothing to leave.
      if (role == null || spaceUuid == user) return false;
      await spaces.revoke(space: spaceUuid, user: user, transaction: transaction);
      await HouseholdInvite.db.deleteWhere(
        session,
        where: (t) => t.spaceUuid.equals(spaceUuid) & (t.createdBy.equals(user) | t.usedBy.equals(user)),
        transaction: transaction,
      );

      final left = await spaces.members(spaceUuid, transaction: transaction);
      if (left.isNotEmpty) return true;
      await HouseholdInvite.db.deleteWhere(
        session,
        where: (t) => t.spaceUuid.equals(spaceUuid),
        transaction: transaction,
      );
      await TomojdomLink.db.deleteWhere(session, where: (t) => t.spaceUuid.equals(spaceUuid), transaction: transaction);
      await TomojdomAccount.db.deleteWhere(
        session,
        where: (t) => t.spaceUuid.equals(spaceUuid),
        transaction: transaction,
      );
      await CookidooAccount.db.deleteWhere(
        session,
        where: (t) => t.spaceUuid.equals(spaceUuid),
        transaction: transaction,
      );
      await HouseholdMailbox.db.deleteWhere(
        session,
        where: (t) => t.spaceUuid.equals(spaceUuid),
        transaction: transaction,
      );
      return true;
    });
  }
}
