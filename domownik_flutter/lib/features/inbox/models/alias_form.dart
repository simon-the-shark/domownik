import "package:freezed_annotation/freezed_annotation.dart";
import "package:reactive_forms_annotations/reactive_forms_annotations.dart";

part "alias_form.freezed.dart";
part "alias_form.gform.dart";

/// The household's own part of its address, the text after "+".
@freezed
@Rf()
abstract class AliasForm with _$AliasForm {
  const factory AliasForm({@RfControl(validators: [RequiredValidator(), AliasValidator()]) @Default("") String alias}) =
      _AliasForm;
}

/// 3 to 20 lowercase letters, digits or inner hyphens; the server checks the same (`isValidAlias`).
class AliasValidator extends Validator<dynamic> {
  const AliasValidator();

  static const key = "alias";
  static final _pattern = RegExp(r"^[a-z0-9](?:[a-z0-9-]{1,18}[a-z0-9])$");

  @override
  Map<String, dynamic>? validate(AbstractControl<dynamic> control) {
    final value = (control.value as String?)?.trim().toLowerCase() ?? "";
    if (value.isEmpty) return null;
    return _pattern.hasMatch(value) ? null : {key: value};
  }
}
