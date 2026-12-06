import "package:freezed_annotation/freezed_annotation.dart";
import "package:reactive_forms_annotations/reactive_forms_annotations.dart";

part "join_form.freezed.dart";
part "join_form.gform.dart";

/// Joining with the code from the other person.
@freezed
@Rf()
abstract class JoinForm with _$JoinForm {
  const factory JoinForm({
    @RfControl(validators: [RequiredValidator()]) @Default("") String code,
    @RfControl(validators: [RequiredValidator()]) @Default("") String myName,
  }) = _JoinForm;
}
