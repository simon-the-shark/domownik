import "dart:async";

import "package:domownik_client/domownik_client.dart";
import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";

import "../../../core/photo_taker.dart";
import "../../../hooks/use_photo_reading.dart";
import "../../../i18n/strings.g.dart";
import "../../../models/pending_attachment.dart";
import "../../../providers/household_provider.dart";
import "../../../utils/dates.dart";
import "../../../utils/deadline_labels.dart";
import "use_deadline_form.dart";

/// Fills the deadline form from a photo of the document: [photo], taken before the form opened, right away, and those
/// taken with `scan` (null where there is no camera), which are attached, too.
({PhotoReader reader, VoidCallback? scan}) useDocumentPhoto(
  WidgetRef ref,
  DeadlineEditing editing, {
  required PendingAttachment? photo,
}) {
  final camera = ref.watch(photoTakerProvider);
  final reader = usePhotoReading(ref);
  final members = ref.watch(householdStateProvider).value?.members;
  // The form and the people on screen now, for the photo's reading that comes later.
  final shown = useRef(editing)..value = editing;
  final people = useRef(members)..value = members;

  void read(PendingAttachment file) {
    final t = ref.context.t.deadlines.sheet;
    final DeadlineEditing(:form, :due, :whose) = editing;
    reader.start<DocumentReading>(
      read: (assistant) async {
        final household = await ref.read(householdStateProvider.future);
        return assistant.document(file, people: [for (final member in household.members) member.name]);
      },
      fields: [
        // Before the category, which names a deadline that has no name yet.
        (
          label: t.titleLabel,
          current: () => form.titleControl.value,
          fill: (document) => _put(document.title, (title) => form.titleControl.value = title),
        ),
        (
          label: t.typeLabel,
          current: () => shown.value.picked,
          fill: (document) {
            final kind = document.type == null ? null : canonicalDeadlineKind(document.type!);
            final match = kind == null
                ? null
                : shown.value.categories.where((category) => category.kind == kind).firstOrNull;
            return _put(match, shown.value.pickCategory);
          },
        ),
        (
          label: t.dueLabel,
          current: () => due.value,
          fill: (document) => _put(document.dueOn, (day) => due.value = readDay(day)),
        ),
        (
          label: t.whoLabel,
          current: () => whose.value,
          fill: (document) {
            final named = people.value?.where((member) => member.name == document.person).toList() ?? const [];
            // Two people with the same name: the person picks.
            return _put(named.length == 1 ? named.single.id : null, (id) => whose.value = id);
          },
        ),
        (
          label: t.notesLabel,
          current: () => form.notesControl.value,
          fill: (document) => _put(document.notes, (notes) => form.notesControl.value = notes),
        ),
      ],
    );
  }

  Future<void> scan() async {
    final file = await camera.take();
    if (file == null || !ref.context.mounted) return;
    editing.pending.value = [...editing.pending.value, file];
    read(file);
  }

  useEffect(() {
    if (photo != null) WidgetsBinding.instance.addPostFrameCallback((_) => read(photo));
    return null;
  }, const []);

  return (reader: reader, scan: camera.isSupported ? () => unawaited(scan()) : null);
}

/// Puts what the photo gave into the form; false when it gave nothing.
bool _put<T extends Object>(T? found, ValueChanged<T> fill) {
  if (found == null) return false;
  fill(found);
  return true;
}
