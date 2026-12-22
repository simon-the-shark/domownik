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
import "../../../utils/store_changes.dart";
import "../utils/cookidoo_merge.dart";

part "cookidoo_repository.g.dart";

/// The household's Cookidoo connection and its list exchange. Cookidoo is reached only through our server (it keeps
/// the tokens); everything here needs the internet, while the shopping list itself stays local and works offline.
/// State: null while unknown (offline, no shared space yet).
@Riverpod(keepAlive: true)
class Cookidoo extends _$Cookidoo {
  Timer? _pending;
  Future<void>? _running;

  @override
  Future<CookidooStatus?> build() async {
    ref.onDispose(() => _pending?.cancel());
    final space = await _space();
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
    final space = await _requireSpace();
    final status = await ref
        .read(serverpodClientProvider)
        .cookidoo
        .connect(space, email, password, CookidooConfig.locale);
    state = AsyncData(status);
    await sync();
  }

  Future<void> disconnect() async {
    final space = await _requireSpace();
    state = AsyncData(await ref.read(serverpodClientProvider).cookidoo.disconnect(space));
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(CookidooConfig.memoryKey);
  }

  Future<void> setPushAdditional({required bool value}) async {
    final space = await _requireSpace();
    state = AsyncData(await ref.read(serverpodClientProvider).cookidoo.setPushAdditional(space, value));
  }

  /// A sync shortly after the last call (check-offs in a row become one request).
  void schedule() {
    if (state.value?.connected != true) return;
    _pending?.cancel();
    _pending = Timer(CookidooConfig.pushDelay, () => unawaited(sync()));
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
    final space = await _space();
    if (space == null) return;
    final prefs = await SharedPreferences.getInstance();
    final memory = _readMemory(prefs);
    final session = await ref.read(syncSessionProvider.future);
    final local = await ShoppingItem.db.find(session);
    final outgoing = cookidooOutgoing(local, memory, pushAdditional: status.pushAdditional);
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
    if (ref.mounted && status.error != null) state = AsyncData(status.copyWith()..error = null);
  }

  CookidooMemory _readMemory(SharedPreferences prefs) {
    final raw = prefs.getString(CookidooConfig.memoryKey);
    if (raw == null) return {};
    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, Object?>) return {};
    return {
      for (final MapEntry(:key, :value) in decoded.entries)
        if (value is bool) key: value,
    };
  }

  Future<UuidValue?> _space() async {
    final session = await ref.read(syncSessionProvider.future);
    return (await Household.db.findFirstRow(session, orderBy: (t) => t.createdAt))?.spaceUuid;
  }

  Future<UuidValue> _requireSpace() async =>
      await _space() ?? (throw StateError("The household has no shared space yet"));
}
