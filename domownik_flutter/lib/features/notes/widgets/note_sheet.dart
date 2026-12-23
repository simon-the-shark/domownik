import "package:clock/clock.dart";
import "package:domownik_client/domownik_client.dart";
import "package:flutter/services.dart";
import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:reactive_forms/reactive_forms.dart";

import "../../../config/spacing_config.dart";
import "../../../hooks/use_form_group.dart";
import "../../../hooks/use_save.dart";
import "../../../i18n/strings.g.dart";
import "../../../models/pending_attachment.dart";
import "../../../providers/attachments_provider.dart";
import "../../../utils/blank_to_null.dart";
import "../../../utils/validate_form.dart";
import "../../../widgets/app_button.dart";
import "../../../widgets/reactive_app_text_field.dart";
import "../../../widgets/record_attachments.dart";
import "../api/notes_repository.dart";
import "../models/note_form.dart";

/// Write a new note or change one: its title, text and files. The checklist is edited on the note itself.
class NoteSheet extends HookConsumerWidget {
  const NoteSheet({required this.note, required this.onSaved, this.onDelete, super.key});

  /// Null for a new note.
  final Note? note;
  final ValueChanged<Note> onSaved;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.notes.sheet;
    final note = this.note;
    final form = NoteFormForm(
      useFormGroup(() => NoteFormForm.formElements(NoteForm(title: note?.title ?? "", body: note?.body ?? ""))),
      null,
      null,
    );
    final onDelete = this.onDelete;
    // Files picked for a new note wait here until it is saved and has an id; an existing note's are saved at once.
    final pending = useState<List<PendingAttachment>>([]);

    final save = useSave(() async {
      if (!validateForm(form.form)) return;
      final model = form.model;
      final now = clock.now().toUtc();
      final row = (note ?? Note(title: "", updatedAt: now, createdAt: now)).copyWith(
        title: model.title.trim(),
        body: model.body.blankToNull,
      );
      final saved = await ref.read(notesRepositoryProvider.notifier).save(row, before: note);
      if (saved.id case final id? when pending.value.isNotEmpty) {
        await ref
            .read(attachmentWriterProvider.notifier)
            .addPending(kind: AttachmentOwner.note, ownerId: id, pending: pending.value);
      }
      if (!context.mounted) return;
      Navigator.of(context).pop();
      onSaved(saved);
    });

    return SingleChildScrollView(
      child: ReactiveForm(
        formGroup: form.form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            ReactiveAppTextField<String>(
              formControl: form.titleControl,
              label: t.titleLabel,
              hint: t.titleHint,
              autofocus: note == null,
              textInputAction: TextInputAction.next,
            ),
            const Gap(AppSpacing.md),
            ReactiveAppTextField<String>(
              formControl: form.bodyControl,
              label: t.bodyLabel,
              hint: t.bodyHint,
              keyboardType: TextInputType.multiline,
              textInputAction: TextInputAction.newline,
              minLines: 3,
              maxLines: 10,
            ),
            const Gap(AppSpacing.lg),
            RecordAttachments(
              kind: AttachmentOwner.note,
              ownerId: note?.id,
              anyFile: true,
              pending: pending.value,
              onAddPending: (file) => pending.value = [...pending.value, file],
              onRemovePending: (file) => pending.value = [...pending.value]..remove(file),
            ),
            const Gap(AppSpacing.lg),
            AppButton(label: context.t.common.save, onPressed: save),
            if (onDelete != null) ...[
              const Gap(AppSpacing.sm),
              AppButton(
                label: t.delete,
                variant: AppButtonVariant.text,
                onPressed: () {
                  Navigator.of(context).pop();
                  onDelete();
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}
