import "package:freezed_annotation/freezed_annotation.dart";
import "package:reactive_forms_annotations/reactive_forms_annotations.dart";

import "../../../utils/whole_number_validator.dart";

part "recipe_form.freezed.dart";
part "recipe_form.gform.dart";

/// The manual recipe form. Ingredients and steps are typed one per line and parsed on save.
@freezed
@Rf()
abstract class RecipeForm with _$RecipeForm {
  const factory RecipeForm({
    @RfControl(validators: [RequiredValidator()]) @Default("") String title,
    @RfControl(validators: [RequiredValidator(), WholeNumberValidator(min: 1)]) @Default("4") String servings,
    @RfControl(validators: [WholeNumberValidator(min: 1)]) @Default("") String minutes,
    @RfControl<String>() @Default("") String source,
    @RfControl<String>() @Default("") String sourceUrl,
    @RfControl<String>() @Default("") String tags,
    @RfControl<String>() @Default("") String ingredients,
    @RfControl<String>() @Default("") String steps,
    @RfControl<String>() @Default("") String notes,
  }) = _RecipeForm;
}
