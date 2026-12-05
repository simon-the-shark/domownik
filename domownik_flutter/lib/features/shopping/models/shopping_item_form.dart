import "package:freezed_annotation/freezed_annotation.dart";
import "package:reactive_forms_annotations/reactive_forms_annotations.dart";

part "shopping_item_form.freezed.dart";
part "shopping_item_form.gform.dart";

/// Editing one product on the list. Quantity is text so "1,5" (decimal comma) works.
@freezed
@Rf()
abstract class ShoppingItemForm with _$ShoppingItemForm {
  const factory ShoppingItemForm({
    @RfControl(validators: [RequiredValidator()]) @Default("") String name,
    @RfControl(validators: [DecimalValidator()]) @Default("") String quantity,
    @RfControl<String>() @Default("") String unit,
  }) = _ShoppingItemForm;
}

/// Empty or a number with a dot or a comma.
class DecimalValidator extends Validator<dynamic> {
  const DecimalValidator();

  @override
  Map<String, dynamic>? validate(AbstractControl<dynamic> control) {
    final value = (control.value as String?)?.trim() ?? "";
    if (value.isEmpty || parseDecimal(value) != null) return null;
    return {ValidationMessage.number: value};
  }
}

double? parseDecimal(String value) => double.tryParse(value.trim().replaceAll(",", "."));
