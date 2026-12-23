import "dart:convert";
import "dart:math";

import "package:crypto/crypto.dart";

import "../config/browser_sign_in_config.dart";

/// One Google sign-in in the browser: the page to open and the secrets that tie Google's answer to it.
class BrowserSignInRequest {
  BrowserSignInRequest({required this.clientId, Random? random})
    : codeVerifier = _token(random ?? Random.secure(), BrowserSignInConfig.verifierBytes),
      state = _token(random ?? Random.secure(), BrowserSignInConfig.stateBytes);

  final String clientId;

  /// PKCE: only the app that opened the page can use the code Google gives back.
  final String codeVerifier;

  /// Comes back with the answer, so an address opened by another page is not taken for it.
  final String state;

  Uri get url => BrowserSignInConfig.authorizationEndpoint.replace(
    queryParameters: {
      "client_id": clientId,
      "redirect_uri": BrowserSignInConfig.redirectUri,
      "response_type": "code",
      "scope": BrowserSignInConfig.scopes.join(" "),
      "code_challenge": _unpadded(sha256.convert(ascii.encode(codeVerifier)).bytes),
      "code_challenge_method": "S256",
      "state": state,
      "prompt": "select_account",
    },
  );

  /// Whether [address] is Google's answer to this request (a code or an error), not anything else that reached the
  /// local address.
  bool isAnswer(Uri address) {
    final query = address.queryParameters;
    return address.path == BrowserSignInConfig.path &&
        query["state"] == state &&
        (query.containsKey("code") || query.containsKey("error"));
  }

  static String _token(Random random, int bytes) => _unpadded(List.generate(bytes, (_) => random.nextInt(256)));

  static String _unpadded(List<int> bytes) => base64UrlEncode(bytes).replaceAll("=", "");
}
