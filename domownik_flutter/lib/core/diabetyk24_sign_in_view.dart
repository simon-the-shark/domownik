import "dart:async";

import "package:flutter/foundation.dart";
import "package:flutter/gestures.dart";
import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:flutter_inappwebview/flutter_inappwebview.dart";

import "../config/diabetyk24_config.dart";
import "../theme/theme_context.dart";
import "diabetyk24_api.dart";
import "logger.dart";

/// The Diabetyk24 website in a WebView, opened on the order history: signed out, the shop shows its sign-in form
/// (its reCAPTCHA needs a real browser) and comes back afterwards. On the first page that has the "Wyloguj się"
/// link, [onSignedIn] gets the WebView's cookies and user agent, once. Android and iOS only.
///
/// The shop navigates with Turbo, so after signing in there may be no page load at all: the check also runs on
/// history changes and every [Diabetyk24Config.signInCheckInterval]. Pages the shop opens in a new window load here.
class Diabetyk24SignInView extends HookWidget {
  const Diabetyk24SignInView({required this.onSignedIn, super.key});

  final ValueChanged<Diabetyk24Session> onSignedIn;

  @override
  Widget build(BuildContext context) {
    final done = useRef(false);
    final checking = useRef(false);
    final controller = useRef<InAppWebViewController?>(null);
    final progress = useState<double?>(0);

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
        if (cookies.isEmpty || done.value) return;
        done.value = true;
        final userAgent = await InAppWebViewController.getDefaultUserAgent();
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
        InAppWebView(
          initialUrlRequest: URLRequest(url: WebUri("${Diabetyk24Config.baseUrl}${Diabetyk24Config.ordersPath}")),
          initialSettings: InAppWebViewSettings(
            sharedCookiesEnabled: true,
            supportMultipleWindows: true,
            javaScriptCanOpenWindowsAutomatically: true,
          ),
          // The WebView sits in a scroll view: it gets the drags itself, so the shop's page scrolls.
          gestureRecognizers: const {Factory<OneSequenceGestureRecognizer>(EagerGestureRecognizer.new)},
          onWebViewCreated: (webView) => controller.value = webView,
          onLoadStart: (_, url) => appLogger.info("Diabetyk24 WebView: loading ${_pageName(url)}"),
          onLoadStop: (_, url) => unawaited(check()),
          onUpdateVisitedHistory: (_, url, isReload) => unawaited(check()),
          onTitleChanged: (_, title) => unawaited(check()),
          onProgressChanged: (_, percent) => progress.value = percent >= 100 ? null : percent / 100,
          onCreateWindow: (webView, action) async {
            // reCAPTCHA or the shop asked for a new window: open it here instead of losing it.
            final request = action.request;
            appLogger.info("Diabetyk24 WebView: new window ${_pageName(request.url)}");
            if (request.url != null) await webView.loadUrl(urlRequest: request);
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

/// The same signal as `Diabetyk24Api`: only a signed-in page links to the sign-out.
const _signedInCheck = 'document.querySelector(\'a[href="/logout"]\') !== null';

/// Signs the WebView out too (the cookies it keeps would sign the next person in). The app has no other WebView,
/// so all of its cookies go.
Future<void> clearDiabetyk24WebCookies() async {
  await CookieManager.instance().deleteAllCookies();
}
