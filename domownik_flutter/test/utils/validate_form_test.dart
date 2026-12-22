import "package:domownik/utils/validate_form.dart";
import "package:flutter_test/flutter_test.dart";
import "package:reactive_forms/reactive_forms.dart";

void main() {
  test("an invalid form marks every field and focuses the first invalid one", () {
    final form = FormGroup({
      "code": FormControl<String>(value: "2FQ8G4", validators: [Validators.required]),
      "name": FormControl<String>(validators: [Validators.required]),
      "note": FormControl<String>(validators: [Validators.required]),
    });
    addTearDown(form.dispose);

    expect(validateForm(form), isFalse);
    expect(form.control("note").touched, isTrue);
    expect((form.control("code") as FormControl<Object?>).hasFocus, isFalse);
    expect((form.control("name") as FormControl<Object?>).hasFocus, isTrue);
    expect((form.control("note") as FormControl<Object?>).hasFocus, isFalse);
  });

  test("a valid form is left alone", () {
    final form = FormGroup({
      "name": FormControl<String>(value: "Ola", validators: [Validators.required]),
    });
    addTearDown(form.dispose);

    expect(validateForm(form), isTrue);
    expect(form.touched, isFalse);
  });
}
