import "package:flutter_hooks/flutter_hooks.dart";
import "package:reactive_forms/reactive_forms.dart";

/// Creates a form once per widget lifetime (or when [keys] change) and disposes it with the widget.
T useFormGroup<T extends FormGroup>(T Function() create, [List<Object?> keys = const []]) {
  final form = useMemoized(create, keys);
  useEffect(() => form.dispose, [form]);
  return form;
}
