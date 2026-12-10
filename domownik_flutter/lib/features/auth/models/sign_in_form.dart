import "package:freezed_annotation/freezed_annotation.dart";
import "package:reactive_forms_annotations/reactive_forms_annotations.dart";

import "../../../utils/normalize_server_url.dart";

part "sign_in_form.freezed.dart";
part "sign_in_form.gform.dart";

/// The address of the household's own Domownik server, asked before signing in with Google.
@freezed
@Rf()
abstract class SignInForm with _$SignInForm {
  const factory SignInForm({
    @RfControl(validators: [RequiredValidator(), ServerUrlValidator()]) @Default("") String serverUrl,
  }) = _SignInForm;
}

/// Empty (left to [RequiredValidator]) or an address [normalizeServerUrl] accepts.
class ServerUrlValidator extends Validator<dynamic> {
  const ServerUrlValidator();

  static const message = "serverUrl";

  @override
  Map<String, dynamic>? validate(AbstractControl<dynamic> control) {
    final value = (control.value as String?)?.trim() ?? "";
    if (value.isEmpty || normalizeServerUrl(value) != null) return null;
    return {message: value};
  }
}
