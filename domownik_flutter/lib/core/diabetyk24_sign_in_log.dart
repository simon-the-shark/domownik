import "dart:convert";

import "package:flutter_inappwebview/flutter_inappwebview.dart";

import "../config/diabetyk24_config.dart";
import "logger.dart";

// What the sign-in WebView (`diabetyk24_sign_in_view.dart`) writes to the logs. The shop turns some sign-ins down
// without a word, so its log is the only way to tell why; it never holds a value of a cookie or a form field.

/// A page that did not load; one replaced by another load is not a failure.
void logLoadError(InAppWebViewController _, WebResourceRequest request, WebResourceError error) {
  if (error.type == WebResourceErrorType.CANCELLED) {
    appLogger.info("Diabetyk24 WebView: ${pageName(request.url)} cancelled, another load replaced it");
  } else if (request.isForMainFrame ?? true) {
    appLogger.warning("Diabetyk24 WebView: ${pageName(request.url)} failed: ${error.type} ${error.description}");
  }
}

/// A page the shop answered with an error status.
void logHttpError(InAppWebViewController _, WebResourceRequest request, WebResourceResponse response) {
  if (request.isForMainFrame ?? true) {
    appLogger.warning("Diabetyk24 WebView: ${pageName(request.url)} answered ${response.statusCode}");
  }
}

/// An error of the page's own scripts.
void logConsoleError(InAppWebViewController _, ConsoleMessage message) {
  if (message.messageLevel == ConsoleMessageLevel.ERROR) {
    appLogger.info("Diabetyk24 WebView console error: ${_short(message.message)}");
  }
}

/// A message from [formReportScript].
void logFormReport(List<dynamic> args) =>
    appLogger.info("Diabetyk24 WebView: sign-in form ${_short("${args.firstOrNull}")}");

/// Host and path only: the query may carry tokens, and the logs must stay free of personal data.
String pageName(WebUri? url) => url == null ? "?" : "${url.host}${url.path}";

/// Which cookies the shop has set (names only, never values): a sign-in that comes back to the form with a session
/// cookie points at the shop turning it down, one without points at the cookie being lost.
Future<void> logCookieNames(InAppWebViewController webView, WebUri? url) async {
  if (url == null || url.host.isEmpty) return;
  try {
    final cookies = await CookieManager.instance().getCookies(url: url, webViewController: webView);
    final names = (cookies.map((cookie) => cookie.name).toList()..sort()).join(", ");
    appLogger.info("Diabetyk24 WebView: ${pageName(url)} loaded, cookies: ${names.isEmpty ? "none" : names}");
  } on Exception catch (e, stackTrace) {
    appLogger.debug("Diabetyk24: reading cookie names failed", e, stackTrace);
  }
}

/// Logs what the shop says on its sign-in page after a rejected sign-in ("Nieprawidłowe dane…", "Zbyt wiele prób…")
/// and which reCAPTCHA the page loads: the form comes back empty, and the message alone is easy to miss.
Future<void> logShopMessages(InAppWebViewController webView, WebUri? url) async {
  if (url == null || !url.path.startsWith("/login")) return;
  try {
    final result = await webView.evaluateJavascript(source: _shopMessagesScript);
    if (result is! String) return;
    final page = jsonDecode(result) as Map<String, Object?>;
    final messages = "${page["messages"] ?? ""}";
    appLogger.info(
      "Diabetyk24 WebView: ${pageName(url)} says: ${messages.isEmpty ? "nothing" : _short(messages)}; "
      "reCAPTCHA: ${page["recaptcha"] ?? "?"}",
    );
  } on Exception catch (e, stackTrace) {
    appLogger.debug("Diabetyk24: reading the shop's messages failed", e, stackTrace);
  }
}

/// At most [Diabetyk24Config.logTextLength] characters, e-mail addresses masked: page text goes into the logs.
String _short(String text) {
  final masked = text.replaceAll(RegExp(r"\S+@\S+"), "<email>");
  return masked.length <= Diabetyk24Config.logTextLength
      ? masked
      : "${masked.substring(0, Diabetyk24Config.logTextLength)}…";
}

/// The name [formReportScript] calls the app under.
const formReportHandler = "diabetyk24Form";

/// Reports each submit of the sign-in form: the field names and whether each one is filled, never a value. Shows
/// whether the reCAPTCHA token and the CSRF token reach the shop. Also catches `form.submit()`, which reCAPTCHA
/// scripts call after setting the token and which fires no submit event.
const formReportScript =
    """
(() => {
  if (window.__diabetyk24FormReport) return;
  window.__diabetyk24FormReport = true;
  const report = (form, how) => {
    try {
      const action = ((form && form.getAttribute("action")) || "").split("?")[0];
      if (!/login/.test(action)) return;
      const fields = Array.from(form.elements).filter((e) => e.name).map((e) => {
        const filled = e.type === "checkbox" || e.type === "radio" ? e.checked : (e.value || "").length > 0;
        return e.name + (filled ? ": filled" : ": empty");
      });
      window.flutter_inappwebview.callHandler("$formReportHandler", how + " to " + action + " (" + fields.join(", ") + ")");
    } catch (_) {}
  };
  window.addEventListener("submit", (e) => report(e.target, e.defaultPrevented ? "submit held by the page" : "submit"));
  const submit = HTMLFormElement.prototype.submit;
  HTMLFormElement.prototype.submit = function () {
    report(this, "form.submit()");
    return submit.apply(this, arguments);
  };
})();
""";

/// The texts of the page's alerts and form errors, and the reCAPTCHA scripts (path only, `v3` when it renders with a
/// site key), as JSON.
const _shopMessagesScript = r"""
(() => {
  const texts = new Set();
  for (const el of document.querySelectorAll(
    '.alert, .invalid-feedback, .form-error, .text-danger, .error, [role="alert"], .toast, .flash, .notification'
  )) {
    const text = (el.innerText || "").replace(/\s+/g, " ").trim();
    if (text) texts.add(text);
  }
  const recaptcha = Array.from(document.scripts)
    .map((s) => s.src)
    .filter((src) => /recaptcha/.test(src))
    .map((src) => src.split("?")[0] + (/[?&]render=(?!explicit)/.test(src) ? " (v3)" : ""));
  return JSON.stringify({ messages: Array.from(texts).join(" | "), recaptcha: recaptcha.join(", ") || "none" });
})()
""";
