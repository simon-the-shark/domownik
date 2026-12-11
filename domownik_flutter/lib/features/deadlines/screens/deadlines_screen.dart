import "dart:async";

import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:skeletonizer/skeletonizer.dart";

import "../../../config/spacing_config.dart";
import "../../../hooks/use_photo_on_open.dart";
import "../../../i18n/strings.g.dart";
import "../../../models/deadline_category_info.dart";
import "../../../models/pending_attachment.dart";
import "../../../providers/active_deadlines_provider.dart";
import "../../../providers/deadline_categories_provider.dart";
import "../../../providers/household_provider.dart";
import "../../../providers/inbox_provider.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/dates.dart";
import "../../../utils/deadline_labels.dart";
import "../../../widgets/app_button.dart";
import "../../../widgets/app_card.dart";
import "../../../widgets/app_chip.dart";
import "../../../widgets/app_icon_button.dart";
import "../../../widgets/app_screen.dart";
import "../../../widgets/app_sheet.dart";
import "../../../widgets/empty_state.dart";
import "../../../widgets/error_view.dart";
import "../../../widgets/undo_snackbar.dart";
import "../api/deadlines_repository.dart";
import "../utils/deadline_rules.dart";
import "../utils/document_text.dart";
import "../utils/seasonal_templates.dart";
import "../widgets/deadline_row.dart";
import "../widgets/deadline_sheet.dart";
import "../widgets/reminder_settings_sheet.dart";
import "deadlines_screen_fixtures.dart";

/// The deadline safe: a timeline of what's coming, the next 7 days first.
class DeadlinesScreen extends HookConsumerWidget {
  const DeadlinesScreen({required this.onBack, this.scanOnOpen = false, this.inboxId, super.key});

  final VoidCallback onBack;

  /// Start with a new deadline filled from a document photo (the camera button).
  final bool scanOnOpen;

  /// Start with a new deadline filled from this household e-mail message.
  final String? inboxId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final household = ref.watch(householdStateProvider).value;
    final repository = ref.watch(deadlinesRepositoryProvider.notifier);
    final deadlines = ref.watch(activeDeadlinesProvider);
    final categories = ref.watch(deadlineCategoriesProvider).value ?? const IListConst<DeadlineCategoryInfo>([]);

    void open(Deadline? deadline, {DocumentScan? scan, PendingAttachment? photo, InboxDocument? inbox}) => unawaited(
      showAppSheet<void>(
        context,
        title: deadline == null ? t.deadlines.sheet.newTitle : t.deadlines.sheet.editTitle,
        builder: (_) => DeadlineSheet(
          deadline: deadline,
          scan: scan,
          photo: photo,
          inbox: inbox,
          household: household,
          onDeleted: (deleted, files) {
            if (!context.mounted) return;
            showUndoSnackbar(
              context,
              message: t.common.deleted(name: deleted.title),
              onUndo: () => unawaited(repository.restore(deleted, files)),
            );
          },
        ),
      ),
    );

    useEffect(() {
      final id = inboxId;
      if (id == null) return null;
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        final document = await ref.read(inboxDocumentProvider(id).future);
        if (document != null && context.mounted) {
          open(null, scan: (type: document.deadlineType, due: document.dueOn), inbox: document);
        }
      });
      return null;
    }, [inboxId]);

    usePhotoOnOpen(
      ref,
      enabled: scanOnOpen,
      onPhoto: (photo) => open(null, scan: parseDocument(photo.text), photo: photo.file),
    );

    Future<void> done(Deadline deadline) async {
      final next = await repository.markDone(deadline);
      if (!context.mounted) return;
      showUndoSnackbar(
        context,
        message: next == null ? t.deadlines.done : t.deadlines.doneNext(day: formatDay(readDay(next.dueOn))),
        onUndo: () => unawaited(repository.undoDone(deadline, next)),
      );
    }

    List<Widget> timeline(List<Deadline> items, {required bool interactive}) => [
      for (final group in DeadlineGroup.values)
        if (items.where((deadline) => deadlineGroup(deadline) == group).toList() case final inGroup
            when inGroup.isNotEmpty) ...[
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: Text(
                switch (group) {
                  DeadlineGroup.week => t.deadlines.groups.week,
                  DeadlineGroup.soon => t.deadlines.groups.soon,
                  DeadlineGroup.later => t.deadlines.groups.later,
                }.toUpperCase(),
                style: context.typo.caption.copyWith(color: context.appColors.inkMuted),
              ),
            ),
          ),
          SliverList.list(
            children: [
              for (final deadline in inGroup)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: DeadlineRow(
                    deadline: deadline,
                    category: deadlineCategoryOf(deadline, categories),
                    household: household,
                    onTap: interactive ? () => open(deadline) : () {},
                    onDone: interactive ? () => unawaited(done(deadline)) : () {},
                  ),
                ),
            ],
          ),
          const SliverGap(AppSpacing.md),
        ],
    ];

    final active = deadlines.value;
    return AppScreen(
      title: t.deadlines.title,
      subtitle: active == null ? null : t.deadlines.subtitle(n: active.length),
      leading: AppIconButton(icon: AppIcons.caretLeft, tooltip: t.common.back, onPressed: onBack),
      trailing: [
        AppIconButton(
          icon: AppIcons.bell,
          tooltip: t.deadlines.reminders.button,
          onPressed: () => unawaited(
            showAppSheet<void>(
              context,
              title: t.deadlines.reminders.title,
              builder: (_) => const ReminderSettingsSheet(),
            ),
          ),
        ),
        AppIconButton(icon: AppIcons.plus, tooltip: t.deadlines.add, onPressed: () => open(null)),
      ],
      slivers: [
        for (final deadline in active ?? const <Deadline>[])
          if (deadline.deletedInGoogleAt != null) ...[
            SliverToBoxAdapter(
              child: _DeletedInGoogle(
                deadline: deadline,
                onAnswer: (keep) => unawaited(repository.resolveDeletedInGoogle(deadline, keep: keep)),
              ),
            ),
            const SliverGap(AppSpacing.sm),
          ],
        ...switch (deadlines) {
          AsyncError(:final error, :final stackTrace) => [
            SliverToBoxAdapter(child: ErrorView(error, stackTrace: stackTrace)),
          ],
          AsyncData(:final value) when value.isEmpty => [
            SliverToBoxAdapter(
              child: EmptyState(
                message: t.deadlines.empty,
                icon: AppIcons.shieldCheck,
                actionLabel: t.deadlines.add,
                onAction: () => open(null),
              ),
            ),
          ],
          AsyncData(:final value) => timeline(value.toList(), interactive: true),
          _ => [
            Skeletonizer.sliver(
              child: SliverMainAxisGroup(slivers: timeline(deadlinesScreenFixture, interactive: false)),
            ),
          ],
        },
        SliverToBoxAdapter(
          child: _Templates(
            existing: {for (final deadline in active ?? const <Deadline>[]) deadline.title},
            onAdd: (template) => unawaited(
              repository.save(
                Deadline(
                  title: template.title,
                  type: template.type,
                  dueOn: template.dueOn,
                  repeat: DeadlineRepeat.yearly,
                  notes: t.deadlines.templates.badge,
                  createdAt: template.dueOn,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Templates extends StatelessWidget {
  const _Templates({required this.existing, required this.onAdd});

  final Set<String> existing;
  final ValueChanged<SeasonalTemplate> onAdd;

  @override
  Widget build(BuildContext context) {
    final t = context.t.deadlines.templates;
    final templates = seasonalTemplates().where((template) => !existing.contains(template.title)).toList();
    if (templates.isEmpty) return const SizedBox.shrink();
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(t.title, style: context.typo.section),
          Text(t.hint, style: context.typo.secondary),
          const Gap(AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              for (final template in templates)
                AppChip(
                  label: "${template.title} · ${formatDay(readDay(template.dueOn))}",
                  icon: AppIcons.plus,
                  selected: false,
                  onTap: () => onAdd(template),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// A deadline whose event was deleted in Google: kept until someone confirms, so a slip in Google can't empty the
/// safe.
class _DeletedInGoogle extends StatelessWidget {
  const _DeletedInGoogle({required this.deadline, required this.onAnswer});

  final Deadline deadline;
  final ValueChanged<bool> onAnswer;

  @override
  Widget build(BuildContext context) {
    final t = context.t.deadlines.deletedInGoogle;
    return AppCard(
      color: context.appColors.mustardSoft,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            t.message(title: deadline.title),
            style: context.typo.body.copyWith(color: context.appColors.onMustardSoft),
          ),
          const Gap(AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            children: [
              AppButton(
                label: t.keep,
                size: AppButtonSize.small,
                variant: AppButtonVariant.soft,
                onPressed: () => onAnswer(true),
              ),
              AppButton(
                label: t.delete,
                size: AppButtonSize.small,
                variant: AppButtonVariant.text,
                onPressed: () => onAnswer(false),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
