import "package:reactive_forms/reactive_forms.dart";

/// An optional whole number: empty, or a number (from 0 up unless [signed], e.g. a temperature).
class WholeNumberValidator extends Validator<dynamic> {
  const WholeNumberValidator({this.signed = false});

  final bool signed;

  static const key = "number";

  @override
  Map<String, dynamic>? validate(AbstractControl<dynamic> control) {
    final value = (control.value as String?)?.trim().replaceAll("−", "-") ?? "";
    if (value.isEmpty) return null;
    final number = int.tryParse(value);
    return number != null && (signed || number >= 0) ? null : {key: value};
  }
}

/// The value of a field checked by [WholeNumberValidator], or null when empty.
int? parseNumber(String value) => int.tryParse(value.trim().replaceAll("−", "-"));
