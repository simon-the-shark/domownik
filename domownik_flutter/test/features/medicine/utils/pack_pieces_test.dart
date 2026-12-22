import "package:domownik/features/medicine/utils/pack_pieces.dart";
import "package:flutter_test/flutter_test.dart";

void main() {
  test("counts cartridges, pens, vials and sachets in a box", () {
    expect(packPieces("5 × 3 ml"), 5);
    expect(packPieces("10 x 1,5 g"), 10);
    expect(packPieces("2 × 60 dawek"), 2);
    expect(packPieces("20 sasz."), 20);
    expect(packPieces("5 × wkład"), 5);
    expect(packPieces("3 peny"), 3);
    expect(packPieces("5 × 3 ml, 2 × 10 ml"), 7);
  });

  test("tablets, blisters, single containers and free text are not counted", () {
    for (final contents in [
      null,
      "",
      "24 tabl.",
      "2 × 10 tabl.",
      "3 × 10 kaps.",
      "2 × 10 globulek",
      "100 ml",
      "tuba",
      "2 opakowania",
    ]) {
      expect(packPieces(contents), isNull, reason: "$contents");
    }
  });
}
