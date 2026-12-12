import "dart:async";

import "package:serverpod/serverpod.dart";

import "../generated/protocol.dart";
import "bank_config.dart";
import "bank_service.dart";
import "enable_banking_api.dart";

/// `GET /bank/callback?state=…&code=…`: where the bank sends the person back after the consent. Finishes the
/// connection, reads the accounts once and shows a short page with the way back to the app.
class BankCallbackRoute extends Route {
  BankCallbackRoute(this._service);

  final BankService _service;

  @override
  Future<Result> handleCall(Session session, Request request) async {
    final query = request.url.queryParameters;
    final state = query["state"];
    final code = query["code"];
    if (state == null || code == null || query["error"] != null) {
      // The person cancelled at the bank, or the bank refused. The pending state expires by itself.
      return _page(BankPageTexts.cancelledTitle, BankPageTexts.cancelledBody);
    }
    try {
      final connection = await _service.finishConnection(session, state, code);
      try {
        await _service.sync(session, connection);
      } on BankApiException {
        // The settings show the error; the connection itself worked.
      }
      return _page(BankPageTexts.connectedTitle, BankPageTexts.connectedBody);
    } on BankApiException catch (error) {
      session.log("Bank: callback failed: $error", level: LogLevel.info);
      return _page(
        BankPageTexts.failedTitle,
        error.reason == BankError.authFailed ? BankPageTexts.expiredBody : BankPageTexts.failedBody,
      );
    }
  }

  Response _page(String title, String body) => Response.ok(
    body: Body.fromString(bankPage(title, body), mimeType: MimeType.html),
    headers: Headers.build((headers) {
      headers.cacheControl = CacheControlHeader(noStore: true);
      headers["Referrer-Policy"] = ["no-referrer"];
    }),
  );
}

/// The route for [config], mounted at `/bank/callback` (the redirect URL registered with Enable Banking).
BankCallbackRoute bankCallbackRoute(BankConfig config) => BankCallbackRoute(BankService(config));

/// Texts of the page the bank returns to (Polish, like the rest of the app's server texts).
abstract class BankPageTexts {
  static const connectedTitle = "Bank połączony";
  static const connectedBody =
      "Domownik pobierze płatności z tego konta i pokaże je w „Do przejrzenia”. Możesz wrócić do aplikacji.";
  static const cancelledTitle = "Nie połączono banku";
  static const cancelledBody = "Zgoda nie została udzielona. Spróbuj ponownie z ustawień Domownika.";
  static const failedTitle = "Nie udało się połączyć banku";
  static const failedBody = "Bank albo Enable Banking nie odpowiada. Spróbuj ponownie za chwilę z ustawień Domownika.";
  static const expiredBody = "Ten link wygasł albo został już użyty. Zacznij jeszcze raz z ustawień Domownika.";
  static const openApp = "Wróć do aplikacji";
  static const openWeb = "Otwórz w przeglądarce";
}

/// A minimal self-contained page (no scripts, no external resources).
String bankPage(String title, String body) =>
    """
<!DOCTYPE html>
<html lang="pl">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<meta name="robots" content="noindex">
<title>${_escape(title)} · Domownik</title>
<style>
body{font-family:system-ui,sans-serif;max-width:28rem;margin:4rem auto;padding:0 1.5rem;line-height:1.5}
a{display:block;margin-top:1rem}
</style>
</head>
<body>
<h1>${_escape(title)}</h1>
<p>${_escape(body)}</p>
<a href="domownik://app/more/settings">${BankPageTexts.openApp}</a>
<a href="/more/settings">${BankPageTexts.openWeb}</a>
</body>
</html>
""";

String _escape(String text) =>
    text.replaceAll("&", "&amp;").replaceAll("<", "&lt;").replaceAll(">", "&gt;").replaceAll('"', "&quot;");
