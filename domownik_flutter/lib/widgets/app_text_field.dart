import "package:flutter/services.dart";
import "package:gap/gap.dart";
import "package:material_ui/material_ui.dart";

import "../config/spacing_config.dart";
import "../theme/theme_context.dart";

/// Text input on `surface-sunk` with `radius-sm` corners and a label above it. Use `ReactiveAppTextField` in forms.
class AppTextField extends StatelessWidget {
  const AppTextField({
    required this.controller,
    this.label,
    this.hint,
    this.errorText,
    this.focusNode,
    this.keyboardType,
    this.textInputAction,
    this.inputFormatters,
    this.onChanged,
    this.onSubmitted,
    this.autofocus = false,
    this.obscureText = false,
    this.enabled = true,
    this.maxLines = 1,
    this.minLines,
    this.textCapitalization = TextCapitalization.sentences,
    this.autofillHints,
    this.suffix,
    this.style,
    super.key,
  });

  final TextEditingController controller;
  final String? label;
  final String? hint;
  final String? errorText;
  final FocusNode? focusNode;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final List<TextInputFormatter>? inputFormatters;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final bool autofocus;
  final bool obscureText;
  final bool enabled;
  final int? maxLines;
  final int? minLines;
  final TextCapitalization textCapitalization;
  final Iterable<String>? autofillHints;
  final Widget? suffix;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final label = this.label;
    final border = OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadius.sm), borderSide: BorderSide.none);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (label != null) ...[Text(label, style: context.typo.secondary), const Gap(AppSpacing.xs)],
        // TextField needs a Material ancestor; ours draws nothing.
        Material(
          type: MaterialType.transparency,
          child: TextField(
            controller: controller,
            focusNode: focusNode,
            keyboardType: keyboardType,
            textInputAction: textInputAction,
            inputFormatters: inputFormatters,
            onChanged: onChanged,
            onSubmitted: onSubmitted,
            autofocus: autofocus,
            obscureText: obscureText,
            enabled: enabled,
            maxLines: obscureText ? 1 : maxLines,
            minLines: minLines,
            // Focusing scrolls the label above and the error below into view too, not only the caret.
            scrollPadding: const EdgeInsets.all(AppSpacing.xxxl),
            textCapitalization: textCapitalization,
            autofillHints: autofillHints,
            style: style ?? context.typo.body,
            cursorColor: c.cobalt,
            decoration: InputDecoration(
              isDense: true,
              hintText: hint,
              hintStyle: context.typo.body.copyWith(color: c.inkMuted),
              errorText: errorText,
              errorStyle: context.typo.caption.copyWith(color: c.danger),
              filled: true,
              fillColor: c.surfaceSunk,
              contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.md),
              border: border,
              enabledBorder: border,
              disabledBorder: border,
              focusedBorder: border.copyWith(
                borderSide: BorderSide(color: c.cobalt, width: AppSizes.focusBorder),
              ),
              errorBorder: border.copyWith(
                borderSide: BorderSide(color: c.danger, width: AppSizes.focusBorder),
              ),
              focusedErrorBorder: border.copyWith(
                borderSide: BorderSide(color: c.danger, width: AppSizes.focusBorder),
              ),
              suffixIcon: suffix,
            ),
          ),
        ),
      ],
    );
  }
}
