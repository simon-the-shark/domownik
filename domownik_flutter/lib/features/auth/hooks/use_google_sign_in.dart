import "dart:async";

import "package:flutter_hooks/flutter_hooks.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart";

import "../../../core/logger.dart";
import "../../../core/serverpod_client.dart";

typedef GoogleSignInAction = ({bool busy, Object? error, Future<void> Function(String serverUrl) signIn});

/// Google sign-in against the server the person typed. A new address replaces the client first, so a fresh
/// [GoogleAuthController] is made for every attempt (an old one would log in to the previous server).
GoogleSignInAction useGoogleSignIn(WidgetRef ref) {
  final busy = useState(false);
  final error = useState<Object?>(null);
  final context = useContext();

  Future<void> signIn(String serverUrl) async {
    if (busy.value) return;
    busy.value = true;
    error.value = null;
    GoogleAuthController? controller;
    try {
      await ref.read(serverUrlProvider.notifier).set(serverUrl);
      final client = ref.read(serverpodClientProvider);
      await initializeGoogleSignIn(client);
      controller = GoogleAuthController(client: client);
      await _ready(controller);
      await controller.signIn();
      if (context.mounted) error.value = controller.error;
    } on Object catch (e, stackTrace) {
      appLogger.warning("Google sign-in failed", e, stackTrace);
      if (context.mounted) error.value = e;
    } finally {
      controller?.dispose();
      if (context.mounted) busy.value = false;
    }
  }

  return (busy: busy.value, error: error.value, signIn: signIn);
}

/// Waits until the controller listens to Google's sign-in events, or failed to set up.
Future<void> _ready(GoogleAuthController controller) async {
  if (controller.state != GoogleAuthState.initializing) return;
  final done = Completer<void>();
  void listener() {
    if (controller.state != GoogleAuthState.initializing && !done.isCompleted) done.complete();
  }

  controller.addListener(listener);
  try {
    await done.future;
  } finally {
    controller.removeListener(listener);
  }
}
