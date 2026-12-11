import "package:serverpod/serverpod.dart";

import "../generated/protocol.dart";
import "apartment_sync.dart";
import "tomojdom_api.dart";

/// The token is renewed when it has less than this left.
const tokenRefreshMargin = Duration(minutes: 10);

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
    if (account.expiresAt.isAfter(now.add(tokenRefreshMargin))) return (account, stored);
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
      if (account.lastError == ApartmentError.sessionExpired.name) continue;
      try {
        final due = account.lastSyncedAt == null || now.difference(account.lastSyncedAt!) >= apartmentSyncInterval;
        if (due) {
          await sync(session, account);
        } else {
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
