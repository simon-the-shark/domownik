import "package:freezed_annotation/freezed_annotation.dart";
import "package:reactive_forms_annotations/reactive_forms_annotations.dart";

import "../../../utils/whole_number_validator.dart";

part "purchase_form.freezed.dart";
part "purchase_form.gform.dart";

/// How much was bought (as text, and as pieces added to the stock); the item, day and coverage are picked with chips.
@freezed
@Rf()
abstract class PurchaseForm with _$PurchaseForm {
  const factory PurchaseForm({
    @RfControl<String>() @Default("") String quantity,
    @RfControl(validators: [WholeNumberValidator()]) @Default("") String units,
  }) = _PurchaseForm;
}
