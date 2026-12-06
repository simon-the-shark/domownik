import "package:freezed_annotation/freezed_annotation.dart";
import "package:reactive_forms_annotations/reactive_forms_annotations.dart";

part "deadline_form.freezed.dart";
part "deadline_form.gform.dart";

/// Name and note; type, date, person and repeat are picked with chips.
@freezed
@Rf()
abstract class DeadlineForm with _$DeadlineForm {
  const factory DeadlineForm({
    @RfControl(validators: [RequiredValidator()]) @Default("") String title,
    @RfControl<String>() @Default("") String notes,
  }) = _DeadlineForm;
}
