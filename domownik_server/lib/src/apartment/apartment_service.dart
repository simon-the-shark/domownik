import "package:serverpod/serverpod.dart";

import "../generated/protocol.dart";
import "apartment_sync.dart";
import "tomojdom_api.dart";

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

/// Data is read again after this long.
const apartmentSyncInterval = Duration(hours: 3);

/// Keeps the household's ToMojDom token alive and its data in the household. Shared by the endpoint and the poller.
class ApartmentService {
  ApartmentService({TomojdomApi? api}) : api = api ?? TomojdomApi();

  final TomojdomApi api;

  /// The stored token, renewed first when it is about to expire. A token ToMojDom no longer accepts is reported as
  /// [ApartmentError.sessionExpired]: the household connects again.
  Future<(TomojdomAccount, TomojdomToken)> freshToken(Session session, TomojdomAccount account) async {
    final now = DateTime.now().toUtc();
    if (!account.expiresAt.isAfter(now)) throw const TomojdomApiException(ApartmentError.sessionExpired, "expired");
    final stored = storedToken(account);
    if (account.expiresAt.isAfter(now.add(renewBefore(stored)))) return (account, stored);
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

  /// Reads the community and writes it into the household. Errors are stored on the account and rethrown.
  Future<TomojdomAccount> sync(Session session, TomojdomAccount account) async {
    var current = account;
    try {
      final (fresh, token) = await freshToken(session, current);
      current = fresh;
      final person = await api.person(token);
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
      await TomojdomAccount.db.updateRow(session, current.copyWith(lastError: error.reason.name));
      rethrow;
    }
  }

  /// One pass for every connected household: renews tokens about to expire and syncs the ones due.
  Future<void> tick(Session session) async {
    final now = DateTime.now().toUtc();
    for (final account in await TomojdomAccount.db.find(session)) {
      try {
        switch (tickStep(account, now)) {
          case TickStep.skip:
            continue;
          case TickStep.sync:
            await sync(session, account);
          case TickStep.renew:
            await freshToken(session, account);
        }
      } on TomojdomApiException catch (error) {
        if (error.reason == ApartmentError.sessionExpired) {
          await TomojdomAccount.db.updateRow(session, account.copyWith(lastError: error.reason.name));
        }
      }
    }
  }
}

/// What one pass does with an account.
enum TickStep { skip, sync, renew }

/// A refused call (401/403) marks the session expired, but it may be the portal's passing trouble: until the stored
/// token runs out the account is synced again every pass (a sync clears the error when it works). After that only
/// signing in again helps.
TickStep tickStep(TomojdomAccount account, DateTime now) {
  final refused = account.lastError == ApartmentError.sessionExpired.name;
  if (refused) return account.expiresAt.isAfter(now) ? TickStep.sync : TickStep.skip;
  final lastSynced = account.lastSyncedAt;
  return lastSynced == null || now.difference(lastSynced) >= apartmentSyncInterval ? TickStep.sync : TickStep.renew;
}
