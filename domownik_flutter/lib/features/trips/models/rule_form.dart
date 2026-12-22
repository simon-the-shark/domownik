import "package:freezed_annotation/freezed_annotation.dart";
import "package:reactive_forms_annotations/reactive_forms_annotations.dart";

import "../../../utils/whole_number_validator.dart";

part "rule_form.freezed.dart";
part "rule_form.gform.dart";

/// The text fields of a packing rule; its section, rain and snow are picked with chips.
@freezed
@Rf()
abstract class RuleForm with _$RuleForm {
  const factory RuleForm({
    @RfControl(validators: [RequiredValidator()]) @Default("") String name,
    @RfControl(validators: [RequiredValidator(), WholeNumberValidator()]) @Default("1") String amount,
    @RfControl(validators: [WholeNumberValidator()]) @Default("") String everyDays,
    @RfControl(validators: [WholeNumberValidator(min: null)]) @Default("") String extra,
    @RfControl(validators: [WholeNumberValidator(min: null)]) @Default("") String coldBelow,
    @RfControl(validators: [WholeNumberValidator(min: null)]) @Default("") String hotFrom,
    @RfControl(validators: [WholeNumberValidator()]) @Default("") String minNights,
    @RfControl<String>() @Default("") String tag,
    @RfControl<String>() @Default("") String notTag,
  }) = _RuleForm;
}
