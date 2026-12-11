import "dart:async";

import "package:flutter/foundation.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:google_sign_in/google_sign_in.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart";

import "../../../core/logger.dart";
import "../../../core/serverpod_client.dart";
import "../utils/sign_in_error_details.dart";
import "../utils/sign_in_not_finished.dart";

typedef GoogleSignInAction = ({bool busy, Object? error, Future<void> Function(String serverUrl) signIn});

/// Google sign-in against the server the person typed. A new address replaces the client first, so a fresh
/// [GoogleAuthController] is made for every attempt (an old one would log in to the previous server).
///
/// The server only needs Google's ID token (it carries the e-mail, name and picture), so on Android and iOS no
/// extra scopes are asked for. With scopes the controller runs a second, authorization step after the account
/// picker; on Android that step fails with `canceled: [16] Account reauth failed` when the OAuth client doesn't
/// match the app's signing key, and the controller drops it as if the person closed the dialog.
///
/// Errors from the account picker are caught from [GoogleSignIn.authenticationEvents]; a flow that still ends
/// signed out with no error reports [SignInNotFinishedException], so the screen never stays silent.
GoogleSignInAction useGoogleSignIn(WidgetRef ref) {
  final busy = useState(false);
  final error = useState<Object?>(null);
  final context = useContext();

  Future<void> signIn(String serverUrl) async {
    if (busy.value) return;
    busy.value = true;
    error.value = null;
    GoogleAuthController? controller;
    GoogleSignInException? googleError;
    final googleErrors = GoogleSignIn.instance.authenticationEvents.listen(
      null,
      onError: (Object e) {
        if (e is GoogleSignInException) googleError = e;
      },
    );
    try {
      await ref.read(serverUrlProvider.notifier).set(serverUrl);
      final client = ref.read(serverpodClientProvider);
      await initializeGoogleSignIn(client);
      controller = GoogleAuthController(client: client, scopes: kIsWeb ? GoogleAuthController.defaultScopes : const []);
      await _ready(controller);
      await controller.signIn();
      final failure =
          controller.error ?? googleError ?? (controller.isAuthenticated ? null : const SignInNotFinishedException());
      if (failure != null) appLogger.warning("Google sign-in failed: ${signInErrorDetails(failure)}");
      if (context.mounted) error.value = failure;
    } on Object catch (e, stackTrace) {
      appLogger.warning("Google sign-in failed", e, stackTrace);
      if (context.mounted) error.value = e;
    } finally {
      await googleErrors.cancel();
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
