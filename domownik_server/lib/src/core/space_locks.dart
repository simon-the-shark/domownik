import "dart:async";

import "package:serverpod/serverpod.dart";

/// Runs work on one household one at a time, other households' alongside.
///
/// Outside services end the old token when they issue a new one, so everything that uses or renews a household's
/// token goes through one of these and reads the token inside: two calls renewing it at once would leave the
/// household with the ended one.
class SpaceLocks {
  final _locks = <String, Future<void>>{};

  /// Runs [body] when nothing else holds the lock of household [space].
  Future<T> run<T>(UuidValue space, Future<T> Function() body) async {
    final key = space.uuid;
    final previous = _locks[key];
    final done = Completer<void>();
    final mine = done.future;
    _locks[key] = mine;
    try {
      if (previous != null) await previous;
      return await body();
    } finally {
      done.complete();
      if (identical(_locks[key], mine)) unawaited(_locks.remove(key));
    }
  }
}
