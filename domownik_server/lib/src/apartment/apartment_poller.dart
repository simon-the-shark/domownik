import "dart:async";

import "package:serverpod/serverpod.dart";

import "apartment_service.dart";

/// Every [interval]: renews the ToMojDom tokens before they expire (the portal's tokens live minutes to hours) and
/// syncs each household every [apartmentSyncInterval].
class ApartmentPoller {
  ApartmentPoller(this._pod, {this.interval = const Duration(minutes: 5)});

  final Serverpod _pod;
  final Duration interval;
  final _service = ApartmentService();
  Timer? _timer;
  var _running = false;

  void start() {
    _timer ??= Timer.periodic(interval, (_) => unawaited(pollOnce()));
    unawaited(pollOnce());
  }

  Future<void> pollOnce() async {
    if (_running) return;
    _running = true;
    Session? session;
    try {
      session = await _pod.createSession(enableLogging: false);
      await _service.tick(session);
    } on Exception catch (error, stackTrace) {
      session?.log("ToMojDom: pass failed", level: LogLevel.warning, exception: error, stackTrace: stackTrace);
    } finally {
      _running = false;
      await session?.close();
    }
  }
}
