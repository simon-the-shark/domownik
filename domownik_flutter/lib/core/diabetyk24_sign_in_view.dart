import "dart:async";

import "package:flutter/foundation.dart";
import "package:flutter/gestures.dart";
import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:flutter_inappwebview/flutter_inappwebview.dart";

import "../config/diabetyk24_config.dart";
import "../theme/theme_context.dart";
import "../utils/browser_user_agent.dart";
import "diabetyk24_api.dart";
import "logger.dart";

/// The Diabetyk24 website in a WebView, opened on the order history: signed out, the shop shows its sign-in form
/// (its reCAPTCHA needs a real browser) and comes back afterwards. On the first page that has the "Wyloguj się"
/// link, [onSignedIn] gets the WebView's cookies and user agent, once. Android and iOS only.
///
/// The shop navigates with Turbo, so after signing in there may be no page load at all: the check also runs on
/// history changes and every [Diabetyk24Config.signInCheckInterval]. Pages the shop opens in a new window load here.
///
/// The WebView introduces itself as the phone's browser (see [browserUserAgent]): with the WebView's own user agent a
/// correct sign-in came back to an empty form, and reCAPTCHA scores embedded WebViews as more likely bots. The stored
/// session keeps that user agent, so the app's later requests look like the same browser.
class Diabetyk24SignInView extends HookWidget {
  const Diabetyk24SignInView({required this.onSignedIn, super.key});

  final ValueChanged<Diabetyk24Session> onSignedIn;

  @override
  Widget build(BuildContext context) {
    final done = useRef(false);
    final checking = useRef(false);
    final controller = useRef<InAppWebViewController?>(null);
    final progress = useState<double?>(0);
    final userAgentFuture = useMemoized(_browserUserAgent);
    final userAgent = useFuture(userAgentFuture).data;

    Future<void> check() async {
      final webView = controller.value;
      if (done.value || checking.value || webView == null) return;
      checking.value = true;
      try {
        final signedIn = await webView.evaluateJavascript(source: _signedInCheck);
        if (signedIn != true || done.value) return;
        final page = await webView.getUrl();
        final cookies = {
          for (final url in {if (page != null && page.host.isNotEmpty) page.origin, Diabetyk24Config.baseUrl})
            for (final cookie in await CookieManager.instance().getCookies(
              url: WebUri(url),
              webViewController: webView,
            ))
              cookie.name: "${cookie.value}",
        };
        final userAgent = await userAgentFuture;
        if (cookies.isEmpty || done.value) return;
        done.value = true;
        appLogger.info("Diabetyk24: signed in in the WebView");
        onSignedIn((userAgent: userAgent, cookies: cookies));
      } on Exception catch (e, stackTrace) {
        // The page is being replaced; the next event or tick checks again.
        appLogger.debug("Diabetyk24: sign-in check failed", e, stackTrace);
      } finally {
        checking.value = false;
      }
    }

    useEffect(() {
      final timer = Timer.periodic(Diabetyk24Config.signInCheckInterval, (_) => unawaited(check()));
      return timer.cancel;
    }, const []);

    final loading = progress.value;
    return Stack(
      children: [
        if (userAgent != null)
          InAppWebView(
            initialUrlRequest: URLRequest(url: WebUri("${Diabetyk24Config.baseUrl}${Diabetyk24Config.ordersPath}")),
            initialSettings: InAppWebViewSettings(
              userAgent: userAgent,
              sharedCookiesEnabled: true,
              javaScriptCanOpenWindowsAutomatically: true,
              // Android: no `X-Requested-With: <app id>` header, which tells sites they're in an app's WebView.
              requestedWithHeaderOriginAllowList: const {},
            ),
            // The WebView gets every drag itself, so the shop's page always scrolls.
            gestureRecognizers: const {Factory<OneSequenceGestureRecognizer>(EagerGestureRecognizer.new)},
            onWebViewCreated: (webView) => controller.value = webView,
            onLoadStart: (_, url) => appLogger.info("Diabetyk24 WebView: loading ${_pageName(url)}"),
            onLoadStop: (webView, url) {
              unawaited(_logCookieNames(webView, url));
              unawaited(check());
            },
            onUpdateVisitedHistory: (_, url, isReload) {
              appLogger.info("Diabetyk24 WebView: at ${_pageName(url)}");
              unawaited(check());
            },
            onTitleChanged: (_, title) => unawaited(check()),
            onProgressChanged: (_, percent) => progress.value = percent >= 100 ? null : percent / 100,
            // A page the shop opens in a new window: iOS loads it in this WebView by itself (loading it here too
            // navigated twice), and without `supportMultipleWindows` Android never asks.
            onCreateWindow: (_, action) async {
              appLogger.info("Diabetyk24 WebView: new window ${_pageName(action.request.url)}");
              return false;
            },
            onReceivedError: (_, request, error) {
              if (request.isForMainFrame ?? true) {
                appLogger.warning(
                  "Diabetyk24 WebView: ${_pageName(request.url)} failed: ${error.type} ${error.description}",
                );
              }
            },
            onReceivedHttpError: (_, request, response) {
              if (request.isForMainFrame ?? true) {
                appLogger.warning("Diabetyk24 WebView: ${_pageName(request.url)} answered ${response.statusCode}");
              }
            },
            onConsoleMessage: (_, message) {
              if (message.messageLevel == ConsoleMessageLevel.ERROR) {
                appLogger.info("Diabetyk24 WebView console error: ${message.message}");
              }
            },
          ),
        if (loading != null)
          Align(
            alignment: AlignmentDirectional.topStart,
            child: FractionallySizedBox(
              widthFactor: loading.clamp(0.05, 1),
              child: SizedBox(
                height: Diabetyk24Config.loadingBarHeight,
                child: ColoredBox(color: context.appColors.cobalt),
              ),
            ),
          ),
      ],
    );
  }
}

/// Host and path only: the query may carry tokens, and the logs must stay free of personal data.
String _pageName(WebUri? url) => url == null ? "?" : "${url.host}${url.path}";

Future<String> _browserUserAgent() async => browserUserAgent(await InAppWebViewController.getDefaultUserAgent());

/// Which cookies the shop has set (names only, never values): a sign-in that comes back to the form with a session
/// cookie points at the shop turning it down, one without points at the cookie being lost.
Future<void> _logCookieNames(InAppWebViewController webView, WebUri? url) async {
  if (url == null || url.host.isEmpty) return;
  try {
    final cookies = await CookieManager.instance().getCookies(url: url, webViewController: webView);
    final names = (cookies.map((cookie) => cookie.name).toList()..sort()).join(", ");
    appLogger.info("Diabetyk24 WebView: ${_pageName(url)} loaded, cookies: ${names.isEmpty ? "none" : names}");
  } on Exception catch (e, stackTrace) {
    appLogger.debug("Diabetyk24: reading cookie names failed", e, stackTrace);
  }
}

/// The same signal as `Diabetyk24Api`: only a signed-in page links to the sign-out.
const _signedInCheck = 'document.querySelector(\'a[href="/logout"]\') !== null';

/// Signs the WebView out too (the cookies it keeps would sign the next person in). The app has no other WebView,
/// so all of its cookies go.
Future<void> clearDiabetyk24WebCookies() async {
  await CookieManager.instance().deleteAllCookies();
}
