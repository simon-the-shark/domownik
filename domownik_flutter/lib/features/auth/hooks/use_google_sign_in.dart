import "dart:async";

import "package:domownik_client/domownik_client.dart";
import "package:flutter/foundation.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:google_sign_in/google_sign_in.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart";

import "../../../config/browser_sign_in_config.dart";
import "../../../core/browser_sign_in.dart";
import "../../../core/logger.dart";
import "../../../core/serverpod_client.dart";
import "../../../i18n/strings.g.dart";
import "../utils/sign_in_error_details.dart";
import "../utils/sign_in_not_finished.dart";

/// `cancel` is there only while the app waits for the person to finish in the browser.
typedef GoogleSignInAction = ({
  bool busy,
  Object? error,
  Future<void> Function(String serverUrl) signIn,
  VoidCallback? cancel,
});

/// Google sign-in against the server the person typed. A new address replaces the client first, so every attempt
/// signs in with the current client.
///
/// On Android and iOS the steps run here, not in Serverpod's [GoogleAuthController]: that controller treats some
/// of Google's failures as if the person closed the dialog and ends signed out without an error. Here every step
/// throws its own error, which the screen shows: the account picker ([GoogleSignIn.authenticate]), the ID token,
/// the server's login and saving the session. The server only needs the ID token (it carries the e-mail, name and
/// picture), so no extra scopes are asked for. The web keeps the controller's OAuth2 redirect flow. Computers use the
/// person's browser ([BrowserSignIn]).
GoogleSignInAction useGoogleSignIn(WidgetRef ref) {
  final busy = useState(false);
  final error = useState<Object?>(null);
  final waiting = useState(false);
  final context = useContext();
  final browser = ref.watch(browserSignInProvider);
  useEffect(() => browser.cancel, [browser]);

  /// False when the person gave up.
  Future<bool> signInWithBrowser(Client client) async {
    final BrowserSignInCode? answer;
    waiting.value = true;
    try {
      final texts = t.auth.browser;
      answer = await browser.signIn(page: (title: texts.doneTitle, message: texts.doneMessage));
    } finally {
      if (context.mounted) waiting.value = false;
    }
    if (answer == null) return false;
    final session = await client.googleIdp.loginWithCode(
      code: answer.code,
      codeVerifier: answer.codeVerifier,
      redirectUri: BrowserSignInConfig.redirectUri,
    );
    await client.auth.updateSignedInUser(session);
    return true;
  }

  Future<void> signIn(String serverUrl) async {
    if (busy.value) return;
    busy.value = true;
    error.value = null;
    try {
      await ref.read(serverUrlProvider.notifier).set(serverUrl);
      final client = ref.read(serverpodClientProvider);
      await initializeGoogleSignIn(client);
      if (kIsWeb) {
        await _signInWeb(client);
      } else if (signsInWithBrowser) {
        if (!await signInWithBrowser(client)) return;
      } else {
        final account = await GoogleSignIn.instance.authenticate();
        final idToken = account.authentication.idToken;
        if (idToken == null) throw const SignInNotFinishedException(SignInStep.idToken);
        final session = await client.googleIdp.login(idToken: idToken, accessToken: null);
        await client.auth.updateSignedInUser(session);
      }
      if (!client.auth.isAuthenticated) throw const SignInNotFinishedException(SignInStep.session);
    } on Object catch (e, stackTrace) {
      appLogger.warning("Google sign-in failed: ${signInErrorDetails(e)}", e, stackTrace);
      if (context.mounted) error.value = e;
    } finally {
      if (context.mounted) busy.value = false;
    }
  }

  return (busy: busy.value, error: error.value, signIn: signIn, cancel: waiting.value ? browser.cancel : null);
}

/// The OAuth2 redirect flow of [GoogleAuthController], the only Google sign-in on the web.
Future<void> _signInWeb(ServerpodClientShared client) async {
  final controller = GoogleAuthController(client: client);
  try {
    await controller.signIn();
    if (controller.error case final failure?) Error.throwWithStackTrace(failure, StackTrace.current);
  } finally {
    controller.dispose();
  }
}
