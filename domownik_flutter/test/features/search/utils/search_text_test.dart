import "package:domownik/features/search/utils/search_text.dart";
import "package:flutter_test/flutter_test.dart";

void main() {
  test("folds case, Polish letters and spaces", () {
    expect(foldForSearch("  Żółta   Łódź "), "zolta lodz");
  });

  test("every word must occur, in any order", () {
    expect(matchesSearch(foldForSearch("lodz zolta"), "Żółta Łódź"), isTrue);
    expect(matchesSearch(foldForSearch("lodz biala"), "Żółta Łódź"), isFalse);
    expect(matchesSearch("a", null), isFalse);
  });
}
