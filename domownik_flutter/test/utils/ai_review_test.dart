import "package:domownik/utils/ai_review.dart";
import "package:flutter_test/flutter_test.dart";

void main() {
  group("reviewVerdict", () {
    test("nothing from the assistant keeps the rules' result", () {
      expect(reviewVerdict<String>("Lidl", null), ReviewVerdict.kept);
    });

    test("the assistant fills in what the rules missed", () {
      expect(reviewVerdict<String>(null, "Lidl"), ReviewVerdict.filled);
    });

    test("the same value is confirmed, a close one corrected, another one a conflict", () {
      expect(reviewVerdict("LIDL", "Lidl", same: sameText, close: closeText), ReviewVerdict.confirmed);
      expect(reviewVerdict("Biedronk", "Biedronka", same: sameText, close: closeText), ReviewVerdict.corrected);
      expect(reviewVerdict("Lidl", "Biedronka", same: sameText, close: closeText), ReviewVerdict.conflict);
      expect(reviewVerdict(2310, 3210), ReviewVerdict.conflict);
    });
  });

  test("closeText ignores letter case and Polish letters", () {
    expect(closeText("Żabka", "zabka"), isTrue);
    expect(closeText("Rossmann", "Rosman"), isTrue);
    expect(closeText("Apap", "Ibuprom"), isFalse);
  });

  test("parseAiDate takes real dates near now only", () {
    final now = DateTime(2026, 12, 11);
    expect(parseAiDate("2027-03-31", now: now), DateTime(2027, 3, 31));
    expect(parseAiDate("2027-02-30", now: now), isNull);
    expect(parseAiDate("1907-01-01", now: now), isNull);
    expect(parseAiDate("", now: now), isNull);
    expect(parseAiDate(20270331, now: now), isNull);
  });

  test("aiText and aiPositiveInt drop empty and invalid values", () {
    expect(aiText("  Lidl "), "Lidl");
    expect(aiText(""), isNull);
    expect(aiPositiveInt(4), 4);
    expect(aiPositiveInt("45"), 45);
    expect(aiPositiveInt(0), isNull);
    expect(aiPositiveInt("dużo"), isNull);
  });

  test("objectSchema requires every field and enumSchema allows an empty answer", () {
    final schema = objectSchema({
      "kind": enumSchema(["receipt"]),
    });
    expect(schema["required"], ["kind"]);
    expect((schema["properties"]! as Map)["kind"], {
      "type": "string",
      "enum": ["", "receipt"],
    });
  });
}
