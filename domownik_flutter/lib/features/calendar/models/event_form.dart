import "package:freezed_annotation/freezed_annotation.dart";
import "package:reactive_forms_annotations/reactive_forms_annotations.dart";

import "../../../utils/dates.dart";

part "event_form.freezed.dart";
part "event_form.gform.dart";

/// Event fields typed as text; the day, "all day" and whose calendar are picked outside the form.
@freezed
@Rf()
abstract class EventForm with _$EventForm {
  const factory EventForm({
    @RfControl(validators: [RequiredValidator()]) @Default("") String title,
    @RfControl(validators: [TimeValidator()]) @Default("") String start,
    @RfControl(validators: [TimeValidator()]) @Default("") String end,
    @RfControl<String>() @Default("") String place,
    @RfControl<String>() @Default("") String notes,
  }) = _EventForm;
}

/// Empty or "18:30".
class TimeValidator extends Validator<dynamic> {
  const TimeValidator();

  static const key = "time";

  @override
  Map<String, dynamic>? validate(AbstractControl<dynamic> control) {
    final value = (control.value as String?)?.trim() ?? "";
    if (value.isEmpty || parseTime(value) != null) return null;
    return {key: value};
  }
}
