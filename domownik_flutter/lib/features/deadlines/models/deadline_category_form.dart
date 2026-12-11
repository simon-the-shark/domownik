import "package:freezed_annotation/freezed_annotation.dart";
import "package:reactive_forms_annotations/reactive_forms_annotations.dart";

part "deadline_category_form.freezed.dart";
part "deadline_category_form.gform.dart";

/// Name of a deadline category; the icon is picked from a grid.
@freezed
@Rf()
abstract class DeadlineCategoryForm with _$DeadlineCategoryForm {
  const factory DeadlineCategoryForm({@RfControl(validators: [RequiredValidator()]) @Default("") String name}) =
      _DeadlineCategoryForm;
}
