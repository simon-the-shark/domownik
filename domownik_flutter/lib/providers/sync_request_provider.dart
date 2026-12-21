import "package:riverpod_annotation/riverpod_annotation.dart";

part "sync_request_provider.g.dart";

/// Asks the background sync (`sync_session_provider.dart`) for a fresh round now, e.g. after joining a household: a
/// new connection announces the new space at once, without a second sync session running next to the first.
@Riverpod(keepAlive: true)
class SyncRequests extends _$SyncRequests {
  @override
  int build() => 0;

  void syncNow() => state++;
}
