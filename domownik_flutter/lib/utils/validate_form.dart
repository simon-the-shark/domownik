import "package:reactive_forms/reactive_forms.dart";

/// Whether [form] can be submitted. When it can't, every error shows and the first invalid field gets the focus, which
/// scrolls it into view: above the keyboard that field is often off the screen, and the button would seem to do nothing.
bool validateForm(FormGroup form) {
  if (form.valid) return true;
  form.markAllAsTouched();
  form.controls.values.where((control) => control.invalid).firstOrNull?.focus();
  return false;
}
