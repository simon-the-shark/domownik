import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:gap/gap.dart";

import "../../../config/spacing_config.dart";
import "../../../i18n/strings.g.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../widgets/app_button.dart";
import "../../../widgets/app_icon_button.dart";
import "../utils/packing.dart";
import "../utils/trip_labels.dart";

/// One line of my list: how many, leave it out (or take it after all), delete an item added by hand.
class LineSheet extends HookWidget {
  const LineSheet({
    required this.line,
    required this.onQuantity,
    required this.onSkipped,
    required this.onReset,
    required this.onDelete,
    super.key,
  });

  final PackingLine line;
  final ValueChanged<int> onQuantity;
  final ValueChanged<bool> onSkipped;

  /// Back to the worked-out quantity; null when it was not changed.
  final VoidCallback? onReset;

  /// Only for an item added by hand.
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final quantity = useState(line.quantity);
    final onReset = this.onReset;
    final onDelete = this.onDelete;

    void close(VoidCallback action) {
      Navigator.of(context).pop();
      action();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(reasonLabel(line), style: context.typo.secondary),
        const Gap(AppSpacing.md),
        Text(t.trips.line.quantity, style: context.typo.secondary),
        Row(
          children: [
            AppIconButton(
              icon: AppIcons.minus,
              tooltip: t.trips.line.less,
              onPressed: quantity.value > 1 ? () => quantity.value-- : null,
            ),
            Expanded(
              child: Text("${quantity.value}", style: context.typo.title, textAlign: TextAlign.center),
            ),
            AppIconButton(icon: AppIcons.plus, tooltip: t.trips.line.more, onPressed: () => quantity.value++),
          ],
        ),
        const Gap(AppSpacing.md),
        AppButton(
          label: t.common.save,
          onPressed: () => close(() {
            if (quantity.value != line.quantity) onQuantity(quantity.value);
          }),
        ),
        const Gap(AppSpacing.sm),
        if (onReset != null)
          AppButton(
            label: t.trips.line.reset(n: line.computed),
            variant: AppButtonVariant.text,
            onPressed: () => close(onReset),
          ),
        if (onDelete != null)
          AppButton(label: t.trips.line.delete, variant: AppButtonVariant.text, onPressed: () => close(onDelete))
        else
          AppButton(
            label: line.skipped ? t.trips.line.take : t.trips.line.skip,
            variant: AppButtonVariant.outlined,
            onPressed: () => close(() => onSkipped(!line.skipped)),
          ),
      ],
    );
  }
}
