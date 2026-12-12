import "dart:async";
import "dart:convert";
import "dart:io";

import "package:dart_jsonwebtoken/dart_jsonwebtoken.dart";

import "../generated/protocol.dart";
import "bank_config.dart";

// Enable Banking (enablebanking.com) is a licensed account information service provider: the person gives consent
// at their own bank (redirect, then approval in the bank's app), and the API returns read-only account data. It
// cannot move money. Every call carries a short-lived JWT signed with the application's private key.
// Docs: https://enablebanking.com/docs/api/reference/

const enableBankingApiBase = "https://api.enablebanking.com";

/// One HTTP response, as much of it as the client reads.
typedef BankHttpResponse = ({int status, String body});

/// Sends one request. Replaced by a fake in tests.
typedef BankTransport = Future<BankHttpResponse> Function(
  String method,
  Uri url,
  Map<String, String> headers,
  String? body,
);

class BankApiException implements Exception {
  const BankApiException(this.reason, [this.detail]);

  final BankError reason;

  /// Status and error code only: answers can hold personal data, so their text is never kept.
  final String? detail;

  @override
  String toString() => "BankApiException(${reason.name}${detail == null ? "" : ": $detail"})";
}

/// A bank as Enable Banking lists it.
typedef Aspsp = ({String name, String? logo, Duration? maxConsent});

/// An account of a new session.
typedef SessionAccount = ({String uid, String? iban, String? name, String? currency});

/// A new session: its id, accounts and when the consent ends.
typedef BankSession = ({String id, List<SessionAccount> accounts, DateTime? validUntil});

/// One transaction, as much as Domownik uses.
typedef BankTransactionData = ({
  String? reference,
  int amount,
  String currency,
  bool isDebit,
  bool booked,
  DateTime day,
  String? counterparty,
  String? counterpartyIban,
  String? description,
});

class EnableBankingApi {
  EnableBankingApi(this._config, {BankTransport? transport, DateTime Function()? now})
    : _send = transport ?? bankIoTransport,
      _now = now ?? (() => DateTime.now().toUtc());

  final BankConfig _config;
  final BankTransport _send;
  final DateTime Function() _now;

  /// Banks of [country] that take personal consents.
  Future<List<Aspsp>> aspsps({String country = "PL"}) async {
    final json = await _call("GET", "/aspsps", query: {"country": country, "psu_type": "personal"});
    final list = json is Map ? json["aspsps"] : null;
    if (list is! List) throw const BankApiException(BankError.unreachable, "aspsps response");
    return [
      for (final item in list.whereType<Map<String, Object?>>())
        if (item["name"] case final String name)
          (
            name: name,
            logo: item["logo"] is String ? item["logo"]! as String : null,
            maxConsent: item["maximum_consent_validity"] is int
                ? Duration(seconds: item["maximum_consent_validity"]! as int)
                : null,
          ),
    ];
  }

  /// Starts a consent at [aspspName]; returns the bank's page to send the person to.
  Future<Uri> startAuth({
    required String aspspName,
    required String state,
    required DateTime validUntil,
    String country = "PL",
  }) async {
    final json = await _call(
      "POST",
      "/auth",
      body: {
        "access": {"valid_until": validUntil.toUtc().toIso8601String()},
        "aspsp": {"name": aspspName, "country": country},
        "state": state,
        "redirect_url": _config.redirectUrl.toString(),
        "psu_type": "personal",
      },
    );
    final url = json is Map ? Uri.tryParse("${json["url"]}") : null;
    if (url == null || url.scheme != "https") throw const BankApiException(BankError.unreachable, "auth response");
    return url;
  }

  /// Exchanges the code the bank sent back for a session with the consented accounts.
  Future<BankSession> createSession(String code) async {
    final json = await _call("POST", "/sessions", body: {"code": code});
    if (json is! Map || json["session_id"] is! String) {
      throw const BankApiException(BankError.unreachable, "session response");
    }
    final access = json["access"];
    final validUntil = access is Map ? DateTime.tryParse("${access["valid_until"]}")?.toUtc() : null;
    final accounts = json["accounts"];
    return (
      id: json["session_id"]! as String,
      validUntil: validUntil,
      accounts: [
        if (accounts is List)
          for (final account in accounts.whereType<Map<String, Object?>>())
            if (account["uid"] case final String uid)
              (
                uid: uid,
                iban: _iban(account["account_id"]),
                name: account["name"] is String ? account["name"]! as String : null,
                currency: account["currency"] is String ? account["currency"]! as String : null,
              ),
      ],
    );
  }

  /// Transactions of [accountUid] from [from] on, every page.
  Future<List<BankTransactionData>> transactions(String accountUid, {required DateTime from}) async {
    final result = <BankTransactionData>[];
    String? continuation;
    // A bank that keeps answering with a continuation key would loop forever.
    for (var page = 0; page < 50; page++) {
      final json = await _call(
        "GET",
        "/accounts/${Uri.encodeComponent(accountUid)}/transactions",
        query: {"date_from": _day(from), "continuation_key": ?continuation},
      );
      if (json is! Map) throw const BankApiException(BankError.unreachable, "transactions response");
      final list = json["transactions"];
      if (list is List) result.addAll(list.whereType<Map<String, Object?>>().map(parseTransaction).nonNulls);
      continuation = json["continuation_key"] is String ? json["continuation_key"]! as String : null;
      if (continuation == null || continuation.isEmpty) break;
    }
    return result;
  }

  /// Ends the session (withdraws the consent) on Enable Banking's side.
  Future<void> deleteSession(String sessionId) => _call("DELETE", "/sessions/${Uri.encodeComponent(sessionId)}");

  /// The API token: RS256 with the application key, `kid` = application id, valid for an hour (at most a day).
  String token() {
    final now = _now();
    return JWT(
      {
        "iss": "enablebanking.com",
        "aud": "api.enablebanking.com",
        "iat": now.millisecondsSinceEpoch ~/ 1000,
        "exp": now.add(const Duration(hours: 1)).millisecondsSinceEpoch ~/ 1000,
      },
      header: {"kid": _config.applicationId},
    ).sign(RSAPrivateKey(_config.privateKeyPem), algorithm: JWTAlgorithm.RS256, noIssueAt: true);
  }

  Future<Object?> _call(String method, String path, {Map<String, String>? query, Object? body}) async {
    final url = Uri.parse("$enableBankingApiBase$path").replace(queryParameters: query);
    final response = await _send(method, url, {
      HttpHeaders.authorizationHeader: "Bearer ${token()}",
      HttpHeaders.acceptHeader: "application/json",
      if (body != null) HttpHeaders.contentTypeHeader: "application/json",
    }, body == null ? null : jsonEncode(body));
    if (response.status >= 200 && response.status < 300) {
      if (response.body.trim().isEmpty) return null;
      try {
        return jsonDecode(response.body);
      } on FormatException {
        throw BankApiException(BankError.unreachable, "$path: not JSON");
      }
    }
    final code = _errorCode(response.body);
    final detail = "$method ${url.path} ${response.status}${code == null ? "" : " $code"}";
    if (response.status == HttpStatus.unauthorized ||
        response.status == HttpStatus.forbidden ||
        (code != null && (code.contains("EXPIRED") || code.contains("SESSION") || code.contains("CONSENT")))) {
      throw BankApiException(BankError.consentExpired, detail);
    }
    throw BankApiException(BankError.unreachable, detail);
  }

  /// The machine-readable error code of an error answer (e.g. `EXPIRED_SESSION`), never its message.
  static String? _errorCode(String body) {
    try {
      final json = jsonDecode(body);
      if (json is Map && json["error"] is String) {
        final code = json["error"]! as String;
        return RegExp(r"^[A-Z0-9_]{1,64}$").hasMatch(code) ? code : null;
      }
    } on FormatException {
      // Not JSON.
    }
    return null;
  }

  static String _day(DateTime day) =>
      "${day.year.toString().padLeft(4, "0")}-${day.month.toString().padLeft(2, "0")}-${day.day.toString().padLeft(2, "0")}";
}

String? _iban(Object? accountId) {
  if (accountId is! Map) return null;
  final iban = accountId["iban"];
  if (iban is String && iban.trim().isNotEmpty) return normalizeIban(iban);
  final other = accountId["other"];
  if (other is Map && other["identification"] is String) return normalizeIban(other["identification"]! as String);
  return null;
}

/// Account number without spaces, upper case.
String normalizeIban(String raw) => raw.replaceAll(RegExp(r"\s"), "").toUpperCase();

/// One transaction of the API, or null when it has no amount or date.
BankTransactionData? parseTransaction(Map<String, Object?> json) {
  final money = json["transaction_amount"];
  if (money is! Map) return null;
  final amount = parseMinorUnits("${money["amount"]}");
  final currency = money["currency"];
  if (amount == null || currency is! String) return null;
  final day = [
    json["booking_date"],
    json["value_date"],
    json["transaction_date"],
  ].whereType<String>().map(_parseDay).nonNulls.firstOrNull;
  if (day == null) return null;
  // A negative amount is an outgoing payment for banks that leave the indicator out.
  final isDebit = switch (json["credit_debit_indicator"]) {
    "DBIT" => true,
    "CRDT" => false,
    _ => amount < 0,
  };
  final party = isDebit ? json["creditor"] : json["debtor"];
  final partyAccount = isDebit ? json["creditor_account"] : json["debtor_account"];
  final remittance = json["remittance_information"];
  final description = [
    if (remittance is List) ...remittance.whereType<String>(),
    if (remittance is String) remittance,
  ].map((line) => line.trim()).where((line) => line.isNotEmpty).join(" ");
  final reference = [json["entry_reference"], json["transaction_id"]].whereType<String>().where((s) => s.isNotEmpty);
  return (
    reference: reference.firstOrNull,
    amount: amount.abs(),
    currency: currency.toUpperCase(),
    isDebit: isDebit,
    booked: json["status"] == null || json["status"] == "BOOK",
    day: day,
    counterparty: party is Map && party["name"] is String && (party["name"]! as String).trim().isNotEmpty
        ? (party["name"]! as String).trim()
        : null,
    counterpartyIban: _iban(partyAccount),
    description: description.isEmpty ? null : description,
  );
}

/// "123.45" → 12345, "-0.5" → -50, "1000" → 100000. Decimal strings only (never through a double); null otherwise.
int? parseMinorUnits(String raw) {
  final match = RegExp(r"^\s*([+-]?)(\d+)(?:[.,](\d{1,2}))?\s*$").firstMatch(raw);
  if (match == null) return null;
  final whole = int.parse(match.group(2)!);
  final fraction = int.parse((match.group(3) ?? "0").padRight(2, "0"));
  final value = whole * 100 + fraction;
  return match.group(1) == "-" ? -value : value;
}

DateTime? _parseDay(String raw) {
  final match = RegExp(r"^(\d{4})-(\d{2})-(\d{2})").firstMatch(raw);
  if (match == null) return null;
  return DateTime.utc(int.parse(match.group(1)!), int.parse(match.group(2)!), int.parse(match.group(3)!));
}

Future<BankHttpResponse> bankIoTransport(String method, Uri url, Map<String, String> headers, String? body) async {
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 20);
  try {
    final request = await client.openUrl(method, url).timeout(const Duration(seconds: 20));
    request.followRedirects = false;
    headers.forEach(request.headers.set);
    if (body != null) request.add(utf8.encode(body));
    final response = await request.close().timeout(const Duration(seconds: 60));
    final text = await response
        .transform(const Utf8Decoder(allowMalformed: true))
        .join()
        .timeout(const Duration(seconds: 60));
    return (status: response.statusCode, body: text);
  } on SocketException catch (error) {
    throw BankApiException(BankError.unreachable, error.message);
  } on TimeoutException {
    throw const BankApiException(BankError.unreachable, "timeout");
  } on HttpException catch (error) {
    throw BankApiException(BankError.unreachable, error.message);
  } on TlsException catch (error) {
    throw BankApiException(BankError.unreachable, error.message);
  } finally {
    client.close(force: true);
  }
}
