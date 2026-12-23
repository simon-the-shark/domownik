import "dart:convert";

import "package:crypto/crypto.dart";
import "package:domownik/config/browser_sign_in_config.dart";
import "package:domownik/utils/browser_sign_in_request.dart";
import "package:flutter_test/flutter_test.dart";

void main() {
  final request = BrowserSignInRequest(clientId: "web-client");

  test("the page asks for a code that only this app can use", () {
    final query = request.url.queryParameters;
    expect(request.url.host, "accounts.google.com");
    expect(query["client_id"], "web-client");
    expect(query["redirect_uri"], BrowserSignInConfig.redirectUri);
    expect(query["code_challenge_method"], "S256");
    final digest = sha256.convert(ascii.encode(request.codeVerifier)).bytes;
    expect("${query["code_challenge"]}=", base64UrlEncode(digest));
    expect(request.url.toString(), isNot(contains(request.codeVerifier)));
    expect(request.codeVerifier.length, inInclusiveRange(43, 128));
  });

  test("every sign-in has its own secrets", () {
    final other = BrowserSignInRequest(clientId: "web-client");
    expect(other.codeVerifier, isNot(request.codeVerifier));
    expect(other.state, isNot(request.state));
  });

  test("only Google's answer to this request counts", () {
    bool answers(String address) => request.isAnswer(Uri.parse(address));
    const path = BrowserSignInConfig.path;
    expect(answers("$path?state=${request.state}&code=1"), isTrue);
    expect(answers("$path?state=${request.state}&error=access_denied"), isTrue);
    expect(answers("$path?state=other&code=1"), isFalse);
    expect(answers("$path?code=1"), isFalse);
    expect(answers("$path?state=${request.state}"), isFalse);
    expect(answers("/favicon.ico?state=${request.state}&code=1"), isFalse);
  });
}
