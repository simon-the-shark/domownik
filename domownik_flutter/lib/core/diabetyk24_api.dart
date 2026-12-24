import "package:dio/dio.dart";

import "../config/diabetyk24_config.dart";

/// The stored Diabetyk24 session: the WebView's cookies and its user agent (requests look like that browser).
typedef Diabetyk24Session = ({String userAgent, Map<String, String> cookies});

/// The session ended (cookie expired, signed out on the website): the person signs in again in the WebView.
class Diabetyk24SignedOutException implements Exception {
  const Diabetyk24SignedOutException();

  @override
  String toString() => "Diabetyk24SignedOutException";
}

/// The shop did not answer as expected; [status] 0 means no answer (offline, connection refused).
class Diabetyk24Exception implements Exception {
  const Diabetyk24Exception(this.status, [this.message]);

  final int status;
  final String? message;

  @override
  String toString() => "Diabetyk24Exception($status): $message";
}

/// Reads the signed-in Diabetyk24 account pages. The shop is server-rendered (Sylius) with no API, so this returns
/// HTML; parsing lives in the medicine feature. Every call returns the session with the cookies the shop rotated.
class Diabetyk24Api {
  Diabetyk24Api({Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: Diabetyk24Config.baseUrl,
              connectTimeout: Diabetyk24Config.requestTimeout,
              receiveTimeout: Diabetyk24Config.requestTimeout,
            ),
          );

  final Dio _dio;

  /// A page of the order history; [path] is its address on the shop's site, the newest orders without one.
  Future<({String html, Diabetyk24Session session})> ordersPage(
    Diabetyk24Session session, {
    String path = Diabetyk24Config.ordersPath,
  }) => _page(path, session);

  Future<({String html, Diabetyk24Session session})> _page(String path, Diabetyk24Session session) async {
    final Response<String> response;
    try {
      response = await _dio.get<String>(
        path,
        options: Options(
          responseType: ResponseType.plain,
          followRedirects: false,
          validateStatus: (status) => status != null && status < 500,
          headers: {
            "User-Agent": session.userAgent,
            "Accept": "text/html",
            "Accept-Language": "pl-PL,pl;q=0.9",
            if (session.cookies.isNotEmpty) "Cookie": cookieHeader(session.cookies),
          },
        ),
      );
    } on DioException catch (e) {
      throw Diabetyk24Exception(e.response?.statusCode ?? 0, e.message);
    }
    final status = response.statusCode ?? 0;
    final cookies = mergeSetCookies(session.cookies, response.headers["set-cookie"] ?? const []);
    final html = response.data ?? "";
    // Signed out: a redirect to the sign-in page, or an account page without the "Wyloguj się" link. Other errors (too
    // many requests, a page that moved) say nothing about the session, though their pages lack the link, too.
    if (status == 401 || status == 403 || (status >= 300 && status < 400)) throw const Diabetyk24SignedOutException();
    if (status != 200) throw Diabetyk24Exception(status, response.statusMessage);
    if (!html.contains(_signedInMarker)) throw const Diabetyk24SignedOutException();
    return (html: html, session: (userAgent: session.userAgent, cookies: cookies));
  }

  static const _signedInMarker = 'href="/logout"';
}

/// `name=value; name2=value2`.
String cookieHeader(Map<String, String> cookies) =>
    cookies.entries.map((cookie) => "${cookie.key}=${cookie.value}").join("; ");

/// Applies `Set-Cookie` headers: new values replace old ones, an expired or emptied cookie is removed.
Map<String, String> mergeSetCookies(Map<String, String> cookies, List<String> setCookies) {
  final merged = {...cookies};
  for (final header in setCookies) {
    final parts = header.split(";");
    final pair = parts.first;
    final eq = pair.indexOf("=");
    if (eq <= 0) continue;
    final name = pair.substring(0, eq).trim();
    final value = pair.substring(eq + 1).trim();
    final attributes = parts.skip(1).map((part) => part.trim().toLowerCase());
    final expired = attributes.any((attribute) => attribute == "max-age=0" || attribute.startsWith("max-age=-"));
    if (value.isEmpty || value == "deleted" || expired) {
      merged.remove(name);
    } else {
      merged[name] = value;
    }
  }
  return merged;
}
