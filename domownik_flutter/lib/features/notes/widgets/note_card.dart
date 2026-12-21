import "package:flutter/widgets.dart";
import "package:gap/gap.dart";

import "../../../config/spacing_config.dart";
import "../../../i18n/strings.g.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../widgets/app_card.dart";
import "../models/note_view.dart";
import "note_preview.dart";

/// A note on the notes list: its title, what is in it, whether it keeps files, and whether it is pinned or on Dziś.
class NoteCard extends StatelessWidget {
  const NoteCard({required this.view, required this.onTap, super.key});

  final NoteView view;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.t.notes;
    final c = context.appColors;
    final note = view.note;
    return AppCard(
      onTap: onTap,
      semanticLabel: note.title,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(note.title, style: context.typo.bodyStrong)),
              if (view.files > 0) ...[
                const Gap(AppSpacing.xs),
                Semantics(
                  label: t.files(n: view.files),
                  child: Icon(AppIcons.paperclip, size: AppSizes.iconSmall, color: c.inkMuted),
                ),
              ],
              if (note.onToday) ...[
                const Gap(AppSpacing.xs),
                Semantics(
                  label: t.onToday,
                  child: Icon(AppIcons.house, size: AppSizes.iconSmall, color: c.cobalt),
                ),
              ],
              if (note.pinned) ...[
                const Gap(AppSpacing.xs),
                Semantics(
                  label: t.pinned,
                  child: Icon(AppIcons.pushPinFill, size: AppSizes.iconSmall, color: c.cobalt),
                ),
              ],
            ],
          ),
          const Gap(AppSpacing.xxs),
          NotePreview(view: view),
        ],
      ),
    );
  }
}
