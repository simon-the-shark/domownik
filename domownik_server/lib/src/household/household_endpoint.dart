import "dart:math";

import "package:serverpod/serverpod.dart";
import "package:serverpod_auth_idp_server/core.dart";
import "package:serverpod_offline_sync_server/serverpod_offline_sync_server.dart";

import "../ai/daily_limit.dart";
import "../core/household_access.dart";
import "../generated/protocol.dart";
import "founding_policy.dart";
import "household_exit.dart";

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

  /// Who may start a household; set in `server.dart` (and by tests).
  static var founding = const FoundingPolicy({});

  /// Creates the shared space of a new household for the signed-in user and returns its id. Only for those [founding]
  /// allows; a retry after a lost answer gets the space the first call created.
  Future<UuidValue> createSpace(Session session) async {
    final user = session.authenticated!.authUserId;
    if (await founding.allows(session, user)) return session.offlineSync.spaces.createFor(user);
    return await _unusedSpace(session, user) ?? (throw HouseholdException(reason: HouseholdError.foundingClosed));
  }

  /// A space [user] has to themselves with no household in it yet, or null.
  Future<UuidValue?> _unusedSpace(Session session, UuidValue user) async {
    final mine = await OfflineSyncSpaceMember.db.find(
      session,
      where: (t) => t.userUuid.equals(user),
      include: OfflineSyncSpaceMember.include(space: OfflineSyncSpace.include()),
    );
    for (final space in [for (final membership in mine) ?membership.space?.uuidSpaceId]) {
      final members = await session.offlineSync.spaces.members(space);
      if (members.length == 1 && await Household.db.count(session, where: (t) => t.spaceEquals(space)) == 0) {
        return space;
      }
    }
    return null;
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
      await lockHousehold(session, found.spaceUuid, transaction);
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

  /// Takes the signed-in user out of the household [spaceUuid] (see [takeOutOfHousehold]). Leaving again (a retry after
  /// a lost answer) changes nothing more; coming back takes a new invitation.
  Future<void> leave(Session session, UuidValue spaceUuid) =>
      takeOutOfHousehold(session, user: session.authenticated!.authUserId, space: spaceUuid);

  /// Takes someone else, with the account [userId], out of the household [spaceUuid], just as if they had left.
  ///
  /// The founder (A) may take out anyone, the other person of the settlement (B) everyone but the founder, and those
  /// outside the settlement nobody: a child can't lock the parents out. Keep in step with `HouseholdState.canRemove`.
  Future<void> removeMember(Session session, UuidValue spaceUuid, UuidValue userId) async {
    final user = await requireMember(
      session,
      spaceUuid,
      refuse: () => HouseholdException(reason: HouseholdError.notAMember),
    );
    if (userId == user) throw HouseholdException(reason: HouseholdError.notAllowed);
    await takeOutOfHousehold(
      session,
      user: userId,
      space: spaceUuid,
      check: (transaction) async {
        final present = await session.offlineSync.spaces.members(spaceUuid, transaction: transaction);
        final members = await Member.db.find(
          session,
          where: (t) => t.spaceEquals(spaceUuid) & t.leftAt.equals(null),
          orderBy: (t) => t.joinedAt,
          transaction: transaction,
        );
        final mine = _slotOf(members, user);
        final allowed = switch (mine) {
          MemberSlot.a => true,
          MemberSlot.b => _slotOf(members, userId) != MemberSlot.a,
          MemberSlot.other => false,
        };
        // Taken out by someone else a moment ago, too.
        if (!allowed || !present.containsKey(user)) throw HouseholdException(reason: HouseholdError.notAllowed);
      },
    );
  }

  /// The place of [user] among [members], in joining order. Of two people who took A or B while offline, the first one
  /// has it, as in the app (`HouseholdState.slotOf`).
  static MemberSlot _slotOf(List<Member> members, UuidValue user) {
    for (final slot in const [MemberSlot.a, MemberSlot.b]) {
      if (members.where((member) => member.slot == slot).firstOrNull?.userId == user) return slot;
    }
    return MemberSlot.other;
  }
}
