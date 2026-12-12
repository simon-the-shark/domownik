import "dart:convert";
import "dart:io";

import "package:domownik_server/src/bank/bank_config.dart";
import "package:domownik_server/src/bank/enable_banking_api.dart";

/// A throwaway RSA key for signing test tokens, made with openssl (no key is kept in the repository).
Future<String> testPrivateKey() async {
  final result = await Process.run("openssl", ["genpkey", "-algorithm", "RSA", "-pkeyopt", "rsa_keygen_bits:2048"]);
  if (result.exitCode != 0) throw StateError("openssl is needed for the bank tests: ${result.stderr}");
  return result.stdout as String;
}

BankConfig testBankConfig(String key, {Set<String> spaces = const {}}) => BankConfig(
  applicationId: "test-app",
  privateKeyPem: key,
  redirectUrl: Uri.parse("https://domownik.test/bank/callback"),
  spaceIds: {for (final space in spaces) space.toLowerCase()},
);

/// A scripted Enable Banking: answers by method and path, records every call.
class FakeEnableBanking {
  final calls = <({String method, Uri url, Map<String, String> headers, Object? body})>[];

  /// Transactions per account uid.
  final transactions = <String, List<Map<String, Object?>>>{};
  var accounts = <Map<String, Object?>>[
    {
      "uid": "acc-1",
      "account_id": {"iban": "PL61 1090 1014 0000 0712 1981 2874"},
      "name": "Konto osobiste",
      "currency": "PLN",
    },
  ];
  var sessionStatus = 200;
  var transactionsStatus = 200;

  Future<BankHttpResponse> send(String method, Uri url, Map<String, String> headers, String? body) async {
    calls.add((method: method, url: url, headers: headers, body: body == null ? null : jsonDecode(body)));
    final path = url.path;
    return switch ((method, path)) {
      ("GET", "/aspsps") => _ok({
        "aspsps": [
          {
            "name": "mBank",
            "country": "PL",
            "logo": "https://enablebanking.com/brands/PL/mBank/",
            "maximum_consent_validity": 15552000,
          },
          {"name": "PKO BP", "country": "PL", "maximum_consent_validity": 7776000},
        ],
      }),
      ("POST", "/auth") => _ok({
        "url": "https://tilisy.enablebanking.com/welcome?sessionid=abc",
        "authorization_id": "a1",
      }),
      ("POST", "/sessions") when sessionStatus == 200 => _ok({
        "session_id": "session-1",
        "accounts": accounts,
        "access": {"valid_until": "2027-06-09T12:00:00.000000+00:00"},
      }),
      ("POST", "/sessions") => (
        status: sessionStatus,
        body: jsonEncode({"error": "WRONG_AUTHORIZATION_CODE", "message": "x"}),
      ),
      ("DELETE", _) => _ok({}),
      ("GET", _) when path.startsWith("/accounts/") && transactionsStatus != 200 => (
        status: transactionsStatus,
        body: jsonEncode({"error": "EXPIRED_SESSION", "message": "Jan Kowalski"}),
      ),
      ("GET", _) when path.startsWith("/accounts/") => _ok({
        "transactions": transactions[Uri.decodeComponent(path.split("/")[2])] ?? [],
        "continuation_key": null,
      }),
      _ => (status: 404, body: "{}"),
    };
  }

  static BankHttpResponse _ok(Object body) => (status: 200, body: jsonEncode(body));
}

/// One transaction as Enable Banking returns it.
Map<String, Object?> bankTx({
  required String reference,
  required String amount,
  String day = "2026-12-05",
  String indicator = "DBIT",
  String status = "BOOK",
  String? creditor = "BIEDRONKA 1234 WROCLAW",
  String? creditorIban,
  List<String> remittance = const ["Platnosc karta"],
  String currency = "PLN",
}) => {
  "entry_reference": reference,
  "transaction_amount": {"currency": currency, "amount": amount},
  "credit_debit_indicator": indicator,
  "status": status,
  "booking_date": day,
  "value_date": day,
  "creditor": ?(creditor == null ? null : {"name": creditor}),
  "creditor_account": ?(creditorIban == null ? null : {"iban": creditorIban}),
  "remittance_information": remittance,
};
