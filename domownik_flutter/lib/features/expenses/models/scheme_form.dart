import "package:freezed_annotation/freezed_annotation.dart";
import "package:reactive_forms_annotations/reactive_forms_annotations.dart";

part "scheme_form.freezed.dart";
part "scheme_form.gform.dart";

/// The name of a saved split scheme ("Rossmann: kosmetyki osobno").
@freezed
@Rf()
abstract class SchemeForm with _$SchemeForm {
  const factory SchemeForm({@RfControl(validators: [RequiredValidator()]) @Default("") String name}) = _SchemeForm;
}
