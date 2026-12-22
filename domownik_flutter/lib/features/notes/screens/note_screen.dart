import "dart:async";

import "package:domownik_client/domownik_client.dart";
import "package:flutter/services.dart";
import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:skeletonizer/skeletonizer.dart";

import "../../../config/spacing_config.dart";
import "../../../i18n/strings.g.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../widgets/app_button.dart";
import "../../../widgets/app_card.dart";
import "../../../widgets/app_chip.dart";
import "../../../widgets/app_icon_button.dart";
import "../../../widgets/app_screen.dart";
import "../../../widgets/app_sheet.dart";
import "../../../widgets/app_text_field.dart";
import "../../../widgets/empty_state.dart";
import "../../../widgets/error_view.dart";
import "../../../widgets/record_attachments.dart";
import "../../../widgets/undo_snackbar.dart";
import "../api/notes_provider.dart";
import "../api/notes_repository.dart";
import "../models/note_view.dart";
import "../widgets/note_card.dart";
import "../widgets/note_item_row.dart";
import "../widgets/note_sheet.dart";
import "notes_screen_fixtures.dart";

/// One note: its text, whether it is pinned or on Dziś, and its checklist to tick off and add to.
class NoteScreen extends HookConsumerWidget {
  const NoteScreen({required this.id, required this.onBack, super.key});

  final String id;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final viewAsync = ref.watch(noteProvider(id));
    final view = viewAsync.value;
    final addItem = useTextEditingController();
    final addFocus = useFocusNode();
    final back = AppIconButton(icon: AppIcons.caretLeft, tooltip: t.common.back, onPressed: onBack);

    if (viewAsync case AsyncError(:final error, :final stackTrace)) {
      return AppScreen(
        title: t.notes.title,
        leading: back,
        slivers: [SliverToBoxAdapter(child: ErrorView(error, stackTrace: stackTrace))],
      );
    }
    if (view == null) {
      final loading = viewAsync.isLoading;
      final fixture = notesScreenFixture.first;
      return AppScreen(
        title: loading ? fixture.note.title : t.notes.title,
        leading: back,
        slivers: [
          SliverToBoxAdapter(
            child: loading
                ? Skeletonizer(
                    child: NoteCard(view: fixture, onTap: () {}),
                  )
                : EmptyState(message: t.notes.notFound, icon: AppIcons.notepad),
          ),
        ],
      );
    }

    final note = view.note;
    final repository = ref.watch(notesRepositoryProvider.notifier);
    return AppScreen(
      title: note.title,
      leading: back,
      trailing: [
        AppIconButton(
          icon: note.pinned ? AppIcons.pushPinFill : AppIcons.pushPin,
          tooltip: note.pinned ? t.notes.unpin : t.notes.pin,
          onPressed: () => unawaited(repository.save(note.copyWith(pinned: !note.pinned), before: note)),
        ),
        AppIconButton(
          icon: AppIcons.pencilSimple,
          tooltip: t.notes.sheet.editTitle,
          onPressed: () => _edit(context, ref, note),
        ),
      ],
      slivers: [
        if (note.body case final body?) ...[
          SliverToBoxAdapter(
            child: AppCard(
              onTap: () => _edit(context, ref, note),
              semanticLabel: t.notes.sheet.editTitle,
              child: Text(body, style: context.typo.body),
            ),
          ),
          const SliverGap(AppSpacing.md),
        ],
        SliverToBoxAdapter(
          child: Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              AppChip(
                label: t.notes.onToday,
                icon: AppIcons.house,
                selected: note.onToday,
                onTap: () => unawaited(repository.save(note.copyWith(onToday: !note.onToday), before: note)),
              ),
              AppChip(
                label: t.notes.pinned,
                icon: AppIcons.pushPin,
                selected: note.pinned,
                onTap: () => unawaited(repository.save(note.copyWith(pinned: !note.pinned), before: note)),
              ),
            ],
          ),
        ),
        const SliverGap(AppSpacing.lg),
        ..._checklist(context, ref, view),
        const SliverGap(AppSpacing.sm),
        SliverToBoxAdapter(
          child: AppTextField(
            controller: addItem,
            focusNode: addFocus,
            hint: t.notes.addItem,
            textInputAction: TextInputAction.done,
            onSubmitted: (text) {
              if (text.trim().isEmpty) return;
              addItem.clear();
              // Keep the keyboard up for the next point.
              addFocus.requestFocus();
              unawaited(repository.addItem(note, text.trim()));
            },
          ),
        ),
        const SliverGap(AppSpacing.lg),
        // The note exists on its own screen, so files are saved at once and nothing waits as pending.
        SliverToBoxAdapter(
          child: RecordAttachments(
            kind: AttachmentOwner.note,
            ownerId: note.id,
            anyFile: true,
            pending: const [],
            onAddPending: (_) {},
            onRemovePending: (_) {},
          ),
        ),
      ],
    );
  }

  List<Widget> _checklist(BuildContext context, WidgetRef ref, NoteView view) {
    if (view.items.isEmpty) return const [];
    final t = context.t.notes;
    final note = view.note;
    final repository = ref.read(notesRepositoryProvider.notifier);
    final done = view.items.where((item) => item.done).length;

    Future<void> clearDone() async {
      final removed = await repository.clearDone(note);
      if (!context.mounted || removed.isEmpty) return;
      showUndoSnackbar(
        context,
        message: t.clearedDone(n: removed.length),
        onUndo: () => unawaited(repository.restoreItems(removed)),
      );
    }

    Future<void> deleteItem(NoteItem item) async {
      await repository.deleteItem(note, item);
      if (!context.mounted) return;
      showUndoSnackbar(
        context,
        message: context.t.common.deleted(name: item.text),
        onUndo: () => unawaited(repository.restoreItems([item])),
      );
    }

    return [
      SliverToBoxAdapter(
        child: Row(
          children: [
            Expanded(child: Text(t.checklist, style: context.typo.secondary)),
            Text(
              t.progress(done: done, total: view.items.length),
              style: context.typo.secondary,
            ),
          ],
        ),
      ),
      SliverToBoxAdapter(
        child: AppCard(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
          child: Column(
            children: [
              for (final item in view.items)
                NoteItemRow(
                  key: ValueKey(item.id),
                  item: item,
                  onDone: (value) => unawaited(repository.setDone(note, item, done: value)),
                  onDelete: () => unawaited(deleteItem(item)),
                ),
            ],
          ),
        ),
      ),
      if (done > 0) ...[
        const SliverGap(AppSpacing.xs),
        SliverToBoxAdapter(
          child: AppButton(
            label: t.clearDone,
            icon: AppIcons.trash,
            variant: AppButtonVariant.text,
            onPressed: () => unawaited(clearDone()),
          ),
        ),
      ],
    ];
  }

  void _edit(BuildContext context, WidgetRef ref, Note note) {
    final t = context.t;
    final repository = ref.read(notesRepositoryProvider.notifier);
    unawaited(
      showAppSheet<void>(
        context,
        title: t.notes.sheet.editTitle,
        builder: (_) => NoteSheet(
          note: note,
          onSaved: (_) {},
          onDelete: () async {
            final (:items, :files) = await repository.delete(note);
            if (!context.mounted) return;
            showUndoSnackbar(
              context,
              message: t.common.deleted(name: note.title),
              onUndo: () => unawaited(repository.restore(note, items, files)),
            );
            onBack();
          },
        ),
      ),
    );
  }
}
