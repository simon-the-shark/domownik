import "package:domownik/utils/normalize_server_url.dart";
import "package:flutter_test/flutter_test.dart";

void main() {
  test("assumes https and adds the trailing slash", () {
    expect(normalizeServerUrl(" api.example.com "), "https://api.example.com/");
  });

  test("keeps the scheme, port and path", () {
    expect(normalizeServerUrl("http://192.168.1.10:8080"), "http://192.168.1.10:8080/");
    expect(normalizeServerUrl("https://example.com/domownik"), "https://example.com/domownik/");
  });

  test("rejects what can't be a server address", () {
    expect(normalizeServerUrl(""), isNull);
    expect(normalizeServerUrl("ftp://example.com"), isNull);
    expect(normalizeServerUrl("not a host"), isNull);
    expect(normalizeServerUrl("https://example.com/?a=1"), isNull);
  });
}
