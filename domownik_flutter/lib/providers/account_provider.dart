import "package:riverpod_annotation/riverpod_annotation.dart";
import "package:shared_preferences/shared_preferences.dart";

import "../config/account_config.dart";
import "../core/diabetyk24_session_store.dart";
import "../core/local_database.dart";
import "../core/logger.dart";
import "../core/sentry.dart";
import "../core/serverpod_client.dart";
import "../core/tomojdom_login_store.dart";
import "auth_provider.dart";
import "google_calendar_provider.dart";
import "household_provider.dart";
import "sync_status_provider.dart";

part "account_provider.g.dart";

/// Empties this device's database; overridden in tests.
@Riverpod(keepAlive: true)
Future<void> Function() localDataEraser(Ref ref) {
  final client = ref.watch(serverpodClientProvider);
  return () => eraseLocalDatabase(client);
}

/// The signed-in person's account.
@Riverpod(keepAlive: true)
class AccountActions extends _$AccountActions {
  @override
  void build() {}

  /// Deletes the account on the server (what the person wrote stays with the others in the household) and everything
  /// about it on this device, then signs out.
  ///
  /// In a household it needs a finished sync ([NotSyncedException] otherwise): this phone can't send its last changes
  /// once the account is gone.
  Future<void> delete() async {
    final joined = ref.read(householdStateProvider).value?.joined ?? false;
    if (joined && ref.read(syncStatusProvider) != SyncStatus.synced) throw const NotSyncedException();
    final erase = ref.read(localDataEraserProvider);
    await ref.read(serverpodClientProvider).account.delete();
    appLogger.info("The account was deleted");
    // The account is gone: whatever fails from here on, the rest has to be cleaned up and the person signed out.
    await _attempt("Google", ref.read(googleCalendarProvider.notifier).disconnect);
    await _attempt("Diabetyk24", () async {
      const store = Diabetyk24SessionStore();
      await store.clear();
      await store.clearWebCookies();
    });
    await _attempt("ToMojDom", const TomojdomLoginStore().clear);
    await _attempt("the session", ref.read(authProvider.notifier).signOut);
    await _attempt("the preferences", () async {
      final preferences = await SharedPreferences.getInstance();
      for (final key in preferences.getKeys()) {
        if (!AccountConfig.keptPreferences.any(key.startsWith)) await preferences.remove(key);
      }
    });
    await _attempt("the database", erase);
  }

  Future<void> _attempt(String what, Future<void> Function() clean) async {
    try {
      await clean();
    } on Object catch (error, stackTrace) {
      reportError(error, stackTrace, message: "Deleting the account: could not clean up $what");
    }
  }
}
