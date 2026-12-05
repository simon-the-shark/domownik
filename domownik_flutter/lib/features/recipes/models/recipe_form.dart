import "package:freezed_annotation/freezed_annotation.dart";
import "package:reactive_forms_annotations/reactive_forms_annotations.dart";

part "recipe_form.freezed.dart";
part "recipe_form.gform.dart";

/// The manual recipe form. Ingredients and steps are typed one per line and parsed on save.
@freezed
@Rf()
abstract class RecipeForm with _$RecipeForm {
  const factory RecipeForm({
    @RfControl(validators: [RequiredValidator()]) @Default("") String title,
    @RfControl(validators: [RequiredValidator(), PositiveIntValidator()]) @Default("4") String servings,
    @RfControl(validators: [PositiveIntValidator()]) @Default("") String minutes,
    @RfControl<String>() @Default("") String source,
    @RfControl<String>() @Default("") String sourceUrl,
    @RfControl<String>() @Default("") String tags,
    @RfControl<String>() @Default("") String ingredients,
    @RfControl<String>() @Default("") String steps,
    @RfControl<String>() @Default("") String notes,
  }) = _RecipeForm;
}

/// Empty or a whole number above zero.
class PositiveIntValidator extends Validator<dynamic> {
  const PositiveIntValidator();

  @override
  Map<String, dynamic>? validate(AbstractControl<dynamic> control) {
    final value = (control.value as String?)?.trim() ?? "";
    if (value.isEmpty || (int.tryParse(value) ?? 0) > 0) return null;
    return {ValidationMessage.number: value};
  }
}
