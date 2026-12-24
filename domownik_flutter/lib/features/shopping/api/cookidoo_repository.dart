import "dart:async";
import "dart:convert";

import "package:clock/clock.dart";
import "package:domownik_client/domownik_client.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";
import "package:shared_preferences/shared_preferences.dart";

import "../../../config/cookidoo_config.dart";
import "../../../core/logger.dart";
import "../../../core/serverpod_client.dart";
import "../../../providers/household_provider.dart";
import "../../../providers/sync_session_provider.dart";
import "../../../providers/sync_status_provider.dart";
import "../../../utils/store_changes.dart";
import "../utils/cookidoo_merge.dart";

part "cookidoo_repository.g.dart";

/// The household's Cookidoo connection and its list exchange. Cookidoo is reached only through our server (it keeps
/// the tokens); everything here needs the internet, while the shopping list itself stays local and works offline.
/// State: null while unknown (offline, no shared space yet); asked again once sync is back.
@Riverpod(keepAlive: true)
class Cookidoo extends _$Cookidoo {
  Timer? _pending;
  DateTime? _lastSync;
  Future<void>? _running;

  @override
  Future<CookidooStatus?> build() {
    ref
      ..onDispose(() => _pending?.cancel())
      ..listen(syncStatusProvider, (_, status) {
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

  Future<CookidooStatus?> _read(UuidValue? space) async {
    if (space == null) return null;
    try {
      return await ref.read(serverpodClientProvider).cookidoo.status(space);
    } on Exception catch (e, stackTrace) {
      appLogger.info("Cookidoo status unavailable", e, stackTrace);
      return null;
    }
  }

  /// Signs the household in. Throws [CookidooException] (wrong password, Cookidoo down) for the form to show.
  Future<void> connect(String email, String password) async {
    final space = await requireHouseholdSpace(ref);
    final status = await ref
        .read(serverpodClientProvider)
        .cookidoo
        .connect(space, email, password, CookidooConfig.locale);
    state = AsyncData(status);
    await sync();
  }

  Future<void> disconnect() async {
    final space = await requireHouseholdSpace(ref);
    state = AsyncData(await ref.read(serverpodClientProvider).cookidoo.disconnect(space));
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(CookidooConfig.memoryKey);
    await prefs.remove(CookidooConfig.removedKey);
  }

  Future<void> setPushAdditional({required bool value}) async {
    final space = await requireHouseholdSpace(ref);
    state = AsyncData(await ref.read(serverpodClientProvider).cookidoo.setPushAdditional(space, value));
  }

  /// A sync shortly after the last call (check-offs in a row become one request).
  void schedule() {
    if (state.value?.connected != true) return;
    _pending?.cancel();
    _pending = Timer(CookidooConfig.pushDelay, () => unawaited(sync()));
  }

  /// [schedule] after a product was typed in, when those go to Cookidoo too.
  void scheduleAdded() {
    if (state.value?.pushAdditional ?? false) schedule();
  }

  /// [sync] when the person comes back to the app, unless there was one a moment ago.
  Future<void> syncOnResume() async {
    final last = _lastSync;
    if (last != null && clock.now().difference(last) < CookidooConfig.resumeInterval) return;
    await sync();
  }

  /// Notes that the linked ones of [items] were deleted in the app and tells Cookidoo soon.
  Future<void> itemsDeleted(List<ShoppingItem> items) async {
    final removed = {for (final item in items) ?item.cookidooId: item.source != ShoppingSource.cookidoo};
    if (removed.isEmpty || state.value?.connected != true) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      CookidooConfig.removedKey,
      jsonEncode({..._readFlags(prefs, CookidooConfig.removedKey), ...removed}),
    );
    if (ref.mounted) schedule();
  }

  /// Sends the app's check-offs, takes Cookidoo's list and merges it into the local one. Never throws: a failure
  /// shows as the "no connection" badge, the local list stays as it is.
  Future<void> sync() async {
    _pending?.cancel();
    // One exchange at a time: two at once would send the same check-offs twice.
    for (var running = _running; running != null; running = _running) {
      await running;
    }
    final run = _syncSafely();
    _running = run;
    try {
      await run;
    } finally {
      _running = null;
    }
  }

  Future<void> _syncSafely() async {
    try {
      await _sync();
    } on Exception catch (e, stackTrace) {
      // The local side failed (signed out, database closed): the next sync tries again.
      appLogger.warning("Cookidoo sync could not update the local list", e, stackTrace);
    }
  }

  Future<void> _sync() async {
    final status = state.value;
    if (status == null || !status.connected) return;
    final space = await householdSpace(ref);
    if (space == null) return;
    final prefs = await SharedPreferences.getInstance();
    final memory = _readFlags(prefs, CookidooConfig.memoryKey);
    final removed = _readFlags(prefs, CookidooConfig.removedKey);
    final session = await ref.read(syncSessionProvider.future);
    final local = await ShoppingItem.db.find(session);
    final outgoing = cookidooOutgoing(local, memory, pushAdditional: status.pushAdditional, removed: removed);
    final CookidooList list;
    try {
      list = await ref.read(serverpodClientProvider).cookidoo.sync(space, outgoing.changes, outgoing.add);
    } on CookidooException catch (e) {
      if (ref.mounted) state = AsyncData(status.copyWith(error: e.reason));
      return;
    } on Exception catch (e, stackTrace) {
      appLogger.info("Cookidoo sync failed", e, stackTrace);
      if (ref.mounted) state = AsyncData(status.copyWith(error: CookidooError.unreachable));
      return;
    }
    await writeInHousehold(ref, (session, transaction) async {
      // Read again inside the transaction: the list may have changed during the call.
      final current = await ShoppingItem.db.find(session, transaction: transaction);
      final merge = mergeCookidoo(
        local: current,
        remote: list.items,
        memory: memory,
        sent: outgoing,
        space: space,
        now: clock.now().toUtc(),
        me: await myMemberId(ref, session, transaction: transaction),
      );
      if (merge.insert.isNotEmpty) await ShoppingItem.db.insert(session, merge.insert, transaction: transaction);
      final before = {for (final item in current) item.id: item};
      for (final item in merge.update) {
        await item.storeChanges(session, since: before[item.id], transaction: transaction);
      }
      if (merge.delete.isNotEmpty) await ShoppingItem.db.delete(session, merge.delete, transaction: transaction);
      await prefs.setString(CookidooConfig.memoryKey, jsonEncode(merge.memory));
    });
    // Without the ones sent now; more may have been deleted during the call.
    final left = _readFlags(prefs, CookidooConfig.removedKey)..removeWhere((id, _) => removed.containsKey(id));
    await prefs.setString(CookidooConfig.removedKey, jsonEncode(left));
    _lastSync = clock.now();
    if (ref.mounted && status.error != null) state = AsyncData(status.copyWith()..error = null);
  }

  /// The map of Cookidoo item ids kept under [key].
  Map<String, bool> _readFlags(SharedPreferences prefs, String key) {
    final raw = prefs.getString(key);
    if (raw == null) return {};
    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, Object?>) return {};
    return {
      for (final MapEntry(:key, :value) in decoded.entries)
        if (value is bool) key: value,
    };
  }
}
