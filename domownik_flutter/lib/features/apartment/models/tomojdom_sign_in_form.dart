import "package:freezed_annotation/freezed_annotation.dart";
import "package:reactive_forms_annotations/reactive_forms_annotations.dart";

import "../../../config/apartment_config.dart";

part "tomojdom_sign_in_form.freezed.dart";
part "tomojdom_sign_in_form.gform.dart";

/// The household's ToMojDom login: the user number (not the e-mail, which signs in by a code only) and the
/// password, sent once to the server, which passes it to ToMojDom.
@freezed
@Rf()
abstract class TomojdomSignInForm with _$TomojdomSignInForm {
  const factory TomojdomSignInForm({
    @RfControl(validators: [RequiredValidator(), UserNumberValidator()]) @Default("") String userNumber,
    @RfControl(validators: [RequiredValidator()]) @Default("") String password,
  }) = _TomojdomSignInForm;
}

/// A ToMojDom user number: digits, from 1 to [ApartmentConfig.maxUserNumber].
class UserNumberValidator extends Validator<dynamic> {
  const UserNumberValidator();

  @override
  Map<String, dynamic>? validate(AbstractControl<dynamic> control) {
    final value = (control.value as String?)?.trim() ?? "";
    if (value.isEmpty || parseUserNumber(value) != null) return null;
    return {ValidationMessage.number: value};
  }
}

/// The user number in [value], or null when it is not one.
int? parseUserNumber(String value) {
  final number = int.tryParse(value.trim());
  return number != null && number > 0 && number <= ApartmentConfig.maxUserNumber ? number : null;
}
