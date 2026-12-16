import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:flutter_inappwebview/flutter_inappwebview.dart";

import "../config/diabetyk24_config.dart";
import "diabetyk24_api.dart";
import "logger.dart";

/// The Diabetyk24 website in a WebView, opened on the order history: signed out, the shop shows its sign-in form
/// (its reCAPTCHA needs a real browser) and comes back afterwards. On the first page that has the "Wyloguj się"
/// link, [onSignedIn] gets the WebView's cookies and user agent, once. Android and iOS only.
class Diabetyk24SignInView extends HookWidget {
  const Diabetyk24SignInView({required this.onSignedIn, super.key});

  final ValueChanged<Diabetyk24Session> onSignedIn;

  @override
  Widget build(BuildContext context) {
    final done = useRef(false);

    Future<void> loaded(InAppWebViewController controller, WebUri? url) async {
      if (done.value) return;
      final signedIn = await controller.evaluateJavascript(source: _signedInCheck);
      if (signedIn != true || done.value) return;
      final cookies = await CookieManager.instance().getCookies(
        url: WebUri(Diabetyk24Config.baseUrl),
        webViewController: controller,
      );
      if (cookies.isEmpty || done.value) return;
      done.value = true;
      final userAgent = await InAppWebViewController.getDefaultUserAgent();
      appLogger.info("Diabetyk24: signed in in the WebView");
      onSignedIn((userAgent: userAgent, cookies: {for (final cookie in cookies) cookie.name: "${cookie.value}"}));
    }

    return InAppWebView(
      initialUrlRequest: URLRequest(url: WebUri("${Diabetyk24Config.baseUrl}${Diabetyk24Config.ordersPath}")),
      initialSettings: InAppWebViewSettings(sharedCookiesEnabled: true),
      onLoadStop: loaded,
    );
  }
}

/// The same signal as `Diabetyk24Api`: only a signed-in page links to the sign-out.
const _signedInCheck = 'document.querySelector(\'a[href="/logout"]\') !== null';

/// Signs the WebView out too (the cookies it keeps would sign the next person in). The app has no other WebView,
/// so all of its cookies go.
Future<void> clearDiabetyk24WebCookies() async {
  await CookieManager.instance().deleteAllCookies();
}
