import "package:serverpod/serverpod.dart";
import "package:serverpod_auth_idp_server/core.dart";
import "package:serverpod_offline_sync_server/serverpod_offline_sync_server.dart";

import "../generated/protocol.dart";
import "apartment_service.dart";
import "apartment_sync.dart";
import "tomojdom_api.dart";

/// The household's ToMojDom connection (residents' portal of the property manager). The server holds the token and
/// writes the community's data into the household: balance, ledger, rent, dues, meetings and notices.
class ApartmentEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  Future<ApartmentStatus> status(Session session, UuidValue space) async {
    await _checkMember(session, space);
    return _statusOf(await ApartmentService.current(session, space));
  }

  /// Signs the household in with the ToMojDom user number. The password is passed to ToMojDom once and never
  /// stored. The first community is followed; [setCommunity] picks another.
  Future<ApartmentStatus> connect(Session session, UuidValue space, int userNumber, String password) async {
    await _checkMember(session, space);
    final service = ApartmentService();
    return ApartmentService.locked(space, () async {
      final TomojdomToken token;
      final TomojdomPerson person;
      try {
        token = await service.api.login(userNumber, password);
        person = await service.api.person(token);
      } on TomojdomApiException catch (error) {
        session.log("ToMojDom sign-in failed: $error", level: LogLevel.info);
        throw ApartmentException(reason: error.reason);
      }
      if (person.communities.isEmpty) throw ApartmentException(reason: ApartmentError.noCommunity);
      final existing = await ApartmentService.current(session, space);
      final community =
          person.communities.where((c) => c.id == existing?.communityId).firstOrNull ?? person.communities.first;
      final now = DateTime.now().toUtc();
      final account = TomojdomAccount(
        id: existing?.id,
        spaceUuid: space,
        userNumber: userNumber,
        token: token.raw,
        cookies: token.cookieHeader,
        expiresAt: token.expiresAt,
        communityId: community.id,
        communityName: community.name,
        ownerUserId: session.authenticated!.authUserId,
        updatedAt: now,
      );
      final saved = existing == null
          ? await TomojdomAccount.db.insertRow(session, account)
          : await TomojdomAccount.db.updateRow(session, account);
      return _statusOf(await _syncQuietly(session, service, saved), communities: person.communities);
    });
  }

  /// Follows another community of the account.
  Future<ApartmentStatus> setCommunity(Session session, UuidValue space, int communityId) async {
    await _checkMember(session, space);
    final service = ApartmentService();
    return ApartmentService.locked(space, () async {
      final account = await ApartmentService.current(session, space);
      if (account == null) throw ApartmentException(reason: ApartmentError.notConnected);
      try {
        final (fresh, token) = await service.freshToken(session, account);
        final person = await service.api.person(token);
        final community = person.communities.where((c) => c.id == communityId).firstOrNull;
        if (community == null) throw ApartmentException(reason: ApartmentError.noCommunity);
        if (community.id != fresh.communityId) await clearApartment(session, fresh);
        final saved = await TomojdomAccount.db.updateRow(
          session,
          fresh.copyWith(communityId: community.id, communityName: community.name, updatedAt: DateTime.now().toUtc()),
        );
        return _statusOf(await _syncQuietly(session, service, saved), communities: person.communities);
      } on TomojdomApiException catch (error) {
        throw ApartmentException(reason: error.reason);
      }
    });
  }

  /// Reads ToMojDom now instead of waiting for the next pass.
  Future<ApartmentStatus> syncNow(Session session, UuidValue space) async {
    await _checkMember(session, space);
    return ApartmentService.locked(space, () async {
      final account = await ApartmentService.current(session, space);
      if (account == null) throw ApartmentException(reason: ApartmentError.notConnected);
      try {
        return _statusOf(await ApartmentService().sync(session, account));
      } on TomojdomApiException catch (error) {
        throw ApartmentException(reason: error.reason);
      }
    });
  }

  /// Forgets the token and the apartment screen's data; rent, dues and meetings already written stay.
  Future<ApartmentStatus> disconnect(Session session, UuidValue space) async {
    await _checkMember(session, space);
    return ApartmentService.locked(space, () async {
      final account = await ApartmentService.current(session, space);
      if (account != null) {
        try {
          await ApartmentService().api.logout(ApartmentService.storedToken(account));
        } on TomojdomApiException {
          // The token is dropped either way.
        }
        await clearApartment(session, account);
        await TomojdomAccount.db.deleteRow(session, account);
      }
      return _statusOf(null);
    });
  }

  /// The first sync right after connecting; its failure shows in the status instead of failing the connection.
  Future<TomojdomAccount> _syncQuietly(Session session, ApartmentService service, TomojdomAccount account) async {
    try {
      return await service.sync(session, account);
    } on TomojdomApiException {
      return await TomojdomAccount.db.findById(session, account.id!) ?? account;
    }
  }

  ApartmentStatus _statusOf(TomojdomAccount? account, {List<TomojdomCommunity> communities = const []}) {
    final community = account == null ? null : ApartmentCommunity(id: account.communityId, name: account.communityName);
    return ApartmentStatus(
      connected: account != null,
      userNumber: account?.userNumber,
      community: community,
      communities: communities.isEmpty
          ? [?community]
          : [for (final c in communities) ApartmentCommunity(id: c.id, name: c.name)],
      lastSyncedAt: account?.lastSyncedAt,
      error: account?.lastError == null ? null : ApartmentError.values.asNameMap()[account!.lastError],
    );
  }

  Future<void> _checkMember(Session session, UuidValue space) async {
    final user = session.authenticated!.authUserId;
    final role = await session.offlineSync.spaces.roleOf(user: user, space: space);
    if (role != OfflineSyncSpaceRole.readWrite) throw ApartmentException(reason: ApartmentError.notMember);
  }
}
