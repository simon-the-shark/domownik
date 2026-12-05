import "package:freezed_annotation/freezed_annotation.dart";
import "package:reactive_forms_annotations/reactive_forms_annotations.dart";

part "task_form.freezed.dart";
part "task_form.gform.dart";

/// Title and note of a task; due date, repeat and list are picked outside the form.
@freezed
@Rf()
abstract class TaskForm with _$TaskForm {
  const factory TaskForm({
    @RfControl(validators: [RequiredValidator()]) @Default("") String title,
    @RfControl<String>() @Default("") String notes,
  }) = _TaskForm;
}
