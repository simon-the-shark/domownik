import "dart:async";

import "package:flutter/foundation.dart";
import "package:flutter_inappwebview/flutter_inappwebview.dart";
import "package:google_sign_in/google_sign_in.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";

import "../config/env.dart";
import "../models/browser_page.dart";
import "../utils/browser_sign_in_request.dart";
import "logger.dart";
import "loopback_redirect_stub.dart" if (dart.library.io) "loopback_redirect_io.dart" as loopback;

part "browser_sign_in.g.dart";

/// Computers sign in with Google in the person's own browser: `google_sign_in` does not work on Windows, and on macOS
/// it needs a build signed with a developer certificate.
bool get signsInWithBrowser =>
    !kIsWeb &&
    switch (defaultTargetPlatform) {
      TargetPlatform.macOS || TargetPlatform.windows || TargetPlatform.linux => true,
      _ => false,
    };

/// What the server needs to finish the sign-in (`googleIdp.loginWithCode`). Useless without the server's secret.
typedef BrowserSignInCode = ({String code, String codeVerifier});

/// The browser part of the sign-in; overridden in tests.
@riverpod
BrowserSignIn browserSignIn(Ref ref) => BrowserSignIn();

/// Opens Google's sign-in page in the browser and waits for it to come back to the app (OAuth 2.0 for native apps,
/// RFC 8252: a loopback address and PKCE).
class BrowserSignIn {
  BrowserSignIn({Future<void> Function(Uri url)? open}) : _open = open ?? _openInBrowser;

  final Future<void> Function(Uri url) _open;
  Completer<void>? _stopped;

  /// Null when the person gave up ([cancel]). Throws a [GoogleSignInException] when Google refused or nobody came back.
  Future<BrowserSignInCode?> signIn({required BrowserPage page}) async {
    cancel();
    final stopped = _stopped = Completer<void>();
    final request = BrowserSignInRequest(clientId: Env.googleClientId);
    final Uri? answer;
    try {
      answer = await loopback.waitForRedirect(
        isAnswer: request.isAnswer,
        page: page,
        onListening: () => _open(request.url),
        stopped: stopped.future,
      );
    } on TimeoutException {
      throw const GoogleSignInException(code: GoogleSignInExceptionCode.canceled, description: "timeout");
    }
    if (answer == null) return null;
    final code = answer.queryParameters["code"];
    if (code == null || code.isEmpty) {
      final error = answer.queryParameters["error"];
      throw GoogleSignInException(
        code: error == "access_denied"
            ? GoogleSignInExceptionCode.canceled
            : GoogleSignInExceptionCode.providerConfigurationError,
        description: error,
      );
    }
    return (code: code, codeVerifier: request.codeVerifier);
  }

  /// Stops waiting for the browser.
  void cancel() {
    final stopped = _stopped;
    if (stopped != null && !stopped.isCompleted) stopped.complete();
  }

  static Future<void> _openInBrowser(Uri url) async {
    if (defaultTargetPlatform == TargetPlatform.linux) return loopback.openWithDesktop(url);
    // Not awaited: on Windows the plugin opens the page but never answers.
    unawaited(
      InAppBrowser.openWithSystemBrowser(url: WebUri.uri(url)).catchError(
        (Object error, StackTrace stackTrace) => appLogger.warning("Could not open the browser", error, stackTrace),
      ),
    );
  }
}
