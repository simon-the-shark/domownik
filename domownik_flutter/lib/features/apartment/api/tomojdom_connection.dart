import "package:domownik_client/domownik_client.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";

import "../../../core/logger.dart";
import "../../../core/serverpod_client.dart";
import "../../../providers/sync_session_provider.dart";

part "tomojdom_connection.g.dart";

/// The household's ToMojDom connection. ToMojDom is reached only through our server (it keeps the token and writes
/// the community's data into the household), so everything here needs the internet; the data it wrote is local and
/// works offline. State: null while unknown (offline, no shared space yet).
@Riverpod(keepAlive: true)
class TomojdomConnection extends _$TomojdomConnection {
  @override
  Future<ApartmentStatus?> build() async {
    final space = await _space();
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
    final space = await _requireSpace();
    state = AsyncData(await ref.read(serverpodClientProvider).apartment.connect(space, userNumber, password));
  }

  Future<void> setCommunity(int communityId) async {
    final space = await _requireSpace();
    state = AsyncData(await ref.read(serverpodClientProvider).apartment.setCommunity(space, communityId));
  }

  /// Reads ToMojDom now; the new data comes to the phone with the next sync.
  Future<void> syncNow() async {
    final space = await _requireSpace();
    try {
      state = AsyncData(await ref.read(serverpodClientProvider).apartment.syncNow(space));
    } on ApartmentException catch (e) {
      final current = state.value;
      if (current != null && ref.mounted) state = AsyncData(current.copyWith(error: e.reason));
      rethrow;
    }
  }

  Future<void> disconnect() async {
    final space = await _requireSpace();
    state = AsyncData(await ref.read(serverpodClientProvider).apartment.disconnect(space));
  }

  Future<UuidValue?> _space() async {
    final session = await ref.read(syncSessionProvider.future);
    return (await Household.db.findFirstRow(session, orderBy: (t) => t.createdAt))?.spaceUuid;
  }

  Future<UuidValue> _requireSpace() async =>
      await _space() ?? (throw StateError("The household has no shared space yet"));
}
