import "package:freezed_annotation/freezed_annotation.dart";
import "package:reactive_forms_annotations/reactive_forms_annotations.dart";

part "trip_form.freezed.dart";
part "trip_form.gform.dart";

/// Name and destination of a trip; its days are picked with the date picker.
@freezed
@Rf()
abstract class TripForm with _$TripForm {
  const factory TripForm({
    @RfControl(validators: [RequiredValidator()]) @Default("") String title,
    @RfControl<String>() @Default("") String destination,
  }) = _TripForm;
}
