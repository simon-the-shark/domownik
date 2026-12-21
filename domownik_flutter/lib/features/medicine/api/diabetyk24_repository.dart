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
import "../utils/diabetyk24_orders.dart";

part "diabetyk24_repository.g.dart";

/// Why the last check did not bring orders.
enum Diabetyk24Problem { signedOut, unreachable }

/// The Diabetyk24 connection on this phone: the orders from the last check and the lines the person skipped.
typedef Diabetyk24Status = ({
  bool connected,
  List<Diabetyk24Order> orders,
  DateTime? checkedAt,
  Diabetyk24Problem? problem,
  ISet<String> dismissed,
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
    final current = await future;
    if (!ref.mounted) return;
    state = AsyncData((
      connected: false,
      orders: const [],
      checkedAt: null,
      problem: null,
      dismissed: current.dismissed,
    ));
  }

  /// Reads the order history, at most once per [Diabetyk24Config.refreshInterval] unless [force]d (the shop
  /// allowed about one automatic check a day). Never throws: a failure shows as the status' `problem`.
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
    final checkedAt = current.checkedAt;
    if (!force && checkedAt != null && clock.now().difference(checkedAt) < Diabetyk24Config.refreshInterval) return;
    final store = ref.read(diabetyk24SessionStoreProvider);
    final session = await store.read();
    if (session == null) return;

    Diabetyk24Problem? problem;
    var orders = current.orders;
    var checked = current.checkedAt;
    try {
      final page = await ref.read(diabetyk24ApiProvider).ordersPage(session);
      await store.write(page.session);
      orders = parseDiabetyk24Orders(page.html);
      checked = clock.now();
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(Diabetyk24Config.ordersKey, jsonEncode(diabetyk24OrdersToJson(orders)));
      await prefs.setString(Diabetyk24Config.checkedAtKey, checked.toIso8601String());
      appLogger.info("Diabetyk24: read ${orders.length} orders");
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
    ));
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
    ));
  }
}
