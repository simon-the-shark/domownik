import "package:domownik/utils/browser_user_agent.dart";
import "package:flutter_test/flutter_test.dart";

void main() {
  group("browserUserAgent", () {
    test("an iPhone WKWebView gets Safari's version and name", () {
      expect(
        browserUserAgent(
          "Mozilla/5.0 (iPhone; CPU iPhone OS 18_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) "
          "Mobile/15E148",
        ),
        "Mozilla/5.0 (iPhone; CPU iPhone OS 18_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) "
        "Version/18.6 Mobile/15E148 Safari/604.1",
      );
    });

    test("an iPad without a minor version gets .0", () {
      expect(
        browserUserAgent(
          "Mozilla/5.0 (iPad; CPU OS 17 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148",
        ),
        "Mozilla/5.0 (iPad; CPU OS 17 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) "
        "Version/17.0 Mobile/15E148 Safari/604.1",
      );
    });

    test("Android System WebView loses `; wv` and `Version/4.0`", () {
      expect(
        browserUserAgent(
          "Mozilla/5.0 (Linux; Android 14; Pixel 7 Build/UQ1A.240205.004; wv) AppleWebKit/537.36 "
          "(KHTML, like Gecko) Version/4.0 Chrome/131.0.6778.135 Mobile Safari/537.36",
        ),
        "Mozilla/5.0 (Linux; Android 14; Pixel 7 Build/UQ1A.240205.004) AppleWebKit/537.36 "
        "(KHTML, like Gecko) Chrome/131.0.6778.135 Mobile Safari/537.36",
      );
    });

    test("a browser's user agent comes back unchanged", () {
      const safari =
          "Mozilla/5.0 (iPhone; CPU iPhone OS 18_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) "
          "Version/18.6 Mobile/15E148 Safari/604.1";
      const chrome =
          "Mozilla/5.0 (Linux; Android 10; K) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 "
          "Mobile Safari/537.36";
      expect(browserUserAgent(safari), safari);
      expect(browserUserAgent(chrome), chrome);
      expect(browserUserAgent(""), "");
    });
  });
}
