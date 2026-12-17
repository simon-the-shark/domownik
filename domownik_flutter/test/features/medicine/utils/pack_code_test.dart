import "package:domownik/features/medicine/utils/pack_code.dart";
import "package:flutter_test/flutter_test.dart";

void main() {
  test("a plain EAN-13 becomes a 14-digit GTIN without a date", () {
    final code = parsePackCode("5909990022991")!;
    expect(code.gtin, "05909990022991");
    expect(code.expires, isNull);
    expect(parsePackCode("5909990022994"), isNull, reason: "wrong check digit");
    expect(parsePackCode("hello"), isNull);
  });

  test("the 2D code gives the GTIN, the expiry date and the batch", () {
    // GS1 DataMatrix as scanners return it: group separator after the variable-length batch.
    final code = parsePackCode(
      "]d2010590999002299117271231"
      "10AB12C\u001d"
      "21XYZ987",
    )!;
    expect(code.gtin, "05909990022991");
    expect(code.expires, DateTime(2027, 12, 31));
    expect(code.batch, "AB12C");
  });

  test("a day of 00 means the end of the month; the order of the fields does not matter", () {
    final code = parsePackCode(
      "\u001d0105909990022991"
      "10LOT1\u001d"
      "17280200",
    )!;
    expect(code.expires, DateTime(2028, 2, 29));
    expect(code.batch, "LOT1");
  });

  test("the printed form with brackets", () {
    final code = parsePackCode("(01)05909990022991(17)270331(10)AB 12")!;
    expect(code.gtin, "05909990022991");
    expect(code.expires, DateTime(2027, 3, 31));
    expect(code.batch, "AB 12");
  });

  test("a 2D code without a GTIN or with a wrong date", () {
    expect(parsePackCode("10ABC"), isNull);
    expect(parsePackCode("010590999002299117271331")!.expires, isNull);
  });

  test("validGtin checks the GS1 check digit", () {
    expect(validGtin("05909990022991"), isTrue);
    expect(validGtin("00012345678905"), isTrue);
    expect(validGtin("05909990022999"), isFalse);
  });
}
