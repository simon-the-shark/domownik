import "package:domownik/utils/web_address.dart";
import "package:flutter_test/flutter_test.dart";

void main() {
  test("web pages, with or without a scheme", () {
    expect(webAddress(" https://example.com/ciasto?x=1 ").toString(), "https://example.com/ciasto?x=1");
    expect(webAddress("http://example.com").toString(), "http://example.com");
    expect(webAddress("www.example.com/ciasto").toString(), "https://www.example.com/ciasto");
  });

  test("nothing that isn't a page", () {
    for (final link in [
      "",
      "babcia",
      "tel:112",
      "intent://x.y#Intent;end",
      "file:///etc/passwd",
      "javascript:alert(1)",
    ]) {
      expect(webAddress(link), isNull, reason: link);
    }
  });
}
