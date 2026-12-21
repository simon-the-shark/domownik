import "package:flutter/services.dart";
import "package:flutter/widgets.dart";
import "package:reactive_forms/reactive_forms.dart";

import "../i18n/strings.g.dart";
import "app_text_field.dart";

/// [AppTextField] bound to a typed reactive_forms control (use the generated `formModel.xControl`).
/// reactive_forms' own ReactiveTextField builds a Flutter Material TextField, which our material_ui app can't host.
class ReactiveAppTextField<T> extends ReactiveFocusableFormField<T, String> {
  ReactiveAppTextField({
    required FormControl<T> super.formControl,
    String? label,
    String? hint,
    TextInputType? keyboardType,
    TextInputAction? textInputAction,
    List<TextInputFormatter>? inputFormatters,
    bool autofocus = false,
    bool obscureText = false,
    int? maxLines = 1,
    int? minLines,
    TextCapitalization textCapitalization = TextCapitalization.sentences,
    Iterable<String>? autofillHints,
    ValueChanged<FormControl<T>>? onSubmitted,
    Map<String, ValidationMessageFunction>? validationMessages,
    super.key,
  }) : super(
         validationMessages: {..._defaultMessages(), ...?validationMessages},
         builder: (field) {
           final state = field as _ReactiveAppTextFieldState<T>;
           return AppTextField(
             controller: state._controller,
             focusNode: state.focusNode,
             label: label,
             hint: hint,
             errorText: state.errorText,
             keyboardType: keyboardType,
             textInputAction: textInputAction,
             inputFormatters: inputFormatters,
             autofocus: autofocus,
             obscureText: obscureText,
             enabled: field.control.enabled,
             maxLines: maxLines,
             minLines: minLines,
             textCapitalization: textCapitalization,
             autofillHints: autofillHints,
             onChanged: field.didChange,
             onSubmitted: onSubmitted == null ? null : (_) => onSubmitted(field.control),
           );
         },
       );

  static Map<String, ValidationMessageFunction> _defaultMessages() => {
    ValidationMessage.required: (_) => t.common.validation.required,
    ValidationMessage.email: (_) => t.common.validation.email,
    ValidationMessage.number: (_) => t.common.validation.number,
    ValidationMessage.min: (_) => t.common.validation.number,
    ValidationMessage.max: (_) => t.common.validation.number,
  };

  @override
  ReactiveFormFieldState<T, String> createState() => _ReactiveAppTextFieldState<T>();
}

class _ReactiveAppTextFieldState<T> extends ReactiveFocusableFormFieldState<T, String> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    final initial = value;
    _controller = TextEditingController(text: initial ?? "");
  }

  /// reactive_forms keeps the first control when this place in the tree gets a field of another form (the next step of
  /// a wizard): the text would go to the old form and the new one would stay empty, without an error.
  @override
  void didUpdateWidget(ReactiveFormField<T, String> oldWidget) {
    super.didUpdateWidget(oldWidget);
    final next = widget.formControl;
    if (next == null || next == control) return;
    unsubscribeControl();
    control = next;
    subscribeControl();
    final text = value ?? "";
    if (text != _controller.text) _controller.text = text;
  }

  @override
  void onControlValueChanged(dynamic value) {
    final text = value == null ? "" : value.toString();
    if (text != _controller.text) {
      _controller.value = _controller.value.copyWith(
        text: text,
        selection: TextSelection.collapsed(offset: text.length),
        composing: TextRange.empty,
      );
    }
    super.onControlValueChanged(value);
  }

  @override
  ControlValueAccessor<T, String> selectValueAccessor() => switch (control) {
    FormControl<int>() => IntValueAccessor() as ControlValueAccessor<T, String>,
    FormControl<double>() => _DecimalCommaAccessor() as ControlValueAccessor<T, String>,
    _ => super.selectValueAccessor(),
  };

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}

/// Doubles typed the Polish way ("2,5").
class _DecimalCommaAccessor extends ControlValueAccessor<double, String> {
  @override
  String? modelToViewValue(double? modelValue) {
    if (modelValue == null) return null;
    final text = modelValue == modelValue.roundToDouble() ? modelValue.toInt().toString() : modelValue.toString();
    return text.replaceAll(".", ",");
  }

  @override
  double? viewToModelValue(String? viewValue) =>
      viewValue == null || viewValue.trim().isEmpty ? null : double.tryParse(viewValue.trim().replaceAll(",", "."));
}
