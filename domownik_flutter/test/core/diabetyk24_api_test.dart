import "dart:convert";
import "dart:typed_data";

import "package:dio/dio.dart";
import "package:domownik/core/diabetyk24_api.dart";
import "package:flutter_test/flutter_test.dart";

import "../features/medicine/utils/diabetyk24_fixtures.dart";

/// Answers every request with [status], [body] and [headers], and remembers the request.
class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.status, {this.body = "", this.headers = const {}});

  final int status;
  final String body;
  final Map<String, List<String>> headers;
  RequestOptions? last;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    last = options;
    return ResponseBody.fromString(
      body,
      status,
      headers: {
        ...headers,
        "content-type": ["text/html; charset=utf-8"],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

const Diabetyk24Session _session = (userAgent: "TestBrowser/1.0", cookies: {"PHPSESSID": "abc", "REMEMBERME": "r1"});

Diabetyk24Api _api(_FakeAdapter adapter) =>
    Diabetyk24Api(dio: Dio(BaseOptions(baseUrl: "https://diabetyk24.test"))..httpClientAdapter = adapter);

void main() {
  test("sends the session and returns the page with rotated cookies", () async {
    final adapter = _FakeAdapter(
      200,
      body: diabetyk24OrdersPage(),
      headers: {
        "set-cookie": ["PHPSESSID=def; path=/; HttpOnly", "REMEMBERME=deleted; Max-Age=0"],
      },
    );

    final page = await _api(adapter).ordersPage(_session);

    expect(adapter.last!.path, "/account/orders-history");
    expect(adapter.last!.headers["Cookie"], "PHPSESSID=abc; REMEMBERME=r1");
    expect(adapter.last!.headers["User-Agent"], "TestBrowser/1.0");
    expect(page.html, contains("1000000002"));
    expect(page.session.cookies, {"PHPSESSID": "def"});
  });

  test("reads a further page of the history", () async {
    final adapter = _FakeAdapter(200, body: diabetyk24OrdersPage());

    await _api(adapter).ordersPage(_session, path: "/account/orders-history?page=2");

    expect(adapter.last!.uri.toString(), "https://diabetyk24.test/account/orders-history?page=2");
  });

  test("a redirect or a page without the sign-out link means signed out", () async {
    final redirect = _FakeAdapter(
      302,
      headers: {
        "location": ["https://diabetyk24.pl/login"],
      },
    );
    await expectLater(_api(redirect).ordersPage(_session), throwsA(isA<Diabetyk24SignedOutException>()));

    final form = _FakeAdapter(200, body: diabetyk24OrdersPage(signedIn: false));
    await expectLater(_api(form).ordersPage(_session), throwsA(isA<Diabetyk24SignedOutException>()));
  });

  test("an error of the shop is not taken for signing out", () async {
    for (final status in [404, 429]) {
      await expectLater(
        _api(_FakeAdapter(status, body: "<h1>Błąd</h1>")).ordersPage(_session),
        throwsA(isA<Diabetyk24Exception>().having((e) => e.status, "status", status)),
      );
    }
  });

  test("no answer is a Diabetyk24Exception with status 0", () async {
    final dio = Dio(BaseOptions(baseUrl: "https://diabetyk24.test"))..httpClientAdapter = _ThrowingAdapter();
    await expectLater(
      Diabetyk24Api(dio: dio).ordersPage(_session),
      throwsA(isA<Diabetyk24Exception>().having((e) => e.status, "status", 0)),
    );
  });

  test("mergeSetCookies keeps, replaces and removes", () {
    expect(mergeSetCookies({"a": "1", "b": "2", "c": "3"}, ["b=20; Path=/", "c=; Path=/", "d=4", "broken"]), {
      "a": "1",
      "b": "20",
      "d": "4",
    });
    expect(utf8.encode(cookieHeader({"a": "1", "b": "2"})), utf8.encode("a=1; b=2"));
  });
}

class _ThrowingAdapter implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<Uint8List>? requestStream, Future<void>? cancelFuture) =>
      throw DioException.connectionError(requestOptions: options, reason: "offline");

  @override
  void close({bool force = false}) {}
}
