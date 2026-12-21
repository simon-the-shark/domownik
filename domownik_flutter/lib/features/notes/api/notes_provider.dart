import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";

import "../../../providers/sync_session_provider.dart";
import "../models/note_view.dart";

part "notes_provider.g.dart";

/// Every note with its checklist and number of files: pinned ones first, then the most recently changed.
@riverpod
Stream<IList<NoteView>> notes(Ref ref) async* {
  final session = await ref.watch(syncSessionProvider.future);
  yield* Note.db.watch(session, orderBy: (t) => t.updatedAt, alsoTriggerOnTables: [NoteItem.t, Attachment.t]).asyncMap((
    notes,
  ) async {
    final items = <UuidValue, List<NoteItem>>{};
    for (final item in await NoteItem.db.find(session, orderBy: (t) => t.createdAt)) {
      (items[item.noteId] ??= []).add(item);
    }
    final files = <UuidValue, int>{};
    for (final file in await Attachment.db.find(session, where: (t) => t.ownerKind.equals(AttachmentOwner.note))) {
      files[file.ownerId] = (files[file.ownerId] ?? 0) + 1;
    }
    final views = [
      for (final note in notes.reversed)
        (note: note, items: (items[note.id] ?? const <NoteItem>[]).toIList(), files: files[note.id] ?? 0),
    ];
    // A stable sort keeps the newest first within pinned and the rest.
    final pinned = views.where((view) => view.note.pinned);
    final rest = views.where((view) => !view.note.pinned);
    return [...pinned, ...rest].toIList();
  });
}

/// The note with [id], or null when it is gone.
@riverpod
Future<NoteView?> note(Ref ref, String id) async {
  final all = await ref.watch(notesProvider.future);
  return all.where((view) => view.note.id.toString() == id).firstOrNull;
}

/// The notes shown on Dziś.
@riverpod
Future<IList<NoteView>> todayNotes(Ref ref) async {
  final all = await ref.watch(notesProvider.future);
  return all.where((view) => view.note.onToday).toIList();
}
