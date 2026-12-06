import "package:freezed_annotation/freezed_annotation.dart";
import "package:reactive_forms_annotations/reactive_forms_annotations.dart";

part "cookidoo_sign_in_form.freezed.dart";
part "cookidoo_sign_in_form.gform.dart";

/// The household's Cookidoo login. The password is sent once to the server, which passes it to Vorwerk.
@freezed
@Rf()
abstract class CookidooSignInForm with _$CookidooSignInForm {
  const factory CookidooSignInForm({
    @RfControl(validators: [RequiredValidator(), EmailValidator()]) @Default("") String email,
    @RfControl(validators: [RequiredValidator()]) @Default("") String password,
  }) = _CookidooSignInForm;
}
