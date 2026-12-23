import "dart:async";

import "package:serverpod/serverpod.dart";

/// Work the server repeats every [interval] while it runs. A pass that takes longer than that is not started twice, and
/// one that fails is logged and tried again next time.
abstract class Poller {
  Poller(this.pod, {required this.name, required this.interval});

  final Serverpod pod;

  /// How the log calls it.
  final String name;
  final Duration interval;
  Timer? _timer;
  var _running = false;

  /// Runs the first pass now and the next ones every [interval].
  void start() {
    _timer ??= Timer.periodic(interval, (_) => unawaited(_pollOnce()));
    unawaited(_pollOnce());
  }

  /// One pass.
  Future<void> poll(Session session);

  Future<void> _pollOnce() async {
    if (_running) return;
    _running = true;
    try {
      await runLogged(pod, name, poll);
    } finally {
      _running = false;
    }
  }
}

/// Runs [body] in a session of its own, outside any request; a failure is logged under [name].
Future<void> runLogged(Serverpod pod, String name, Future<void> Function(Session session) body) async {
  Session? session;
  try {
    session = await pod.createSession(enableLogging: false);
    await body(session);
  } on Object catch (error, stackTrace) {
    // Errors, too: nobody waits for this work, so one that got out would end up as the server's unhandled error.
    _log(session, name, error, stackTrace);
  } finally {
    await session?.close();
  }
}

/// Logs that [name] failed, for code that has no session.
Future<void> logFailure(Serverpod pod, String name, Object error, StackTrace stackTrace) =>
    runLogged(pod, name, (session) async => _log(session, name, error, stackTrace));

void _log(Session? session, String name, Object error, StackTrace stackTrace) =>
    session?.log("$name failed", level: LogLevel.warning, exception: error, stackTrace: stackTrace);
