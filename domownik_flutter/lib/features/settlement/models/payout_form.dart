import "package:freezed_annotation/freezed_annotation.dart";
import "package:reactive_forms_annotations/reactive_forms_annotations.dart";

part "payout_form.freezed.dart";
part "payout_form.gform.dart";

/// Account number, recipient and optional BLIK phone shown as a transfer QR.
@freezed
@Rf()
abstract class PayoutForm with _$PayoutForm {
  const factory PayoutForm({@Default("") String account, @Default("") String name, @Default("") String blik}) =
      _PayoutForm;
}
