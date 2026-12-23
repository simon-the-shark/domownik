/// Google sign-in through the browser on computers (core/browser_sign_in.dart).
abstract class BrowserSignInConfig {
  /// Where Google sends the browser back to: the app itself, listening on this computer only. The exact address is
  /// registered on the web client in Google Cloud (docs/release.md, section 1), so a change here needs one there.
  static const host = "127.0.0.1";
  static const port = 47836;
  static const path = "/googlesignin";
  static const redirectUri = "http://$host:$port$path";

  static final authorizationEndpoint = Uri.https("accounts.google.com", "/o/oauth2/v2/auth");
  static const scopes = ["openid", "email", "profile"];

  /// How long the app waits for the person to finish in the browser.
  static const timeout = Duration(minutes: 5);

  /// Random bytes in the PKCE verifier and in the state.
  static const verifierBytes = 32;
  static const stateBytes = 16;
}
