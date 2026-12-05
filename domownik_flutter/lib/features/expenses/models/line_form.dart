import "package:freezed_annotation/freezed_annotation.dart";
import "package:reactive_forms_annotations/reactive_forms_annotations.dart";

import "expense_form.dart";

part "line_form.freezed.dart";
part "line_form.gform.dart";

/// A receipt line: name, price on the receipt and the discount taken off it (both in złoty).
@freezed
@Rf()
abstract class LineForm with _$LineForm {
  const factory LineForm({
    @RfControl(validators: [RequiredValidator()]) @Default("") String name,
    @RfControl(validators: [RequiredValidator(), AmountValidator()]) @Default("") String price,
    @RfControl(validators: [AmountValidator()]) @Default("") String discount,
  }) = _LineForm;
}
