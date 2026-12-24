import "package:test/test.dart";

import "test_tools/serverpod_test_tools.dart";

void main() {
  withServerpod("The server's version", (sessionBuilder, endpoints) {
    test("is answered without signing in", () async {
      expect(await endpoints.serverVersion.current(sessionBuilder), "dev");
    });
  });
}
