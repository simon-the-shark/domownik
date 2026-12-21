import "dart:async";
import "dart:convert";
import "dart:io";

import "../generated/protocol.dart";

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

class TomojdomApiException implements Exception {
  const TomojdomApiException(this.reason, [this.detail]);

  final ApartmentError reason;
  final String? detail;

  @override
  String toString() => "TomojdomApiException(${reason.name}${detail == null ? "" : ": $detail"})";
}

/// A token issued by ToMojDom, with the cookies of its session. Never log [raw] or [cookies].
class TomojdomToken {
  TomojdomToken(this.raw, {required DateTime issuedAt, Map<String, String> cookies = const {}})
    : claims = _payload(raw),
      cookies = {...cookies} {
    // The web app counts the lifetime from the `ttl` claim (minutes) when it stores the token; `exp`, when there is
    // one, is the server's own limit.
    final ttl = int.tryParse("${claims["ttl"]}");
    final byTtl = ttl == null ? null : issuedAt.add(Duration(minutes: ttl));
    final exp = claims["exp"];
    final byExp = exp is num ? DateTime.fromMillisecondsSinceEpoch(exp.toInt() * 1000, isUtc: true) : null;
    expiresAt =
        [?byTtl, ?byExp].fold<DateTime?>(null, (a, b) => a == null || b.isBefore(a) ? b : a) ??
        issuedAt.add(const Duration(minutes: 15));
  }

  final String raw;
  final Map<String, Object?> claims;
  late final DateTime expiresAt;

  /// A token that is only good for swapping for a real one (`isTmp` in the web app's jwt.js): it has no session
  /// fingerprint yet, or its `limit` claim is 0. The web app renews such a token at once instead of near its end.
  bool get isTemporary {
    final fingerprint = claims["fingerprint"];
    return fingerprint == null || "$fingerprint".isEmpty || "${claims["limit"]}" == "0";
  }

  /// The session's cookies (name → value), sent with every call and updated by every answer. The web app sends
  /// them too (`withCredentials`); the server matches the token's fingerprint against one.
  final Map<String, String> cookies;

  /// [cookies] as a Cookie header, also how they are stored with the account.
  String get cookieHeader => cookieHeaderOf(cookies);

  /// The cookies of a stored [cookieHeader].
  static Map<String, String> parseCookies(String? header) => {
    for (final part in (header ?? "").split(";"))
      if (part.indexOf("=") case final i when i > 0) part.substring(0, i).trim(): part.substring(i + 1).trim(),
  };

  /// The manager's server, e.g. https://taurus.tomojdom.pl.
  Uri get apiBase {
    final url = claims["url"];
    final base = url is String ? Uri.tryParse(url) : null;
    // The token carries its server; only ToMojDom's own hosts are accepted, so it is never sent anywhere else.
    if (base == null || base.scheme != "https" || !isTomojdomHost(base.host)) {
      throw const TomojdomApiException(ApartmentError.unreachable, "token server");
    }
    return base;
  }

  static Map<String, Object?> _payload(String jwt) {
    final parts = jwt.split(".");
    if (parts.length != 3) throw const TomojdomApiException(ApartmentError.unreachable, "not a JWT");
    try {
      final json = jsonDecode(utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))));
      if (json is Map<String, Object?>) return json;
    } on FormatException {
      // Falls through to the error below.
    }
    throw const TomojdomApiException(ApartmentError.unreachable, "JWT payload");
  }
}

/// Cookies (name → value) as a Cookie header.
String cookieHeaderOf(Map<String, String> cookies) =>
    [for (final MapEntry(:key, :value) in cookies.entries) "$key=$value"].join("; ");

/// Hosts of ToMojDom and its e-adm twin.
bool isTomojdomHost(String host) => RegExp(r"^([a-z0-9-]+\.)*(tomojdom|e-adm)\.pl$").hasMatch(host);

class TomojdomApi {
  TomojdomApi({TomojdomTransport? transport, DateTime Function()? now})
    : _send = transport ?? tomojdomIoTransport,
      _now = now ?? (() => DateTime.now().toUtc());

  final TomojdomTransport _send;
  final DateTime Function() _now;
  var _seq = 0;

  /// Signs in with the ToMojDom user number and password; the password is used once and never kept.
  Future<TomojdomToken> login(int userNumber, String password) async {
    final cookies = <String, String>{};
    final json = await _post(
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
      _post(token.apiBase.resolve("/app/api/$method"), body, token, cookies: token.cookies);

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
  Future<Object?> _post(Uri url, Object? body, TomojdomToken? token, {required Map<String, String> cookies}) async {
    final response = await _send(url, {
      HttpHeaders.contentTypeHeader: "application/json",
      HttpHeaders.acceptHeader: "application/json",
      if (token != null) HttpHeaders.authorizationHeader: "Bearer ${token.raw}",
      if (token != null) "Test": "0",
      if (cookies.isNotEmpty) HttpHeaders.cookieHeader: cookieHeaderOf(cookies),
      "x-weles-seq": "${++_seq}",
    }, jsonEncode(body));
    // An empty value is a cookie the server deleted (see [tomojdomIoTransport]); a browser stops sending it.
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
      if (token == null && response.status < 500) throw const TomojdomApiException(ApartmentError.signInFailed);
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

// --- The tree format of the web app (WlsCore/data.js) ----------------------------------------------------------------
//
// Most responses are a list of nodes; a node is [key, field1, field2, …, [children]]. The first letter of the key
// tells the kind (WmsOsoby: "o…" person, "w…" community).

class DataNode {
  DataNode._(this.key, this.d, this.children);

  factory DataNode.parse(Object? raw) {
    if (raw is! List || raw.length < 2) throw const TomojdomApiException(ApartmentError.unreachable, "node");
    final children = raw.last;
    return DataNode._(
      "${raw.first}",
      raw.sublist(1, raw.length - 1),
      children is List ? [for (final child in children) DataNode.parse(child)] : const [],
    );
  }

  static List<DataNode> list(Object? json) {
    if (json == null) return const [];
    if (json is! List) throw const TomojdomApiException(ApartmentError.unreachable, "node list");
    return [for (final node in json) DataNode.parse(node)];
  }

  final String key;
  final List<Object?> d;
  final List<DataNode> children;

  Object? operator [](int i) => i < d.length ? d[i] : null;
  String? text(int i) => switch (this[i]) {
    final String value when value.trim().isNotEmpty => value.trim(),
    _ => null,
  };
  int? integer(int i) => switch (this[i]) {
    final int value => value,
    final num value => value.toInt(),
    final String value => int.tryParse(value),
    _ => null,
  };

  /// Złoty amount → grosze.
  int grosze(int i) => toGrosze(this[i]);
}

/// A złoty amount (number) → grosze.
int toGrosze(Object? value) => value is num ? (value * 100).round() : 0;

/// A ToMojDom date or date-time ("2026-12-15", "2026-12-15T18:00:00"), in Polish local time as written. The
/// placeholder year 1000 (the web app's MinDt) is the "opening balance" date and comes back as null.
({int year, int month, int day, int hour, int minute})? parseLocal(Object? value) {
  if (value is! String) return null;
  final match = RegExp(r"^(\d{4})(?:-(\d{1,2}))?(?:-(\d{1,2}))?(?:[T ](\d{1,2}):(\d{2}))?").firstMatch(value.trim());
  if (match == null) return null;
  final year = int.parse(match[1]!);
  if (year <= 1000 || year >= 3000) return null;
  return (
    year: year,
    month: int.parse(match[2] ?? "1"),
    day: int.parse(match[3] ?? "1"),
    hour: int.parse(match[4] ?? "0"),
    minute: int.parse(match[5] ?? "0"),
  );
}

/// A day as the app stores days: midnight UTC of that date.
DateTime? parseDay(Object? value) => switch (parseLocal(value)) {
  final d? => DateTime.utc(d.year, d.month, d.day),
  null => null,
};

/// A moment written in Polish time (Europe/Warsaw), in UTC.
DateTime? parseWarsawTime(Object? value) => switch (parseLocal(value)) {
  final d? => warsawToUtc(d.year, d.month, d.day, d.hour, d.minute),
  null => null,
};

/// Polish local time → UTC: CET (UTC+1), CEST (UTC+2) from the last Sunday of March 2:00 to the last Sunday of
/// October 3:00.
DateTime warsawToUtc(int year, int month, int day, int hour, int minute) {
  DateTime lastSunday(int month) {
    final last = DateTime.utc(year, month + 1, 0);
    return DateTime.utc(year, month, last.day - last.weekday % 7);
  }

  final local = DateTime.utc(year, month, day, hour, minute);
  final summerFrom = lastSunday(3).add(const Duration(hours: 2));
  final summerTo = lastSunday(10).add(const Duration(hours: 3));
  final summer = !local.isBefore(summerFrom) && local.isBefore(summerTo);
  return local.subtract(Duration(hours: summer ? 2 : 1));
}

// --- What the client reads (field positions from the web app's panels) ----------------------------------------------

typedef TomojdomCommunity = ({int id, String name, int? currentYear, int? firstYear});

typedef TomojdomPerson = ({String name, List<TomojdomCommunity> communities});

/// WmsOsoby: the person ([?, name, user number, …]) with their communities ([WId, name, current year, first year,
/// flags, member of the community]).
TomojdomPerson parsePerson(List<DataNode> root) {
  final person = root.firstOrNull;
  if (person == null) return (name: "", communities: const []);
  return (
    name: person.text(1) ?? "",
    communities: [
      for (final community in person.children)
        if (community.integer(0) case final id?)
          (
            id: id,
            name: community.text(1) ?? "$id",
            currentYear: community.integer(2),
            firstYear: community.integer(3),
          ),
    ],
  );
}

typedef TomojdomDue = ({int amount, DateTime? dueOn});

typedef TomojdomAccountBalance = ({
  String key,
  String? bankAccount,
  int balance,
  int upcoming,
  DateTime? lastPaymentOn,
  List<String> titles,
  DateTime? lastStatementOn,
  List<TomojdomDue> dues,
});

/// Rozliczenia: a total node ([today, upcoming, can pay online]) with one node per settlement account ([IBAN, id,
/// today, upcoming, last payment, titles, last statement]), each with its coming dues ([amount, date]).
List<TomojdomAccountBalance> parseBalances(List<DataNode> root) => [
  for (final total in root)
    for (final account in total.children)
      (
        key: "${account[1] ?? account.key}",
        bankAccount: account.text(0)?.replaceAll(RegExp(r"\s"), ""),
        balance: account.grosze(2),
        upcoming: account.grosze(3),
        lastPaymentOn: parseDay(account[4]),
        titles: [for (final title in account[5] is List ? account[5]! as List : const []) ?"$title".trim().nullIfEmpty],
        lastStatementOn: parseDay(account[6]),
        dues: [for (final due in account.children) (amount: due.grosze(0), dueOn: parseDay(due[1]))],
      ),
];

typedef TomojdomCurrentCharge = ({DateTime? validFrom, List<({String name, int amount})> parts});

/// ObciazeniaBiezace: one node per charge notice ([valid from, id]) with its parts ([?, name, amount]).
List<TomojdomCurrentCharge> parseCurrentCharges(List<DataNode> root) => [
  for (final notice in root)
    (
      validFrom: parseDay(notice[0]),
      parts: [for (final part in notice.children) (name: part.text(1) ?? "", amount: part.grosze(2))],
    ),
];

typedef TomojdomLedgerLine = ({String title, int amount, String? note});

typedef TomojdomLedgerMonth = ({
  /// Null for the opening balance.
  DateTime? month,
  int opening,
  List<TomojdomLedgerLine> charges,
  List<({DateTime? from, DateTime? to, int amount})> interest,
  List<({DateTime? on, int amount})> payments,
  int other,
  List<({String title, int balance})> settlements,
});

/// RozliczeniaSzczegolowe: one node per month ([month, charges, interest, payments, other, settlements, opening]).
/// Charges [?, name, amount (+ charge / - refund), …, note]; interest [?, from, to (exclusive), amount]; payments
/// [day, amount (+ payment / - refund)]; settlements [?, name, ?, ?, result (+ overpaid / - underpaid)].
List<TomojdomLedgerMonth> parseLedger(List<DataNode> root) {
  List<List<Object?>> rows(DataNode node, int i) => [
    for (final row in node[i] is List ? node[i]! as List : const [])
      if (row is List) row,
  ];
  Object? at(List<Object?> row, int i) => i < row.length ? row[i] : null;
  return [
    for (final month in root)
      (
        month: parseDay(month[0]),
        opening: month.grosze(6),
        charges: [
          for (final row in rows(month, 1))
            (
              title: "${at(row, 1) ?? ""}".trim(),
              amount: toGrosze(at(row, 2)),
              note: "${at(row, 5) ?? ""}".trim().nullIfEmpty,
            ),
        ],
        interest: [
          for (final row in rows(month, 2))
            (from: parseDay(at(row, 1)), to: parseDay(at(row, 2)), amount: toGrosze(at(row, 3))),
        ],
        payments: [for (final row in rows(month, 3)) (on: parseDay(at(row, 0)), amount: toGrosze(at(row, 1)))],
        other: month.grosze(4),
        settlements: [
          for (final row in rows(month, 5)) (title: "${at(row, 1) ?? ""}".trim(), balance: toGrosze(at(row, 4))),
        ],
      ),
  ];
}

typedef TomojdomMeeting = ({String key, String title, DateTime? startsAt, String? place, String? link});

/// ZebraniaNadchodzace: [?, title, date-time, place, meeting link, materials link].
List<TomojdomMeeting> parseMeetings(List<DataNode> root) => [
  for (final meeting in root)
    (
      key: meeting.key,
      title: meeting.text(1) ?? "",
      startsAt: parseWarsawTime(meeting[2]),
      place: meeting.text(3),
      link: meeting.text(4) ?? meeting.text(5),
    ),
];

typedef TomojdomResolution = ({String key, String title});

/// UchwalyDostepne: [?, title, …].
List<TomojdomResolution> parseResolutions(List<DataNode> root) => [
  for (final resolution in root) (key: resolution.key, title: resolution.text(1) ?? ""),
];

typedef TomojdomAnnouncement = ({String key, String title, String? body, DateTime? on, String? link});

/// FirmaKomunikaty: plain JSON [?, manager name, description, website, logo, posts [date, title, body, link]].
List<TomojdomAnnouncement> parseAnnouncements(Object? json) {
  if (json is! List || json.length < 6 || json[5] is! List) return const [];
  return [
    for (final post in json[5] as List)
      if (post is List && post.length > 1)
        (
          key: "${post[0]}|${post[1]}",
          title: "${post[1]}".trim(),
          body: post.length > 2 ? "${post[2] ?? ""}".trim().nullIfEmpty : null,
          on: parseDay(post[0]),
          link: post.length > 3 ? "${post[3] ?? ""}".trim().nullIfEmpty : null,
        ),
  ];
}

extension on String {
  String? get nullIfEmpty => isEmpty ? null : this;
}

/// The real transport: dart:io POST, no redirect following, 20 s timeouts. A cookie the answer deletes (expired or
/// `Max-Age=0`) comes back with an empty value.
Future<TomojdomResponse> tomojdomIoTransport(Uri url, Map<String, String> headers, String body) async {
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 20);
  try {
    final request = await client.postUrl(url).timeout(const Duration(seconds: 20));
    request.followRedirects = false;
    headers.forEach(request.headers.set);
    request.add(utf8.encode(body));
    final response = await request.close().timeout(const Duration(seconds: 30));
    final text = await response
        .transform(const Utf8Decoder(allowMalformed: true))
        .join()
        .timeout(const Duration(seconds: 30));
    final now = DateTime.now();
    bool deleted(Cookie c) => (c.maxAge != null && c.maxAge! <= 0) || (c.expires?.isBefore(now) ?? false);
    return (
      status: response.statusCode,
      body: text,
      cookies: {for (final c in response.cookies) c.name: deleted(c) ? "" : c.value},
    );
  } on SocketException catch (error) {
    throw TomojdomApiException(ApartmentError.unreachable, error.message);
  } on TimeoutException {
    throw const TomojdomApiException(ApartmentError.unreachable, "timeout");
  } on HttpException catch (error) {
    throw TomojdomApiException(ApartmentError.unreachable, error.message);
  } on TlsException catch (error) {
    throw TomojdomApiException(ApartmentError.unreachable, error.message);
  } finally {
    client.close(force: true);
  }
}
