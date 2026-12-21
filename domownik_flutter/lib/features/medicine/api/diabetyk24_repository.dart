import "dart:async";
import "dart:convert";

import "package:clock/clock.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";
import "package:shared_preferences/shared_preferences.dart";

import "../../../config/diabetyk24_config.dart";
import "../../../core/diabetyk24_api.dart";
import "../../../core/diabetyk24_session_store.dart";
import "../../../core/diabetyk24_sign_in_view.dart";
import "../../../core/logger.dart";
import "../models/diabetyk24_order.dart";
import "../utils/diabetyk24_history.dart";
import "../utils/diabetyk24_orders.dart";
import "medicine_repository.dart";

part "diabetyk24_repository.g.dart";

/// Why the last check did not bring orders.
enum Diabetyk24Problem { signedOut, unreachable }

/// The Diabetyk24 connection on this phone: the orders of the last year, the lines the person skipped and the names of
/// the supplies the last check added to the cabinet.
typedef Diabetyk24Status = ({
  bool connected,
  List<Diabetyk24Order> orders,
  DateTime? checkedAt,
  Diabetyk24Problem? problem,
  ISet<String> dismissed,
  IList<String> added,
});

@Riverpod(keepAlive: true)
Diabetyk24Api diabetyk24Api(Ref ref) => Diabetyk24Api();

@Riverpod(keepAlive: true)
Diabetyk24SessionStore diabetyk24SessionStore(Ref ref) => const Diabetyk24SessionStore();

/// The Diabetyk24 order import. It works per phone: the session lives in this phone's secure storage and the
/// shop answers only phones (it refuses cloud servers). Imported purchases are ordinary synced rows.
@Riverpod(keepAlive: true)
class Diabetyk24 extends _$Diabetyk24 {
  Future<void>? _running;

  @override
  Future<Diabetyk24Status> build() async {
    final session = await ref.read(diabetyk24SessionStoreProvider).read();
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(Diabetyk24Config.ordersKey);
    final checkedAt = prefs.getString(Diabetyk24Config.checkedAtKey);
    return (
      connected: session != null,
      orders: raw == null ? const <Diabetyk24Order>[] : diabetyk24OrdersFromJson(jsonDecode(raw)),
      checkedAt: checkedAt == null ? null : DateTime.tryParse(checkedAt),
      problem: null,
      dismissed: (prefs.getStringList(Diabetyk24Config.dismissedKey) ?? const <String>[]).toISet(),
      added: const IListConst<String>([]),
    );
  }

  /// Stores the session from the WebView and checks the orders right away.
  Future<void> connect(Diabetyk24Session session) async {
    await ref.read(diabetyk24SessionStoreProvider).write(session);
    final current = await future;
    if (!ref.mounted) return;
    state = AsyncData((
      connected: true,
      orders: current.orders,
      checkedAt: current.checkedAt,
      problem: null,
      dismissed: current.dismissed,
      added: current.added,
    ));
    await refresh(force: true);
  }

  /// Forgets the session, the WebView's cookies and the cached orders. Recorded purchases stay.
  Future<void> disconnect() async {
    await ref.read(diabetyk24SessionStoreProvider).clear();
    await clearDiabetyk24WebCookies();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(Diabetyk24Config.ordersKey);
    await prefs.remove(Diabetyk24Config.checkedAtKey);
    await prefs.remove(Diabetyk24Config.historyReadKey);
    final current = await future;
    if (!ref.mounted) return;
    state = AsyncData((
      connected: false,
      orders: const [],
      checkedAt: null,
      problem: null,
      dismissed: current.dismissed,
      added: const IListConst<String>([]),
    ));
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
    var orders = current.orders;
    var checked = current.checkedAt;
    var added = const IList<String>.empty();
    try {
      final read = await _readOrders(session, known: historyRead ?? false ? orders : const []);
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
    if (!ref.mounted) return;
    state = AsyncData((
      connected: true,
      orders: orders,
      checkedAt: checked,
      problem: problem,
      dismissed: current.dismissed,
      added: added,
    ));
  }

  /// Reads the order history page by page until an order among [known], one older than a year or the last page.
  /// `complete` is false when a further page failed: until the year is read, the next check goes back again.
  Future<({List<Diabetyk24Order> orders, bool complete})> _readOrders(
    Diabetyk24Session session, {
    required List<Diabetyk24Order> known,
  }) async {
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

  /// Hides order lines from the proposals for good (on this phone).
  Future<void> dismiss(Iterable<String> refs) async {
    final current = await future;
    final dismissed = current.dismissed.addAll(refs);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(Diabetyk24Config.dismissedKey, dismissed.toList());
    if (!ref.mounted) return;
    state = AsyncData((
      connected: current.connected,
      orders: current.orders,
      checkedAt: current.checkedAt,
      problem: current.problem,
      dismissed: dismissed,
      added: current.added,
    ));
  }
}
