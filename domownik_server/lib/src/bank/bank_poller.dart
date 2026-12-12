import "dart:async";

import "package:serverpod/serverpod.dart";

import "bank_service.dart";

/// Every [interval]: reads the households' bank accounts that are due (every [bankSyncInterval]).
class BankPoller {
  BankPoller(this._pod, this._service, {this.interval = const Duration(minutes: 30)});

  final Serverpod _pod;
  final BankService _service;
  final Duration interval;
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
      session?.log("Bank: pass failed", level: LogLevel.warning, exception: error, stackTrace: stackTrace);
    } finally {
      _running = false;
      await session?.close();
    }
  }
}
