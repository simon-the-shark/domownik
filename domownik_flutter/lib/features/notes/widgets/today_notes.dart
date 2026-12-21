import "package:flutter/widgets.dart";
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";

import "../../../config/spacing_config.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../widgets/app_card.dart";
import "../api/notes_provider.dart";
import "note_preview.dart";

/// On Dziś: the notes you chose to see there, each with what is in it. Nothing when there are none.
class TodayNotes extends ConsumerWidget {
  const TodayNotes({required this.onOpenNote, super.key});

  final ValueChanged<String> onOpenNote;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notes = ref.watch(todayNotesProvider).value;
    if (notes == null || notes.isEmpty) return const SizedBox.shrink();
    final c = context.appColors;
    return Column(
      children: [
        for (final view in notes)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: AppCard(
              color: c.mustardSoft,
              onTap: () => onOpenNote(view.note.id.toString()),
              semanticLabel: view.note.title,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(AppIcons.notepad, size: AppSizes.icon, color: c.onMustardSoft),
                  const Gap(AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(view.note.title, style: context.typo.bodyStrong.copyWith(color: c.onMustardSoft)),
                        NotePreview(view: view, color: c.onMustardSoft),
                      ],
                    ),
                  ),
                  Icon(AppIcons.caretRight, size: AppSizes.iconSmall, color: c.onMustardSoft),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
