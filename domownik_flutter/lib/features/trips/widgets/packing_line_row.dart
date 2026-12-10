import "package:flutter/widgets.dart";
import "package:gap/gap.dart";

import "../../../config/spacing_config.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../widgets/app_checkbox.dart";
import "../../../widgets/app_shapes.dart";
import "../../../widgets/pressable.dart";
import "../utils/packing.dart";
import "../utils/trip_labels.dart";

/// A line of a packing list: packed or not, name, quantity, why that many and, for a diabetes supply, what is short.
/// Without [onPacked] the line is someone else's and only shown.
class PackingLineRow extends StatelessWidget {
  const PackingLineRow({required this.line, required this.onTap, required this.onPacked, super.key});

  final PackingLine line;
  final VoidCallback? onTap;
  final ValueChanged<bool>? onPacked;

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final warning = supplyWarning(line);
    final muted = line.skipped || line.packed;
    final nameStyle = context.typo.body.copyWith(
      color: muted ? c.inkMuted : null,
      decoration: line.skipped ? TextDecoration.lineThrough : null,
    );
    final onPacked = this.onPacked;
    return Pressable(
      onTap: onTap,
      shape: AppShapes.rounded(AppRadius.sm),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSizes.row),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
          child: Row(
            children: [
              if (onPacked != null && !line.skipped)
                AppCheckbox(value: line.packed, onChanged: onPacked, semanticLabel: line.name)
              else
                SizedBox.square(
                  dimension: AppSizes.tap,
                  child: Icon(
                    line.packed ? AppIcons.checkCircle : AppIcons.circle,
                    size: AppSizes.icon,
                    color: c.inkMuted,
                  ),
                ),
              const Gap(AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(line.name, style: nameStyle),
                    Text(reasonLabel(line), style: context.typo.caption.copyWith(color: c.inkMuted)),
                    if (warning != null) Text(warning, style: context.typo.caption.copyWith(color: c.warning)),
                  ],
                ),
              ),
              const Gap(AppSpacing.sm),
              Text("× ${line.quantity}", style: context.typo.bodyStrong.copyWith(color: muted ? c.inkMuted : null)),
            ],
          ),
        ),
      ),
    );
  }
}
