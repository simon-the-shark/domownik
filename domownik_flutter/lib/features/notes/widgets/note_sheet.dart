import "dart:async";

import "package:clock/clock.dart";
import "package:domownik_client/domownik_client.dart";
import "package:flutter/services.dart";
import "package:flutter/widgets.dart";
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:reactive_forms/reactive_forms.dart";

import "../../../config/spacing_config.dart";
import "../../../hooks/use_form_group.dart";
import "../../../i18n/strings.g.dart";
import "../../../widgets/app_button.dart";
import "../../../widgets/reactive_app_text_field.dart";
import "../api/notes_repository.dart";
import "../models/note_form.dart";

/// Write a new note or change one: its title and text. The checklist is edited on the note itself.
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

    Future<void> save() async {
      if (!form.form.valid) {
        form.form.markAllAsTouched();
        return;
      }
      final model = form.model;
      final body = model.body.trim();
      final now = clock.now().toUtc();
      final row = (note ?? Note(title: "", updatedAt: now, createdAt: now)).copyWith(
        title: model.title.trim(),
        body: body.isEmpty ? null : body,
      );
      final saved = await ref.read(notesRepositoryProvider.notifier).save(row);
      if (!context.mounted) return;
      Navigator.of(context).pop();
      onSaved(saved);
    }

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
            AppButton(label: context.t.common.save, onPressed: () => unawaited(save())),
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
