import "package:domownik/utils/format_ratio.dart";
import "package:flutter_test/flutter_test.dart";

void main() {
  test("formats basis points as A/B", () {
    expect(formatRatio(5000), "50/50");
    expect(formatRatio(6000), "60/40");
    expect(formatRatio(6500), "65/35");
  });
}
