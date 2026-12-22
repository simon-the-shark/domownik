import "dart:async";

import "package:clock/clock.dart";
import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:reactive_forms/reactive_forms.dart";

import "../../../config/spacing_config.dart";
import "../../../core/photo_taker.dart";
import "../../../hooks/use_form_group.dart";
import "../../../hooks/use_photo_reading.dart";
import "../../../hooks/use_single_run.dart";
import "../../../i18n/strings.g.dart";
import "../../../models/deadline_category_info.dart";
import "../../../models/pending_attachment.dart";
import "../../../providers/attachments_provider.dart";
import "../../../providers/deadline_categories_provider.dart";
import "../../../providers/household_provider.dart";
import "../../../providers/inbox_provider.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/dates.dart";
import "../../../utils/deadline_labels.dart";
import "../../../widgets/app_button.dart";
import "../../../widgets/app_chip.dart";
import "../../../widgets/app_date_picker.dart";
import "../../../widgets/app_sheet.dart";
import "../../../widgets/app_sheet_body.dart";
import "../../../widgets/photo_reading_card.dart";
import "../../../widgets/reactive_app_text_field.dart";
import "../../../widgets/record_attachments.dart";
import "../api/deadlines_repository.dart";
import "../models/deadline_form.dart";
import "../utils/deadline_repeat_name.dart";
import "../utils/deadline_rules.dart";
import "deadline_categories_sheet.dart";

/// Add or edit a deadline. Picking a category fills in the name while it is still empty or the previous category's
/// name, and how often it comes back until the person picks that.
class DeadlineSheet extends HookConsumerWidget {
  const DeadlineSheet({required this.deadline, required this.onDeleted, this.photo, this.inbox, super.key});

  final Deadline? deadline;

  /// A document photo taken for a new deadline (the camera button): fills the form and is attached on save.
  final PendingAttachment? photo;

  /// The household e-mail message a new deadline is made from; its files move to the deadline on save.
  final InboxDocument? inbox;
  final void Function(Deadline deadline, List<Attachment> files) onDeleted;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.deadlines.sheet;
    final deadline = this.deadline;
    final household = ref.watch(householdStateProvider).value;
    final form = DeadlineFormForm(
      useFormGroup(
        () => DeadlineFormForm.formElements(
          DeadlineForm(
            title:
                deadline?.title ??
                inbox?.title ??
                switch (inbox?.deadlineType) {
                  final proposed? => deadlineTypeName(proposed),
                  null => "",
                },
            notes: deadline?.notes ?? inbox?.subject ?? "",
          ),
        ),
      ),
      null,
      null,
    );
    final categories = ref.watch(deadlineCategoriesProvider).value ?? const IListConst<DeadlineCategoryInfo>([]);
    final visible = categories.where((category) => !category.hidden).toList();
    final initial = _initialCategory(deadline, inbox?.deadlineType, categories);
    final picked = useState<DeadlineCategoryInfo?>(null);
    final category = switch (picked.value) {
      final chosen? => visible.where((category) => category.isSameAs(chosen)).firstOrNull ?? initial,
      null => initial,
    };
    final due = useState(switch (deadline?.dueOn ?? inbox?.dueOn) {
      final day? => readDay(day),
      null => today(),
    });
    final whose = useState<UuidValue?>(deadline?.memberId);
    final pickedRepeat = useState(deadline?.repeat);
    final repeat = pickedRepeat.value ?? usualRepeat(category?.kind ?? inbox?.deadlineType);
    final camera = ref.watch(photoTakerProvider);
    final pending = useState<List<PendingAttachment>>([?photo]);
    final repository = ref.watch(deadlinesRepositoryProvider.notifier);
    final reader = usePhotoReading(ref);
    // The categories and the people on screen now, for the photo's reading that comes later.
    final shown = useRef(visible)..value = visible;
    final members = useRef(household?.members)..value = household?.members;

    void pickCategory(DeadlineCategoryInfo value) {
      final title = form.titleControl.value?.trim() ?? "";
      final proposed = inbox?.deadlineType;
      // The name filled in so far: the category's, or the message's type before the categories loaded.
      final previous = {?category?.name, if (deadline == null && proposed != null) deadlineTypeName(proposed)};
      if (title.isEmpty || previous.contains(title)) form.titleControl.value = value.name;
      picked.value = value;
    }

    Future<void> save() async {
      if (!form.form.valid) {
        form.form.markAllAsTouched();
        return;
      }
      final notes = form.model.notes.trim();
      final row =
          (deadline ??
                  Deadline(
                    title: "",
                    type: category?.type ?? DeadlineType.other,
                    dueOn: storeDay(due.value),
                    repeat: repeat,
                    createdAt: clock.now().toUtc(),
                  ))
              .copyWith(
                title: form.model.title.trim(),
                type: category?.type ?? deadline?.type ?? DeadlineType.other,
                dueOn: storeDay(due.value),
                memberId: whose.value,
                repeat: repeat,
                notes: notes.isEmpty ? null : notes,
              )
            ..categoryId = category?.id ?? (category == null ? deadline?.categoryId : null);
      final saved = await repository.save(row);
      final id = saved.id;
      if (id != null) {
        await ref
            .read(attachmentWriterProvider.notifier)
            .addPending(kind: AttachmentOwner.deadline, ownerId: id, pending: pending.value);
        if (inbox case final message?) {
          await ref.read(inboxActionsProvider.notifier).markSaved(message, kind: AttachmentOwner.deadline, savedId: id);
        }
      }
      if (context.mounted) Navigator.of(context).pop();
    }

    final saveOnce = useSingleRun(save);

    void readDocument(PendingAttachment file) => reader.start<DocumentReading>(
      read: (assistant) async {
        final household = await ref.read(householdStateProvider.future);
        return assistant.document(file, people: [for (final member in household.members) member.name]);
      },
      fields: [
        // Before the category, which names a deadline that has no name yet.
        (
          label: t.titleLabel,
          current: () => form.titleControl.value,
          fill: (document) {
            if (document.title case final title?) form.titleControl.value = title;
            return document.title != null;
          },
        ),
        (
          label: t.typeLabel,
          current: () => picked.value,
          fill: (document) {
            final kind = switch (document.type) {
              final type? => canonicalDeadlineKind(type),
              null => null,
            };
            final match = kind == null ? null : shown.value.where((category) => category.kind == kind).firstOrNull;
            if (match != null) pickCategory(match);
            return match != null;
          },
        ),
        (
          label: t.dueLabel,
          current: () => due.value,
          fill: (document) {
            if (document.dueOn case final day?) due.value = readDay(day);
            return document.dueOn != null;
          },
        ),
        (
          label: t.whoLabel,
          current: () => whose.value,
          fill: (document) {
            final named = members.value?.where((member) => member.name == document.person).toList() ?? const [];
            // Two people with the same name: the person picks.
            if (named.length != 1) return false;
            whose.value = named.single.id;
            return true;
          },
        ),
        (
          label: t.notesLabel,
          current: () => form.notesControl.value,
          fill: (document) {
            if (document.notes case final notes?) form.notesControl.value = notes;
            return document.notes != null;
          },
        ),
      ],
    );

    Future<void> scanDocument() async {
      final file = await camera.take();
      if (file == null || !context.mounted) return;
      pending.value = [...pending.value, file];
      readDocument(file);
    }

    useEffect(() {
      if (photo case final file?) WidgetsBinding.instance.addPostFrameCallback((_) => readDocument(file));
      return null;
    }, const []);

    final me = household?.me;
    return AppSheetBody(
      footer: AppButton(label: context.t.common.save, expand: true, onPressed: () => unawaited(saveOnce())),
      child: ReactiveForm(
        formGroup: form.form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            PhotoReadingCard(reading: reader.state, onRetry: reader.retry),
            if (deadline == null && camera.isSupported) ...[
              AppButton(
                label: t.scan,
                icon: AppIcons.camera,
                variant: AppButtonVariant.soft,
                expand: true,
                onPressed: () => unawaited(scanDocument()),
              ),
              const Gap(AppSpacing.md),
            ],
            Text(t.typeLabel, style: context.typo.secondary),
            const Gap(AppSpacing.xs),
            _CategoryChips(categories: visible, selected: category, onPick: pickCategory),
            const Gap(AppSpacing.md),
            ReactiveAppTextField<String>(formControl: form.titleControl, label: t.titleLabel, hint: t.titleHint),
            const Gap(AppSpacing.md),
            Text(t.dueLabel, style: context.typo.secondary),
            const Gap(AppSpacing.xs),
            Wrap(
              children: [
                AppChip(
                  label: formatDay(due.value),
                  icon: AppIcons.calendarBlank,
                  selected: true,
                  onTap: () => unawaited(
                    showAppDatePicker(context, initial: due.value).then((day) {
                      if (day != null) due.value = day;
                    }),
                  ),
                ),
              ],
            ),
            const Gap(AppSpacing.md),
            Text(t.whoLabel, style: context.typo.secondary),
            const Gap(AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                AppChip(
                  label: context.t.common.shared,
                  icon: AppIcons.users,
                  selected: whose.value == null,
                  onTap: () => whose.value = null,
                ),
                if (me != null)
                  AppChip(label: me.name, selected: whose.value == me.id, onTap: () => whose.value = me.id),
                for (final other in household?.others ?? const IListConst<Member>([]))
                  AppChip(label: other.name, selected: whose.value == other.id, onTap: () => whose.value = other.id),
              ],
            ),
            const Gap(AppSpacing.md),
            Text(t.repeatLabel, style: context.typo.secondary),
            const Gap(AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.xs,
              children: [
                for (final value in DeadlineRepeat.values)
                  AppChip(
                    label: deadlineRepeatName(value),
                    selected: repeat == value,
                    onTap: () => pickedRepeat.value = value,
                  ),
              ],
            ),
            const Gap(AppSpacing.md),
            ReactiveAppTextField<String>(
              formControl: form.notesControl,
              label: t.notesLabel,
              hint: t.notesHint,
              maxLines: 3,
              minLines: 1,
            ),
            const Gap(AppSpacing.md),
            RecordAttachments(
              kind: AttachmentOwner.deadline,
              ownerId: deadline?.id ?? inbox?.id,
              pending: pending.value,
              onAddPending: (file) => pending.value = [...pending.value, file],
              onRemovePending: (file) => pending.value = [...pending.value]..remove(file),
            ),
            if (deadline != null) ...[
              const Gap(AppSpacing.sm),
              AppButton(
                label: context.t.common.delete,
                icon: AppIcons.trash,
                variant: AppButtonVariant.text,
                expand: true,
                onPressed: () {
                  Navigator.of(context).pop();
                  unawaited(repository.delete(deadline).then((files) => onDeleted(deadline, files)));
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// The category of the deadline being edited, the one the message's type goes to, or the first one.
DeadlineCategoryInfo? _initialCategory(
  Deadline? deadline,
  DeadlineType? proposed,
  IList<DeadlineCategoryInfo> categories,
) {
  final visible = categories.where((category) => !category.hidden);
  return switch ((deadline, proposed)) {
        (final Deadline existing, _) => deadlineCategoryOf(existing, categories),
        (null, final DeadlineType type) =>
          visible.where((category) => category.kind == canonicalDeadlineKind(type)).firstOrNull,
        _ => null,
      } ??
      visible.firstOrNull;
}

/// The categories to pick from, and a chip to edit them.
class _CategoryChips extends StatelessWidget {
  const _CategoryChips({required this.categories, required this.selected, required this.onPick});

  final List<DeadlineCategoryInfo> categories;
  final DeadlineCategoryInfo? selected;
  final ValueChanged<DeadlineCategoryInfo> onPick;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: AppSpacing.xs,
    runSpacing: AppSpacing.xs,
    children: [
      for (final value in categories)
        AppChip(
          label: value.name,
          icon: deadlineIcon(value.icon),
          selected: selected?.isSameAs(value) ?? false,
          onTap: () => onPick(value),
        ),
      AppChip(
        label: context.t.deadlines.sheet.editCategories,
        icon: AppIcons.pencilSimple,
        selected: false,
        onTap: () => unawaited(
          showAppSheet<void>(
            context,
            title: context.t.deadlines.categories.title,
            builder: (_) => const DeadlineCategoriesSheet(),
          ),
        ),
      ),
    ],
  );
}
