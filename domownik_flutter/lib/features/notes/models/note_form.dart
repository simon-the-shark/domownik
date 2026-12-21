import "package:freezed_annotation/freezed_annotation.dart";
import "package:reactive_forms_annotations/reactive_forms_annotations.dart";

part "note_form.freezed.dart";
part "note_form.gform.dart";

/// Title and text of a note; the checklist is edited on the note itself.
@freezed
@Rf()
abstract class NoteForm with _$NoteForm {
  const factory NoteForm({
    @RfControl(validators: [RequiredValidator()]) @Default("") String title,
    @RfControl<String>() @Default("") String body,
  }) = _NoteForm;
}
