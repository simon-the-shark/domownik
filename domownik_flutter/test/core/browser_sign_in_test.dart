import "dart:convert";
import "dart:io";

import "package:domownik/config/browser_sign_in_config.dart";
import "package:domownik/core/browser_sign_in.dart";
import "package:flutter_test/flutter_test.dart";
import "package:google_sign_in/google_sign_in.dart";

const _page = (title: "Wróć <do> apki", message: "Gotowe");

/// What the browser does with [query], added to the address the sign-in page would send it back to.
Future<({int status, String body})> _visit(Uri page, Map<String, String> query) async {
  final client = HttpClient();
  try {
    final address = Uri.parse(page.queryParameters["redirect_uri"]!);
    final response = await (await client.getUrl(address.replace(queryParameters: query))).close();
    return (status: response.statusCode, body: await utf8.decodeStream(response));
  } finally {
    client.close(force: true);
  }
}

void main() {
  test("takes Google's code and shows the page to go back to the app", () async {
    ({int status, String body})? shown;
    final answer = await BrowserSignIn(
      open: (page) async => shown = await _visit(page, {"state": page.queryParameters["state"]!, "code": "abc"}),
    ).signIn(page: _page);
    expect(answer?.code, "abc");
    expect(shown?.status, HttpStatus.ok);
    expect(shown?.body, contains("Wróć &lt;do&gt; apki"));
  });

  test("an answer with someone else's state is ignored", () async {
    int? stray;
    final answer = await BrowserSignIn(
      open: (page) async {
        stray = (await _visit(page, {"state": "other", "code": "stolen"})).status;
        await _visit(page, {"state": page.queryParameters["state"]!, "code": "abc"});
      },
    ).signIn(page: _page);
    expect(stray, HttpStatus.notFound);
    expect(answer?.code, "abc");
  });

  test("a refusal in the browser is a cancelled sign-in", () async {
    final signIn = BrowserSignIn(
      open: (page) => _visit(page, {"state": page.queryParameters["state"]!, "error": "access_denied"}),
    ).signIn(page: _page);
    await expectLater(
      signIn,
      throwsA(isA<GoogleSignInException>().having((e) => e.code, "code", GoogleSignInExceptionCode.canceled)),
    );
  });

  test("giving up frees the address for the next try", () async {
    late final BrowserSignIn browser;
    browser = BrowserSignIn(open: (_) async => browser.cancel());
    expect(await browser.signIn(page: _page), isNull);
    final socket = await ServerSocket.bind(BrowserSignInConfig.host, BrowserSignInConfig.port);
    await socket.close();
  });
}
