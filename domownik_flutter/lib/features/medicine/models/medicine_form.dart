import "package:freezed_annotation/freezed_annotation.dart";
import "package:reactive_forms_annotations/reactive_forms_annotations.dart";

import "../../../utils/whole_number_validator.dart";

part "medicine_form.freezed.dart";
part "medicine_form.gform.dart";

/// The text fields of a medicine or a diabetes supply; section, person and dates are picked with chips.
/// Wear days are counted only for diabetes supplies.
@freezed
@Rf()
abstract class MedicineForm with _$MedicineForm {
  const factory MedicineForm({
    @RfControl(validators: [RequiredValidator()]) @Default("") String name,
    @RfControl<String>() @Default("") String substance,
    @RfControl<String>() @Default("") String strength,
    @RfControl<String>() @Default("") String quantity,
    @RfControl<String>() @Default("") String location,
    @RfControl<String>() @Default("") String notes,
    @RfControl(validators: [WholeNumberValidator()]) @Default("") String stock,
    @RfControl(validators: [WholeNumberValidator()]) @Default("") String wearDays,
  }) = _MedicineForm;
}
