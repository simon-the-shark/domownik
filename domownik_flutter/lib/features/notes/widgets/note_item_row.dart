import "package:domownik_client/domownik_client.dart";
import "package:flutter/widgets.dart";
import "package:gap/gap.dart";

import "../../../config/spacing_config.dart";
import "../../../i18n/strings.g.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../widgets/app_checkbox.dart";
import "../../../widgets/app_icon_button.dart";

/// One point of a note's checklist: tick it off or delete it.
class NoteItemRow extends StatelessWidget {
  const NoteItemRow({required this.item, required this.onDone, required this.onDelete, super.key});

  final NoteItem item;
  final ValueChanged<bool> onDone;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: AppSizes.row),
      child: Row(
        children: [
          AppCheckbox(value: item.done, onChanged: onDone, semanticLabel: item.text),
          const Gap(AppSpacing.sm),
          Expanded(
            child: Text(
              item.text,
              style: context.typo.body.copyWith(
                color: item.done ? c.inkMuted : null,
                decoration: item.done ? TextDecoration.lineThrough : null,
              ),
            ),
          ),
          AppIconButton(
            icon: AppIcons.x,
            tooltip: context.t.notes.deleteItem(text: item.text),
            color: c.inkMuted,
            onPressed: onDelete,
          ),
        ],
      ),
    );
  }
}
