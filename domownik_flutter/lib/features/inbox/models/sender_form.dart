import "package:freezed_annotation/freezed_annotation.dart";
import "package:reactive_forms_annotations/reactive_forms_annotations.dart";

part "sender_form.freezed.dart";
part "sender_form.gform.dart";

/// One trusted sender to add: an address or a whole domain written as "@pge.pl".
@freezed
@Rf()
abstract class SenderForm with _$SenderForm {
  const factory SenderForm({
    @RfControl(validators: [RequiredValidator(), SenderValidator()]) @Default("") String sender,
  }) = _SenderForm;
}

/// An e-mail address or "@domain"; the same pattern as `normalizeSenders` on the server, which drops anything else.
class SenderValidator extends Validator<dynamic> {
  const SenderValidator();

  static const key = "sender";
  static final _pattern = RegExp(r"^([\w.+\-]+)?@[\w\-]+(\.[\w\-]+)+$");

  @override
  Map<String, dynamic>? validate(AbstractControl<dynamic> control) {
    final value = (control.value as String?)?.trim() ?? "";
    if (value.isEmpty) return null;
    return _pattern.hasMatch(value) ? null : {key: value};
  }
}
