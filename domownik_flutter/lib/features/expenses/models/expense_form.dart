import "package:freezed_annotation/freezed_annotation.dart";
import "package:reactive_forms_annotations/reactive_forms_annotations.dart";

import "../../../utils/money.dart";

part "expense_form.freezed.dart";
part "expense_form.gform.dart";

/// Amount, title, store and note; date, payer, split and category are picked with chips.
@freezed
@Rf()
abstract class ExpenseForm with _$ExpenseForm {
  const factory ExpenseForm({
    @RfControl(validators: [RequiredValidator(), AmountValidator()]) @Default("") String amount,
    @RfControl<String>() @Default("") String title,
    @RfControl<String>() @Default("") String store,
    @RfControl<String>() @Default("") String notes,
  }) = _ExpenseForm;
}

/// Empty (left to RequiredValidator) or an amount in złoty: "12,50".
class AmountValidator extends Validator<dynamic> {
  const AmountValidator();

  static const key = "amount";

  @override
  Map<String, dynamic>? validate(AbstractControl<dynamic> control) {
    final value = (control.value as String?)?.trim() ?? "";
    if (value.isEmpty || parseMoney(value) != null) return null;
    return {key: value};
  }
}
