import "package:freezed_annotation/freezed_annotation.dart";
import "package:reactive_forms_annotations/reactive_forms_annotations.dart";

part "household_form.freezed.dart";
part "household_form.gform.dart";

/// Step 1 for the founder: the household's name and how the others will see you.
@freezed
@Rf()
abstract class HouseholdForm with _$HouseholdForm {
  const factory HouseholdForm({
    @RfControl(validators: [RequiredValidator()]) @Default("") String householdName,
    @RfControl(validators: [RequiredValidator()]) @Default("") String myName,
  }) = _HouseholdForm;
}
