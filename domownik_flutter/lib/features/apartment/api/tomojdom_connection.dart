import "dart:async";

import "package:domownik_client/domownik_client.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";

import "../../../core/logger.dart";
import "../../../core/serverpod_client.dart";
import "../../../providers/household_provider.dart";
import "../../../providers/sync_status_provider.dart";

part "tomojdom_connection.g.dart";

/// The household's ToMojDom connection. ToMojDom is reached only through our server (it keeps the token and writes
/// the community's data into the household), so everything here needs the internet; the data it wrote is local and
/// works offline. State: null while unknown (offline, no shared space yet); asked again once sync is back.
@Riverpod(keepAlive: true)
class TomojdomConnection extends _$TomojdomConnection {
  @override
  Future<ApartmentStatus?> build() {
    ref.listen(syncStatusProvider, (_, status) {
      if (status == SyncStatus.synced && state.value == null) unawaited(refresh());
    });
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
    try {
      return await ref.read(serverpodClientProvider).apartment.status(space);
    } on Exception catch (e, stackTrace) {
      appLogger.info("ToMojDom status unavailable", e, stackTrace);
      return null;
    }
  }

  /// Signs the household in. Throws [ApartmentException] (wrong password, ToMojDom down) for the form to show.
  Future<void> connect(int userNumber, String password) async {
    final space = await requireHouseholdSpace(ref);
    state = AsyncData(await ref.read(serverpodClientProvider).apartment.connect(space, userNumber, password));
  }

  Future<void> setCommunity(int communityId) async {
    final space = await requireHouseholdSpace(ref);
    state = AsyncData(await ref.read(serverpodClientProvider).apartment.setCommunity(space, communityId));
  }

  /// Reads ToMojDom now; the new data comes to the phone with the next sync.
  Future<void> syncNow() async {
    final space = await requireHouseholdSpace(ref);
    try {
      state = AsyncData(await ref.read(serverpodClientProvider).apartment.syncNow(space));
    } on ApartmentException catch (e) {
      final current = state.value;
      if (current != null && ref.mounted) state = AsyncData(current.copyWith(error: e.reason));
      rethrow;
    }
  }

  Future<void> disconnect() async {
    final space = await requireHouseholdSpace(ref);
    state = AsyncData(await ref.read(serverpodClientProvider).apartment.disconnect(space));
  }
}
