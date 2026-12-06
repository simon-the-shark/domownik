import "package:google_sign_in/google_sign_in.dart";

import "../config/env.dart";
import "google_calendar_api.dart";

/// The Google account whose calendar this phone syncs. `GoogleSignIn` itself is initialized once by Serverpod's
/// Google sign-in in `app/bootstrap.dart`; without client ids in `.env` the calendar sync is unavailable.
abstract class GoogleAccount {
  static GoogleSignInAccount? _account;

  static bool get available => Env.googleClientId.isNotEmpty;

  static GoogleSignInAuthorizationClient get _client =>
      _account?.authorizationClient ?? GoogleSignIn.instance.authorizationClient;

  /// Asks the person to pick an account and allow calendar access. Returns the account's e-mail when the platform
  /// tells it (not on web).
  static Future<String?> connect() async {
    final signIn = GoogleSignIn.instance;
    if (signIn.supportsAuthenticate()) {
      _account = await signIn.authenticate(scopeHint: const [GoogleCalendarApi.scope]);
    }
    await _client.authorizeScopes(const [GoogleCalendarApi.scope]);
    return _account?.email;
  }

  /// An access token for the calendar without asking the person; [refresh] drops the cached one first.
  static Future<String> accessToken({bool refresh = false}) async {
    _account ??= await GoogleSignIn.instance.attemptLightweightAuthentication();
    var authorization = await _client.authorizationForScopes(const [GoogleCalendarApi.scope]);
    if (authorization != null && refresh) {
      await _client.clearAuthorizationToken(accessToken: authorization.accessToken);
      authorization = await _client.authorizationForScopes(const [GoogleCalendarApi.scope]);
    }
    if (authorization == null) throw const GoogleCalendarException(401);
    return authorization.accessToken;
  }

  static Future<void> disconnect() async {
    _account = null;
    await GoogleSignIn.instance.signOut();
  }
}
