import "dart:async";

import "package:domownik_client/domownik_client.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";

import "../../../config/apartment_config.dart";
import "../../../core/logger.dart";
import "../../../core/serverpod_client.dart";
import "../../../core/tomojdom_login_store.dart";
import "../../../providers/auth_provider.dart";
import "../../../providers/household_provider.dart";
import "../../../providers/sync_status_provider.dart";

part "tomojdom_connection.g.dart";

/// Where the ToMojDom password is kept on this device; overridden in tests.
@Riverpod(keepAlive: true)
TomojdomLoginStore tomojdomLoginStore(Ref ref) => const TomojdomLoginStore();

/// The household's ToMojDom connection. ToMojDom is reached only through our server (it keeps the token and writes
/// the community's data into the household), so everything here needs the internet; the data it wrote is local and
/// works offline. State: null while unknown (offline, no shared space yet).
///
/// ToMojDom ends its sessions now and then, and only the password opens a new one. It is kept on the device it was typed
/// on, never on our server, so that device watches the connection (whenever sync gets through, and every
/// [ApartmentConfig.connectionCheck] while the app stays open) and signs in again by itself.
@Riverpod(keepAlive: true)
class TomojdomConnection extends _$TomojdomConnection {
  /// Changes when the person connects or disconnects: an answer asked for before that says nothing about the login kept
  /// since.
  var _changes = 0;
  Future<ApartmentStatus?>? _signingIn;

  @override
  Future<ApartmentStatus?> build() {
    ref.listen(syncStatusProvider, (_, status) {
      if (status == SyncStatus.synced) unawaited(refresh());
    });
    final check = Timer.periodic(ApartmentConfig.connectionCheck, (_) => unawaited(refresh()));
    ref.onDispose(check.cancel);
    return _read(watchHouseholdSpace(ref));
  }

  /// Asks the server again: the other person may have connected or disconnected the account. Keeps what is known when
  /// that fails.
  Future<void> refresh() async {
    if (state.isLoading) return;
    final before = state;
    final status = await _read(await householdSpace(ref));
    // Something newer came meanwhile (signed in, disconnected).
    if (status != null && ref.mounted && identical(state, before)) state = AsyncData(status);
  }

  Future<ApartmentStatus?> _read(UuidValue? space) async {
    if (space == null) return null;
    final changes = _changes;
    try {
      final status = await ref.read(serverpodClientProvider).apartment.status(space);
      return await _signInAgain(space, status, changes) ?? status;
    } on Exception catch (e, stackTrace) {
      appLogger.info("ToMojDom status unavailable", e, stackTrace);
      return null;
    }
  }

  /// Signs in with the login kept on this device when the session of [status] ended. Null when there is nothing to do or
  /// it did not work. Forgets a login that is no longer good for anything.
  Future<ApartmentStatus?> _signInAgain(UuidValue space, ApartmentStatus status, int changes) async {
    if (status.connected && status.error != ApartmentError.sessionExpired) return null;
    final store = ref.read(tomojdomLoginStoreProvider);
    final login = await store.read();
    if (login == null || changes != _changes || !ref.mounted) return null;
    // Disconnected or connected to another account by the other person, or kept by someone who was signed in here before.
    final current =
        status.connected &&
        login.userNumber == status.userNumber &&
        login.owner == ref.read(authProvider)?.authUserId.uuid;
    if (!current) {
      await store.clear();
      return null;
    }
    return _signingIn ??= _signInWith(space, login, store).whenComplete(() => _signingIn = null);
  }

  Future<ApartmentStatus?> _signInWith(UuidValue space, TomojdomLogin login, TomojdomLoginStore store) async {
    try {
      final status = await ref.read(patientClientProvider).apartment.connect(space, login.userNumber, login.password);
      appLogger.info("ToMojDom: signed in again");
      return status;
    } on ApartmentException catch (e) {
      appLogger.warning("ToMojDom: could not sign in again (${e.reason.name})");
      // A password that changed is not tried over and over: the portal could lock the account.
      if (e.reason case ApartmentError.signInFailed || ApartmentError.passwordChangeRequired) await store.clear();
      return null;
    }
  }

  /// Signs the household in and keeps the login on this device. Throws [ApartmentException] (wrong password, ToMojDom
  /// down) for the form to show.
  Future<void> connect(int userNumber, String password) async {
    final space = await requireHouseholdSpace(ref);
    final status = await ref.read(patientClientProvider).apartment.connect(space, userNumber, password);
    _changes++;
    final owner = ref.read(authProvider)?.authUserId.uuid;
    if (owner != null) {
      await ref.read(tomojdomLoginStoreProvider).write((owner: owner, userNumber: userNumber, password: password));
    }
    state = AsyncData(status);
  }

  Future<void> setCommunity(int communityId) async {
    final space = await requireHouseholdSpace(ref);
    state = AsyncData(await ref.read(patientClientProvider).apartment.setCommunity(space, communityId));
  }

  /// Reads ToMojDom now; the new data comes to the phone with the next sync.
  Future<void> syncNow() async {
    final space = await requireHouseholdSpace(ref);
    try {
      state = AsyncData(await ref.read(patientClientProvider).apartment.syncNow(space));
    } on ApartmentException catch (e) {
      final current = state.value;
      if (current != null && e.reason == ApartmentError.sessionExpired) {
        // Signing in reads everything anew.
        final again = await _signInAgain(space, current.copyWith(error: e.reason), _changes);
        if (again != null) {
          state = AsyncData(again);
          return;
        }
      }
      if (current != null && ref.mounted) state = AsyncData(current.copyWith(error: e.reason));
      rethrow;
    }
  }

  Future<void> disconnect() async {
    final space = await requireHouseholdSpace(ref);
    _changes++;
    await ref.read(tomojdomLoginStoreProvider).clear();
    state = AsyncData(await ref.read(serverpodClientProvider).apartment.disconnect(space));
  }
}
