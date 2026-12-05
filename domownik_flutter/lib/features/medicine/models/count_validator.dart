import "package:reactive_forms/reactive_forms.dart";

/// An optional whole number of pieces or days: empty, or 0 and more.
class CountValidator extends Validator<dynamic> {
  const CountValidator();

  static const key = "count";

  @override
  Map<String, dynamic>? validate(AbstractControl<dynamic> control) {
    final value = (control.value as String?)?.trim() ?? "";
    if (value.isEmpty) return null;
    final count = int.tryParse(value);
    return count != null && count >= 0 ? null : {key: value};
  }
}

/// The value of a field checked by [CountValidator], or null when empty.
int? parseCount(String value) => int.tryParse(value.trim());
