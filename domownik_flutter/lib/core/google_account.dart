import "package:clock/clock.dart";
import "package:google_sign_in/google_sign_in.dart";

import "../config/env.dart";
import "../config/google_calendar_config.dart";
import "browser_sign_in.dart";
import "google_calendar_api.dart";
import "logger.dart";

/// The Google account whose calendar this phone syncs. `GoogleSignIn` itself is initialized once by Serverpod's
/// Google sign-in in `app/bootstrap.dart`; without client ids in `.env` the calendar sync is unavailable. So it is on
/// computers, which sign in through the browser and get no access to the calendar: a phone syncs it for them.
abstract class GoogleAccount {
  static GoogleSignInAccount? _account;

  /// The last access token Google gave, kept until shortly before it expires. Asking Google again without the
  /// account (after a restart, when the silent sign-in finds nobody) can come back empty even though access was
  /// granted a moment ago.
  static ({String token, DateTime expiresAt})? _cached;

  static bool get available => Env.googleClientId.isNotEmpty && !signsInWithBrowser;

  static GoogleSignInAuthorizationClient get _client =>
      _account?.authorizationClient ?? GoogleSignIn.instance.authorizationClient;

  /// Asks the person to pick an account and allow calendar access. Returns the account's e-mail when the platform
  /// tells it (not on web).
  static Future<String?> connect() async {
    final signIn = GoogleSignIn.instance;
    if (signIn.supportsAuthenticate()) {
      _account = await signIn.authenticate(scopeHint: const [GoogleCalendarApi.scope]);
    }
    final authorization = await _client.authorizeScopes(const [GoogleCalendarApi.scope]);
    _remember(authorization.accessToken);
    return _account?.email;
  }

  /// An access token for the calendar without asking the person; [refresh] drops the cached one first.
  static Future<String> accessToken({bool refresh = false}) async {
    final cached = _cached;
    if (refresh) {
      _cached = null;
    } else if (cached != null && clock.now().isBefore(cached.expiresAt)) {
      return cached.token;
    }
    _account ??= await _restoreAccount();
    var authorization = await _client.authorizationForScopes(const [GoogleCalendarApi.scope]);
    if (authorization != null && refresh) {
      await _client.clearAuthorizationToken(accessToken: authorization.accessToken);
      authorization = await _client.authorizationForScopes(const [GoogleCalendarApi.scope]);
    }
    if (authorization == null) throw const GoogleCalendarException(401, "No calendar authorization without a prompt");
    _remember(authorization.accessToken);
    return authorization.accessToken;
  }

  /// The account signed in earlier, without any prompt. A failure here is not fatal: the authorization below
  /// still works without an account on some platforms.
  static Future<GoogleSignInAccount?> _restoreAccount() async {
    try {
      return await GoogleSignIn.instance.attemptLightweightAuthentication();
    } on GoogleSignInException catch (error, stackTrace) {
      appLogger.warning("Silent Google sign-in failed", error, stackTrace);
      return null;
    }
  }

  static void _remember(String token) =>
      _cached = (token: token, expiresAt: clock.now().add(GoogleCalendarConfig.accessTokenLifetime));

  static Future<void> disconnect() async {
    _account = null;
    _cached = null;
    if (available) await GoogleSignIn.instance.signOut();
  }
}
