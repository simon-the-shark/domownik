import "package:reactive_forms/reactive_forms.dart";

/// Empty (left to RequiredValidator) or a whole number of at least [min]; any whole number when that is null.
class WholeNumberValidator extends Validator<dynamic> {
  const WholeNumberValidator({this.min = 0});

  final int? min;

  static const key = ValidationMessage.number;

  @override
  Map<String, dynamic>? validate(AbstractControl<dynamic> control) {
    final value = (control.value as String?)?.trim() ?? "";
    if (value.isEmpty) return null;
    final number = parseWholeNumber(value);
    return number != null && number >= (min ?? number) ? null : {key: value};
  }
}

/// The value of a field checked by [WholeNumberValidator], or null when empty.
int? parseWholeNumber(String value) => int.tryParse(value.trim().replaceAll("−", "-"));
