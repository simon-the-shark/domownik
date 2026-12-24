import "dart:async";
import "dart:convert";

import "package:clock/clock.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";
import "package:shared_preferences/shared_preferences.dart";

import "../../../config/diabetyk24_config.dart";
import "../../../core/diabetyk24_api.dart";
import "../../../core/diabetyk24_session_store.dart";
import "../../../core/logger.dart";
import "../../../providers/auth_provider.dart";
import "../models/diabetyk24_order.dart";
import "../models/diabetyk24_status.dart";
import "../utils/diabetyk24_history.dart";
import "../utils/diabetyk24_orders.dart";
import "medicine_repository.dart";

part "diabetyk24_repository.g.dart";

@Riverpod(keepAlive: true)
Diabetyk24Api diabetyk24Api(Ref ref) => Diabetyk24Api();

@Riverpod(keepAlive: true)
Diabetyk24SessionStore diabetyk24SessionStore(Ref ref) => const Diabetyk24SessionStore();

/// The Diabetyk24 order import. It works per phone: the session lives in this phone's secure storage and the
/// shop answers only phones (it refuses cloud servers). Imported purchases are ordinary synced rows.
@Riverpod(keepAlive: true)
class Diabetyk24 extends _$Diabetyk24 {
  Future<void>? _running;

  /// Changes when the phone is disconnected or another person signs in, so a check still running then stops and stores
  /// nothing.
  var _connection = 0;

  @override
  Future<Diabetyk24Status> build() async {
    final userId = ref.watch(authProvider.select((auth) => auth?.authUserId))?.uuid;
    _connection++;
    final store = ref.read(diabetyk24SessionStoreProvider);
    final session = await store.read();
    final prefs = await SharedPreferences.getInstance();
    // The shop's account belongs to the person who connected it: the orders tell about their health.
    if (session != null && userId != null) {
      final owner = await store.readOwner();
      if (owner == null) {
        await store.writeOwner(userId);
      } else if (owner != userId) {
        // The cookies go first: while the WebView has them, "Połącz konto" would open the other person's account.
        await store.clearWebCookies();
        await store.clear();
        await _forgetOrders(prefs);
        await prefs.remove(Diabetyk24Config.dismissedKey);
        await prefs.remove(Diabetyk24Config.addedKey);
        return const Diabetyk24Status();
      }
    }
    if (userId == null) return const Diabetyk24Status();
    final raw = prefs.getString(Diabetyk24Config.ordersKey);
    final checkedAt = prefs.getString(Diabetyk24Config.checkedAtKey);
    return Diabetyk24Status(
      connected: session != null,
      orders: raw == null ? const IList.empty() : diabetyk24OrdersFromJson(jsonDecode(raw)).lock,
      checkedAt: checkedAt == null ? null : DateTime.tryParse(checkedAt),
      dismissed: (prefs.getStringList(Diabetyk24Config.dismissedKey) ?? const <String>[]).toISet(),
    );
  }

  /// Stores the session from the WebView and checks the orders right away.
  Future<void> connect(Diabetyk24Session session) async {
    final userId = ref.read(authProvider)?.authUserId;
    if (userId == null) return;
    final store = ref.read(diabetyk24SessionStoreProvider);
    final current = await future;
    await store.writeOwner(userId.uuid);
    await store.write(session);
    if (!ref.mounted) return;
    state = AsyncData(current.copyWith(connected: true, problem: null));
    await refresh(force: true);
  }

  /// Forgets the session, the WebView's cookies and the cached orders. Recorded purchases stay.
  Future<void> disconnect() async {
    _connection++;
    final store = ref.read(diabetyk24SessionStoreProvider);
    await store.clear();
    await _forgetOrders(await SharedPreferences.getInstance());
    final current = await future;
    if (ref.mounted) state = AsyncData(Diabetyk24Status(dismissed: current.dismissed));
    await store.clearWebCookies();
  }

  Future<void> _forgetOrders(SharedPreferences prefs) async {
    await prefs.remove(Diabetyk24Config.ordersKey);
    await prefs.remove(Diabetyk24Config.checkedAtKey);
    await prefs.remove(Diabetyk24Config.historyReadKey);
  }

  /// Reads the new orders, at most once per [Diabetyk24Config.refreshInterval] unless [force]d (the shop allowed about
  /// one automatic check a day), and adds the diabetes supplies of the last year the cabinet does not have yet. Never
  /// throws: a failure shows as the status' `problem`.
  Future<void> refresh({bool force = false}) async {
    for (var running = _running; running != null; running = _running) {
      await running;
    }
    final run = _refreshSafely(force: force);
    _running = run;
    try {
      await run;
    } finally {
      _running = null;
    }
  }

  Future<void> _refreshSafely({required bool force}) async {
    try {
      await _refresh(force: force);
    } on Exception catch (e, stackTrace) {
      // Secure storage or preferences unavailable: the next opening tries again.
      appLogger.warning("Diabetyk24 check could not run", e, stackTrace);
    }
  }

  Future<void> _refresh({required bool force}) async {
    final current = await future;
    if (!current.connected) return;
    final connection = _connection;
    final prefs = await SharedPreferences.getInstance();
    // Null: never tried, also on a phone connected before the app read more than the first page.
    final historyRead = prefs.getBool(Diabetyk24Config.historyReadKey);
    final checkedAt = current.checkedAt;
    if (!force &&
        historyRead != null &&
        checkedAt != null &&
        clock.now().difference(checkedAt) < Diabetyk24Config.refreshInterval) {
      return;
    }
    final session = await ref.read(diabetyk24SessionStoreProvider).read();
    if (session == null) return;

    Diabetyk24Problem? problem;
    var orders = current.orders.unlock;
    var checked = current.checkedAt;
    var added = const IList<String>.empty();
    try {
      final read = await _readOrders(session, known: historyRead ?? false ? orders : const []);
      if (!ref.mounted || connection != _connection) return;
      orders = mergeOrders(orders, read.orders);
      checked = clock.now();
      await prefs.setString(Diabetyk24Config.ordersKey, jsonEncode(diabetyk24OrdersToJson(orders)));
      await prefs.setString(Diabetyk24Config.checkedAtKey, checked.toIso8601String());
      await prefs.setBool(Diabetyk24Config.historyReadKey, (historyRead ?? false) || read.complete);
      appLogger.info("Diabetyk24: read ${read.orders.length} orders");
      added = await _addMissing(orders, prefs);
    } on Diabetyk24SignedOutException {
      problem = Diabetyk24Problem.signedOut;
    } on Diabetyk24Exception catch (e, stackTrace) {
      appLogger.info("Diabetyk24 check failed", e, stackTrace);
      problem = Diabetyk24Problem.unreachable;
    }
    if (!ref.mounted || connection != _connection) return;
    // Order lines may have been skipped while the shop was answering.
    final latest = state.value ?? current;
    state = AsyncData(latest.copyWith(orders: orders.toIList(), checkedAt: checked, problem: problem, added: added));
  }

  /// Reads the order history page by page until an order among [known], one older than a year or the last page.
  /// `complete` is false when a further page failed: until the year is read, the next check goes back again.
  Future<({List<Diabetyk24Order> orders, bool complete})> _readOrders(
    Diabetyk24Session session, {
    required List<Diabetyk24Order> known,
  }) async {
    final connection = _connection;
    final store = ref.read(diabetyk24SessionStoreProvider);
    final api = ref.read(diabetyk24ApiProvider);
    final numbers = {for (final order in known) order.number};
    final read = <String, Diabetyk24Order>{};
    var current = session;
    String? path = Diabetyk24Config.ordersPath;
    for (var number = 1; path != null && number <= Diabetyk24Config.maxPages; number++) {
      final ({String html, Diabetyk24Session session}) page;
      try {
        page = await api.ordersPage(current, path: path);
      } on Exception catch (e, stackTrace) {
        // Without the first page there is nothing; the orders of the pages before a failed one are good.
        if (number == 1) rethrow;
        appLogger.info("Diabetyk24: page $number of the orders failed", e, stackTrace);
        return (orders: read.values.toList(), complete: false);
      }
      // Disconnected meanwhile: the session was just forgotten.
      if (!ref.mounted || connection != _connection) break;
      current = page.session;
      await store.write(current);
      final orders = parseDiabetyk24Orders(page.html);
      // A page that repeats the previous one: the shop has no more.
      if (orders.every((order) => read.containsKey(order.number))) break;
      for (final order in orders) {
        read.putIfAbsent(order.number, () => order);
      }
      if (orders.any((order) => numbers.contains(order.number) || !isRecentOrder(order))) break;
      path = nextOrdersPath(page.html, number: number);
    }
    return (orders: read.values.toList(), complete: true);
  }

  /// Adds the supplies the cabinet does not have yet; returns their names. The orders are good even when this fails.
  Future<IList<String>> _addMissing(List<Diabetyk24Order> orders, SharedPreferences prefs) async {
    final before = (prefs.getStringList(Diabetyk24Config.addedKey) ?? const <String>[]).toISet();
    try {
      final added = await ref
          .read(medicineRepositoryProvider.notifier)
          .addOrderedSupplies(
            (supplies, purchases) =>
                missingSupplies(orders: orders, supplies: supplies, purchases: purchases, added: before),
          );
      if (added.isNotEmpty) {
        await prefs.setStringList(Diabetyk24Config.addedKey, [...before, for (final supply in added) supply.key]);
      }
      return added.map((supply) => supply.name).toIList();
    } on Exception catch (e, stackTrace) {
      appLogger.warning("Diabetyk24: supplies could not be added", e, stackTrace);
      return const IListConst<String>([]);
    }
  }

  /// Hides order lines from the proposals (on this phone); [undismiss] brings them back.
  Future<void> dismiss(Iterable<String> refs) => _changeDismissed((dismissed) => dismissed.addAll(refs));

  Future<void> undismiss(Iterable<String> refs) => _changeDismissed((dismissed) => dismissed.removeAll(refs));

  Future<void> _changeDismissed(ISet<String> Function(ISet<String> dismissed) change) async {
    await future;
    final prefs = await SharedPreferences.getInstance();
    if (!ref.mounted) return;
    // As it is now: a check may have brought new orders meanwhile.
    final current = state.value ?? const Diabetyk24Status();
    final dismissed = change(current.dismissed);
    state = AsyncData(current.copyWith(dismissed: dismissed));
    await prefs.setStringList(Diabetyk24Config.dismissedKey, dismissed.toList());
  }
}
