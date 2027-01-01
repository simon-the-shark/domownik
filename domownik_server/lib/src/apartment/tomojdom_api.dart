import "dart:convert";
import "dart:io";

import "../core/http_sender.dart";
import "../generated/protocol.dart";
import "tomojdom_data.dart";
import "tomojdom_token.dart";
import "tomojdom_tree.dart";

// ToMojDom (tomojdom.pl, the residents' portal of the Weles3 property management system) has no public API. This
// client speaks the one its web app uses, read from the app's public scripts (tomojdom.pl/jsnew/es/): a password
// login on the main server returns a JWT; the token names the manager's server (claim `url`) and every call is a
// POST there with the token as a bearer and the cookies the login set (the token's `fingerprint` is checked against
// one of them, so without them every call is a 401). It can stop working whenever Weles changes the portal; callers treat every
// failure as "ToMojDom unavailable" and the household's own data keeps working without it.

/// Where the web app signs in before it knows the manager's server.
const tomojdomLoginBase = "https://main.tomojdom.pl";

/// One HTTP response, as much of it as the client reads: `cookies` are those it set (name → value).
typedef TomojdomResponse = ({int status, String body, Map<String, String> cookies});

/// Sends one POST. Replaced by a fake in tests.
typedef TomojdomTransport = Future<TomojdomResponse> Function(Uri url, Map<String, String> headers, String body);

class TomojdomApi {
  TomojdomApi({TomojdomTransport? transport, DateTime Function()? now})
    : _send = transport ?? _post,
      _now = now ?? (() => DateTime.now().toUtc());

  final TomojdomTransport _send;
  final DateTime Function() _now;
  var _seq = 0;

  /// Signs in with the ToMojDom user number and password; the password is used once and never kept.
  Future<TomojdomToken> login(int userNumber, String password) async {
    final cookies = <String, String>{};
    final json = await _call(
      Uri.parse("$tomojdomLoginBase/login/OsLogInPass"),
      {"User": userNumber, "Pass": password},
      null,
      cookies: cookies,
    );
    // [?, manager server, token, password change required, password hint]
    if (json is! List || json.length < 3 || json[2] is! String) {
      throw const TomojdomApiException(ApartmentError.unreachable, "login response");
    }
    if (json.length > 3 && json[3] == true) throw const TomojdomApiException(ApartmentError.passwordChangeRequired);
    return TomojdomToken(json[2] as String, issuedAt: _now(), cookies: cookies);
  }

  /// A new token for [token], before it expires.
  Future<TomojdomToken> refresh(TomojdomToken token) async {
    final json = await call(token, "Token");
    if (json is! String) throw const TomojdomApiException(ApartmentError.sessionExpired, "refresh");
    return TomojdomToken(json, issuedAt: _now(), cookies: token.cookies);
  }

  /// Ends the token on ToMojDom's side.
  Future<void> logout(TomojdomToken token) => call(token, "LogOut");

  /// One method of the residents' API. Most take the community id (WId) as the whole body.
  Future<Object?> call(TomojdomToken token, String method, [Object? body]) =>
      _call(token.apiBase.resolve("/app/api/$method"), body, token, cookies: token.cookies);

  Future<TomojdomPerson> person(TomojdomToken token) async => parsePerson(DataNode.list(await call(token, "WmsOsoby")));

  Future<List<TomojdomAccountBalance>> balances(TomojdomToken token, int communityId) async =>
      parseBalances(DataNode.list(await call(token, "Rozliczenia", communityId)));

  Future<List<TomojdomCurrentCharge>> currentCharges(TomojdomToken token, int communityId) async =>
      parseCurrentCharges(DataNode.list(await call(token, "ObciazeniaBiezace", communityId)));

  Future<List<TomojdomLedgerMonth>> ledger(TomojdomToken token, int communityId, int year) async =>
      parseLedger(DataNode.list(await call(token, "RozliczeniaSzczegolowe", {"WId": communityId, "Rok": year})));

  Future<List<TomojdomMeeting>> meetings(TomojdomToken token, int communityId) async =>
      parseMeetings(DataNode.list(await call(token, "ZebraniaNadchodzace", communityId)));

  Future<List<TomojdomResolution>> resolutions(TomojdomToken token, int communityId) async =>
      parseResolutions(DataNode.list(await call(token, "UchwalyDostepne", communityId)));

  Future<List<TomojdomAnnouncement>> announcements(TomojdomToken token, int communityId) async =>
      parseAnnouncements(await call(token, "FirmaKomunikaty", communityId));

  /// One POST. [cookies] are sent and updated with what the answer sets, as a browser would.
  Future<Object?> _call(Uri url, Object? body, TomojdomToken? token, {required Map<String, String> cookies}) async {
    final response = await _send(url, {
      HttpHeaders.contentTypeHeader: "application/json",
      HttpHeaders.acceptHeader: "application/json",
      if (token != null) HttpHeaders.authorizationHeader: "Bearer ${token.raw}",
      if (token != null) "Test": "0",
      if (cookies.isNotEmpty) HttpHeaders.cookieHeader: cookieHeaderOf(cookies),
      "x-weles-seq": "${++_seq}",
    }, jsonEncode(body));
    // An empty value is a cookie the server deleted (see [setCookies]); a browser stops sending it.
    for (final MapEntry(:key, :value) in response.cookies.entries) {
      if (value.isEmpty) {
        cookies.remove(key);
      } else {
        cookies[key] = value;
      }
    }
    if (response.status == HttpStatus.unauthorized) {
      throw TomojdomApiException(
        token == null ? ApartmentError.signInFailed : ApartmentError.sessionExpired,
        token == null ? null : "${url.path} 401",
      );
    }
    if (response.status == HttpStatus.forbidden) {
      throw TomojdomApiException(token == null ? ApartmentError.signInFailed : ApartmentError.sessionExpired, "403");
    }
    if (response.status < 200 || response.status >= 300) {
      // A rejected login comes back as an error with a JSON message ({error, key, info}). Its text may hold personal
      // data, so only the status is kept.
      // Too many requests say nothing about the password.
      final refused = response.status < 500 && response.status != HttpStatus.tooManyRequests;
      if (token == null && refused) throw const TomojdomApiException(ApartmentError.signInFailed);
      throw TomojdomApiException(ApartmentError.unreachable, "${url.path} ${response.status}");
    }
    if (response.body.isEmpty) return null;
    try {
      return jsonDecode(response.body);
    } on FormatException {
      throw TomojdomApiException(ApartmentError.unreachable, "${url.path}: not JSON");
    }
  }
}

/// The real transport.
Future<TomojdomResponse> _post(Uri url, Map<String, String> headers, String body) async {
  final HttpAnswer answer;
  try {
    answer = await sendHttp("POST", url, headers: headers, body: body);
  } on HttpUnreachable catch (error) {
    throw TomojdomApiException(ApartmentError.unreachable, error.message);
  }
  return (
    status: answer.status,
    body: answer.body,
    cookies: setCookies(answer.headers[HttpHeaders.setCookieHeader] ?? const [], DateTime.now()),
  );
}

/// The cookies (name → value) an answer sets in its `Set-Cookie` [headers]. One it deletes (expired or `Max-Age=0`)
/// comes back with an empty value; one that can't be read is left out.
Map<String, String> setCookies(List<String> headers, DateTime now) {
  final cookies = <String, String>{};
  for (final header in headers) {
    final Cookie cookie;
    try {
      cookie = Cookie.fromSetCookieValue(header);
    } on Exception {
      continue;
    }
    final maxAge = cookie.maxAge;
    final deleted = (maxAge != null && maxAge <= 0) || (cookie.expires?.isBefore(now) ?? false);
    cookies[cookie.name] = deleted ? "" : cookie.value;
  }
  return cookies;
}
