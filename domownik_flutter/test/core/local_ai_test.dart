import "package:domownik/core/local_ai.dart";
import "package:flutter_test/flutter_test.dart";

void main() {
  test("decodeJsonObject reads a bare object, one in a code block, and nothing else", () {
    expect(decodeJsonObject('{"store": "Lidl"}'), {"store": "Lidl"});
    expect(decodeJsonObject('```json\n{"total": "23.10"}\n```'), {"total": "23.10"});
    expect(decodeJsonObject("Nie wiem."), isNull);
    expect(decodeJsonObject('{"broken": '), isNull);
    expect(decodeJsonObject("[1, 2]"), isNull);
  });
}
