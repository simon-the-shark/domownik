import "package:test/test.dart";

import "test_tools/serverpod_test_tools.dart";

void main() {
  withServerpod("Given a running server", (sessionBuilder, endpoints) {
    test("when querying the database then it answers", () async {
      final result = await sessionBuilder.build().db.unsafeQuery("SELECT 1");

      expect(result, hasLength(1));
    });
  });
}
