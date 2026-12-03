import "package:riverpod_annotation/riverpod_annotation.dart";
import "package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart";

import "../core/serverpod_client.dart";

part "auth_provider.g.dart";

/// Current sign-in state; `null` when signed out. An anonymous account counts as signed in.
@Riverpod(keepAlive: true)
class Auth extends _$Auth {
  @override
  AuthSuccess? build() {
    final manager = ref.watch(serverpodClientProvider).auth;
    void listener() => state = manager.authInfo;
    manager.authInfoListenable.addListener(listener);
    ref.onDispose(() => manager.authInfoListenable.removeListener(listener));
    return manager.authInfo;
  }

  Future<void> signOut() async {
    await ref.read(serverpodClientProvider).auth.signOutDevice();
  }
}
