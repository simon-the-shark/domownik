import "dart:convert";

import "../generated/protocol.dart";

/// ToMojDom did not do what it was asked. [detail] never holds personal data: it may be logged.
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
