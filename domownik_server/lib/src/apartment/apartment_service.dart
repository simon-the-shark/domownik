import "package:serverpod/serverpod.dart";

import "../core/space_locks.dart";
import "../generated/protocol.dart";
import "apartment_snapshot.dart";
import "apartment_writer.dart";
import "tomojdom_api.dart";
import "tomojdom_data.dart";
import "tomojdom_token.dart";

/// The token is renewed when it has less than this left, or less than half its lifetime when that is longer.
const tokenRefreshMargin = Duration(minutes: 10);

/// How long before [token] runs out it is renewed: half its lifetime (the `ttl` claim, minutes), at least
/// [tokenRefreshMargin]. Renewing early leaves room for the poller's next passes when ToMojDom does not answer for a
/// while; a token that runs out can only be replaced by signing in again.
Duration renewBefore(TomojdomToken token) {
  final ttl = int.tryParse("${token.claims["ttl"]}");
  final half = ttl == null ? Duration.zero : Duration(minutes: ttl) ~/ 2;
  return half > tokenRefreshMargin ? half : tokenRefreshMargin;
}

/// Whether [token], stored to run out at [expiresAt], is renewed now. A temporary token (the one a sign-in gives
/// before the session has its fingerprint) is swapped at once, as the web app does.
bool renewDue(TomojdomToken token, DateTime expiresAt, DateTime now) =>
    token.isTemporary || !expiresAt.isAfter(now.add(renewBefore(token)));

/// Data is read again after this long.
const apartmentSyncInterval = Duration(hours: 3);

/// A household whose sync failed is tried again this often while its token lasts.
const syncRetryInterval = Duration(minutes: 5);

/// Keeps the household's ToMojDom token alive and its data in the household. Shared by the endpoint and the poller.
///
/// ToMojDom may end the old token when it issues a new one, so everything that uses or renews a household's token
/// runs one at a time ([locked]) and starts from the row as it is in the database, never from a copy read earlier:
/// a stale copy written back would put the ended token in place of the new one.
class ApartmentService {
  ApartmentService({TomojdomApi? api}) : api = api ?? TomojdomApi();

  final TomojdomApi api;

  static final _locks = SpaceLocks();
  static final _triedAt = <String, DateTime>{};
  static final _communities = <String, List<TomojdomCommunity>>{};

  /// Runs [body] when nothing else is using the token of household [space] (the endpoint and the poller share it).
  static Future<T> locked<T>(UuidValue space, Future<T> Function() body) => _locks.run(space, body);

  /// The communities of the household's account as last read from ToMojDom, to pick another one. Empty until the first
  /// sync after the server starts.
  static List<TomojdomCommunity> communitiesOf(UuidValue space) => _communities[space.uuid] ?? const [];

  /// Keeps [communities] for [communitiesOf].
  static void rememberCommunities(UuidValue space, List<TomojdomCommunity> communities) =>
      _communities[space.uuid] = communities;

  /// The household's account as it is now in the database.
  static Future<TomojdomAccount?> current(Session session, UuidValue space) =>
      TomojdomAccount.db.findFirstRow(session, where: (t) => t.spaceUuid.equals(space));

  /// The stored token, renewed first when it is about to expire. A token ToMojDom no longer accepts is reported as
  /// [ApartmentError.sessionExpired]: the household connects again. Call inside [locked].
  Future<(TomojdomAccount, TomojdomToken)> freshToken(Session session, TomojdomAccount account) async {
    final now = DateTime.now().toUtc();
    if (!account.expiresAt.isAfter(now)) throw const TomojdomApiException(ApartmentError.sessionExpired, "expired");
    final stored = storedToken(account);
    if (!renewDue(stored, account.expiresAt, now)) return (account, stored);
    final token = await api.refresh(stored);
    final saved = await TomojdomAccount.db.updateRow(
      session,
      account.copyWith(token: token.raw, cookies: token.cookieHeader, expiresAt: token.expiresAt, updatedAt: now),
    );
    return (saved, token);
  }

  /// The account's token with the cookies of its session.
  static TomojdomToken storedToken(TomojdomAccount account) =>
      TomojdomToken(account.token, issuedAt: account.updatedAt, cookies: TomojdomToken.parseCookies(account.cookies));

  /// Reads the community and writes it into the household. Errors are stored on the account and rethrown. Call
  /// inside [locked].
  Future<TomojdomAccount> sync(Session session, TomojdomAccount account) async {
    var current = account;
    TomojdomToken? used;
    try {
      final (fresh, token) = await freshToken(session, current);
      current = fresh;
      used = token;
      final person = await api.person(token);
      rememberCommunities(current.spaceUuid, person.communities);
      final community = person.communities.where((c) => c.id == current.communityId).firstOrNull;
      if (community == null) throw const TomojdomApiException(ApartmentError.noCommunity);
      final snapshot = await readApartment(api, token, community);
      await writeApartment(session, current, snapshot);
      final now = DateTime.now().toUtc();
      return await TomojdomAccount.db.updateRow(
        session,
        current.copyWith(communityName: community.name, cookies: token.cookieHeader, lastSyncedAt: now, updatedAt: now)
          ..lastError = null,
      );
    } on TomojdomApiException catch (error) {
      session.log("ToMojDom sync failed: $error", level: LogLevel.info);
      // With the cookies the portal set before it failed: the session goes on with them, not with the ones before.
      await TomojdomAccount.db.updateRow(
        session,
        current.copyWith(lastError: error.reason.name, cookies: used?.cookieHeader),
      );
      rethrow;
    }
  }

  /// One pass for every connected household: renews tokens about to expire and syncs the ones due.
  Future<void> tick(Session session) async {
    for (final listed in await TomojdomAccount.db.find(session)) {
      try {
        await locked(listed.spaceUuid, () => _pass(session, listed.spaceUuid));
      } on Object catch (error, stackTrace) {
        // The other households' tokens still have to be renewed in time.
        session.log(
          "ToMojDom: the pass of one household failed",
          level: LogLevel.error,
          exception: error,
          stackTrace: stackTrace,
        );
      }
    }
  }

  /// One household's part of a pass, inside [locked].
  Future<void> _pass(Session session, UuidValue space) async {
    // Read again under the lock: the household may have connected again, synced or disconnected meanwhile.
    final account = await current(session, space);
    if (account == null) return;
    final now = DateTime.now().toUtc();
    final key = space.uuid;
    try {
      switch (tickStep(account, now, triedAt: _triedAt[key])) {
        case TickStep.skip:
          return;
        case TickStep.sync:
          // Forgotten only when it works, whatever went wrong.
          _triedAt[key] = now;
          await sync(session, account);
          _triedAt.remove(key);
        case TickStep.renew:
          await freshToken(session, account);
      }
    } on TomojdomApiException catch (error) {
      session.log("ToMojDom pass failed: $error", level: LogLevel.info);
      if (error.reason != ApartmentError.sessionExpired) return;
      // The row as it is now: a renewal earlier in this pass may have stored a new token.
      final latest = await current(session, space);
      if (latest == null || latest.lastError == error.reason.name) return;
      await TomojdomAccount.db.updateRow(session, latest.copyWith(lastError: error.reason.name));
    }
  }
}

/// What one pass does with an account.
enum TickStep { skip, sync, renew }

/// An account is synced every [apartmentSyncInterval]. After a sync that did not work ([triedAt], the last one since
/// the server started) the next comes after [syncRetryInterval], so a portal in trouble is not asked every minute.
///
/// A refused call (401/403) marks the session expired, but it may be the portal's passing trouble: until the stored
/// token runs out the account is synced again (a sync clears the error when it works). After that only signing in again
/// helps.
TickStep tickStep(TomojdomAccount account, DateTime now, {DateTime? triedAt}) {
  final refused = account.lastError == ApartmentError.sessionExpired.name;
  if (refused && !account.expiresAt.isAfter(now)) return TickStep.skip;
  final lastSynced = account.lastSyncedAt;
  final due = refused || lastSynced == null || now.difference(lastSynced) >= apartmentSyncInterval;
  final waits = triedAt != null && now.difference(triedAt) < syncRetryInterval;
  return due && !waits ? TickStep.sync : TickStep.renew;
}
