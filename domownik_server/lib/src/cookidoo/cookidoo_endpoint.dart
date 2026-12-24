import "package:serverpod/serverpod.dart";

import "../core/household_access.dart";
import "../core/space_locks.dart";
import "../generated/protocol.dart";
import "cookidoo_api.dart";
import "cookidoo_update.dart";

/// The household's Cookidoo shopping list. The app keeps its own list and calls [sync] to exchange check-offs;
/// the server only holds the Cookidoo tokens (one account per household, shared by both people).
class CookidooEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  /// Tokens are refreshed this long before they expire.
  static const refreshMargin = Duration(minutes: 5);

  /// Both phones sync the same list: without the lock they could renew the token at once, and the one Vorwerk ended
  /// might be the one stored.
  static final _locks = SpaceLocks();

  Future<CookidooStatus> status(Session session, UuidValue space) async {
    await _checkMember(session, space);
    final account = await _account(session, space);
    return _statusOf(account);
  }

  /// Signs the household in to Cookidoo. The password is passed to Vorwerk once and never stored.
  Future<CookidooStatus> connect(Session session, UuidValue space, String email, String password, String locale) async {
    await _checkMember(session, space);
    // The locale picks the Cookidoo host and URL paths, so only a plain language-country code is accepted.
    if (!RegExp(r"^[a-z]{2}-[A-Z]{2}$").hasMatch(locale)) throw CookidooException(reason: CookidooError.unreachable);
    final api = CookidooApi(locale: locale);
    final CookidooTokens tokens;
    try {
      tokens = await api.login(email.trim(), password);
    } on CookidooApiException catch (error) {
      session.log("Cookidoo sign-in failed: $error", level: LogLevel.info);
      throw CookidooException(reason: error.reason);
    }
    return _locks.run(space, () async {
      final existing = await _account(session, space);
      final account = CookidooAccount(
        id: existing?.id,
        spaceUuid: space,
        email: email.trim(),
        locale: locale,
        accessToken: tokens.accessToken,
        refreshToken: tokens.refreshToken,
        expiresAt: tokens.expiresAt,
        pushAdditional: existing?.pushAdditional ?? false,
        updatedAt: DateTime.now().toUtc(),
      );
      final saved = existing == null
          ? await CookidooAccount.db.insertRow(session, account)
          : await CookidooAccount.db.updateRow(session, account);
      return _statusOf(saved);
    });
  }

  Future<CookidooStatus> disconnect(Session session, UuidValue space) async {
    await _checkMember(session, space);
    return _locks.run(space, () async {
      await CookidooAccount.db.deleteWhere(session, where: (t) => t.spaceUuid.equals(space));
      return _statusOf(null);
    });
  }

  /// Whether manual items of the list also go to Cookidoo's additional items.
  Future<CookidooStatus> setPushAdditional(Session session, UuidValue space, bool value) async {
    await _checkMember(session, space);
    return _locks.run(space, () async {
      final account = await _account(session, space);
      if (account == null) throw CookidooException(reason: CookidooError.notConnected);
      return _statusOf(await CookidooAccount.db.updateRow(session, account.copyWith(pushAdditional: value)));
    });
  }

  /// Applies the app's check-offs ([changes]) and new additional items ([add], only when pushing is on), then
  /// returns Cookidoo's whole list for the app to merge into its own.
  Future<CookidooList> sync(Session session, UuidValue space, List<CookidooChange> changes, List<String> add) async {
    await _checkMember(session, space);
    return _locks.run(space, () => _sync(session, space, changes, add));
  }

  /// [sync] inside the lock.
  Future<CookidooList> _sync(Session session, UuidValue space, List<CookidooChange> changes, List<String> add) async {
    final stored = await _account(session, space);
    if (stored == null) throw CookidooException(reason: CookidooError.notConnected);
    final api = CookidooApi(locale: stored.locale);
    var account = stored;
    try {
      account = await _fresh(session, api, account);
      var items = await api.shoppingList(account.accessToken);
      final update = cookidooUpdate(items, changes, account.pushAdditional ? add : const []);
      if (update.changes.isNotEmpty || update.add.isNotEmpty) {
        await api.setOwned(account.accessToken, update.changes);
        await api.addAdditional(account.accessToken, update.add);
        items = await api.shoppingList(account.accessToken);
      }
      if (account.lastError != null) await CookidooAccount.db.updateRow(session, account.copyWith()..lastError = null);
      return CookidooList(items: items);
    } on CookidooApiException catch (error) {
      session.log("Cookidoo sync failed: $error", level: LogLevel.info);
      await CookidooAccount.db.updateRow(session, account.copyWith(lastError: error.reason.name));
      throw CookidooException(reason: error.reason);
    }
  }

  Future<CookidooAccount> _fresh(Session session, CookidooApi api, CookidooAccount account) async {
    if (account.expiresAt.isAfter(DateTime.now().toUtc().add(refreshMargin))) return account;
    final tokens = await api.refresh(account.refreshToken);
    return CookidooAccount.db.updateRow(
      session,
      account.copyWith(
        accessToken: tokens.accessToken,
        refreshToken: tokens.refreshToken,
        expiresAt: tokens.expiresAt,
        updatedAt: DateTime.now().toUtc(),
      ),
    );
  }

  Future<CookidooAccount?> _account(Session session, UuidValue space) =>
      CookidooAccount.db.findFirstRow(session, where: (t) => t.spaceUuid.equals(space));

  CookidooStatus _statusOf(CookidooAccount? account) => CookidooStatus(
    connected: account != null,
    email: account?.email,
    pushAdditional: account?.pushAdditional ?? false,
    error: account?.lastError == null ? null : CookidooError.values.asNameMap()[account!.lastError],
  );

  Future<void> _checkMember(Session session, UuidValue space) =>
      requireMember(session, space, refuse: () => CookidooException(reason: CookidooError.notMember));
}
