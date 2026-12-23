import "package:domownik/utils/whole_number_validator.dart";
import "package:flutter_test/flutter_test.dart";
import "package:reactive_forms/reactive_forms.dart";

void main() {
  bool valid(String value, {int? min = 0}) =>
      WholeNumberValidator(min: min).validate(FormControl<String>(value: value)) == null;

  test("empty is left to RequiredValidator; the minimum counts", () {
    expect([valid(""), valid(" 3 "), valid("0"), valid("-1"), valid("1,5")], [true, true, true, false, false]);
    expect([valid("0", min: 1), valid("1", min: 1)], [false, true]);
  });

  test("any number without a minimum, also with a typographic minus", () {
    expect([valid("-5", min: null), valid("−5", min: null), valid("x", min: null)], [true, true, false]);
    expect(parseWholeNumber("−5"), -5);
  });
}
