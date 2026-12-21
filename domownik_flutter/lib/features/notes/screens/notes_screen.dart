import "dart:async";

import "package:flutter/widgets.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:skeletonizer/skeletonizer.dart";

import "../../../config/spacing_config.dart";
import "../../../i18n/strings.g.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../widgets/app_icon_button.dart";
import "../../../widgets/app_screen.dart";
import "../../../widgets/app_sheet.dart";
import "../../../widgets/empty_state.dart";
import "../../../widgets/error_view.dart";
import "../api/notes_provider.dart";
import "../models/note_view.dart";
import "../widgets/note_card.dart";
import "../widgets/note_sheet.dart";
import "notes_screen_fixtures.dart";

/// The household's notes: pinned ones on top, then the most recently changed.
class NotesScreen extends ConsumerWidget {
  const NotesScreen({required this.onBack, required this.onOpenNote, super.key});

  final VoidCallback onBack;
  final ValueChanged<String> onOpenNote;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.notes;

    void add() => unawaited(
      showAppSheet<void>(
        context,
        title: t.sheet.newTitle,
        builder: (_) => NoteSheet(note: null, onSaved: (note) => onOpenNote(note.id.toString())),
      ),
    );

    List<Widget> list(List<NoteView> views, {required bool interactive}) {
      final pinned = views.where((view) => view.note.pinned).toList();
      final others = views.where((view) => !view.note.pinned).toList();
      Widget card(NoteView view) => Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
        child: NoteCard(view: view, onTap: interactive ? () => onOpenNote(view.note.id.toString()) : () {}),
      );
      return [
        if (pinned.isNotEmpty) ...[
          _Header(t.pinnedSection),
          SliverList.list(children: [for (final view in pinned) card(view)]),
          if (others.isNotEmpty) _Header(t.othersSection),
        ],
        SliverList.list(children: [for (final view in others) card(view)]),
      ];
    }

    return AppScreen(
      title: t.title,
      leading: AppIconButton(icon: AppIcons.caretLeft, tooltip: context.t.common.back, onPressed: onBack),
      trailing: [AppIconButton(icon: AppIcons.plus, tooltip: t.add, onPressed: add)],
      slivers: switch (ref.watch(notesProvider)) {
        AsyncError(:final error, :final stackTrace) => [
          SliverToBoxAdapter(child: ErrorView(error, stackTrace: stackTrace)),
        ],
        AsyncData(:final value) when value.isEmpty => [
          SliverToBoxAdapter(
            child: EmptyState(message: t.empty, icon: AppIcons.notepad, actionLabel: t.add, onAction: add),
          ),
        ],
        AsyncData(:final value) => list(value.toList(), interactive: true),
        _ => [Skeletonizer.sliver(child: SliverMainAxisGroup(slivers: list(notesScreenFixture, interactive: false)))],
      },
    );
  }
}

class _Header extends StatelessWidget {
  const _Header(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => SliverToBoxAdapter(
    child: Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Text(label.toUpperCase(), style: context.typo.caption.copyWith(color: context.appColors.inkMuted)),
    ),
  );
}
