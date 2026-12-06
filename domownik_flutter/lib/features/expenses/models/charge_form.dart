import "package:freezed_annotation/freezed_annotation.dart";
import "package:reactive_forms_annotations/reactive_forms_annotations.dart";

import "expense_form.dart";

part "charge_form.freezed.dart";
part "charge_form.gform.dart";

/// A recurring charge: name, amount and the day of the month.
@freezed
@Rf()
abstract class ChargeForm with _$ChargeForm {
  const factory ChargeForm({
    @RfControl(validators: [RequiredValidator()]) @Default("") String title,
    @RfControl(validators: [RequiredValidator(), AmountValidator()]) @Default("") String amount,
    @RfControl(validators: [RequiredValidator(), DayOfMonthValidator()]) @Default("1") String day,
  }) = _ChargeForm;
}

/// 1–31.
class DayOfMonthValidator extends Validator<dynamic> {
  const DayOfMonthValidator();

  static const key = "dayOfMonth";

  @override
  Map<String, dynamic>? validate(AbstractControl<dynamic> control) {
    final value = (control.value as String?)?.trim() ?? "";
    if (value.isEmpty) return null;
    final day = int.tryParse(value);
    return day != null && day >= 1 && day <= _maxDay ? null : {key: value};
  }
}

const _maxDay = 31;
