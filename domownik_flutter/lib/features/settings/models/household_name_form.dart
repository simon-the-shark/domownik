import "package:freezed_annotation/freezed_annotation.dart";
import "package:reactive_forms_annotations/reactive_forms_annotations.dart";

part "household_name_form.freezed.dart";
part "household_name_form.gform.dart";

/// A new name for the household.
@freezed
@Rf()
abstract class HouseholdNameForm with _$HouseholdNameForm {
  const factory HouseholdNameForm({@RfControl(validators: [RequiredValidator()]) @Default("") String name}) =
      _HouseholdNameForm;
}
