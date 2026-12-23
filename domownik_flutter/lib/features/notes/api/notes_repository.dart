import "package:clock/clock.dart";
import "package:domownik_client/domownik_client.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";
import "package:serverpod_database/serverpod_database.dart" show Transaction;
import "package:serverpod_offline_sync_client/serverpod_offline_sync_client.dart" show OfflineSyncDatabaseSession;

import "../../../providers/attachments_provider.dart";
import "../../../providers/household_provider.dart";
import "../../../utils/store_changes.dart";

part "notes_repository.g.dart";

/// Writes notes and their checklists. Reading goes through `notes_provider.dart`.
@Riverpod(keepAlive: true)
class NotesRepository extends _$NotesRepository {
  @override
  void build() {}

  /// Inserts a new note (no id, written by me) or stores what changed in an existing one since [before], the row it was
  /// made from.
  Future<Note> save(Note note, {Note? before}) => writeInHousehold(ref, (session, transaction) async {
    final now = clock.now().toUtc();
    if (note.id != null) {
      return note.copyWith(updatedAt: now).storeChanges(session, since: before, transaction: transaction);
    }
    final me = await myMemberId(ref, session, transaction: transaction);
    return Note.db.insertRow(
      session,
      note.copyWith(memberId: me, createdAt: now, updatedAt: now),
      transaction: transaction,
    );
  });

  /// Changes one thing about the note as it is stored now (pinned, shown on Dziś).
  Future<void> change(Note note, Note Function(Note stored) change) => writeInHousehold(
    ref,
    (session, transaction) => note.changeStored(
      session,
      (stored) => change(stored).copyWith(updatedAt: clock.now().toUtc()),
      transaction: transaction,
    ),
  );

  /// Deletes the note with its checklist and files; returns them for [restore].
  Future<({List<NoteItem> items, List<Attachment> files})> delete(Note note) async {
    final id = note.id;
    final files = id == null ? const <Attachment>[] : await ref.read(attachmentWriterProvider.notifier).deleteOwned(id);
    final items = await writeInHousehold(ref, (session, transaction) async {
      final items = await NoteItem.db.find(session, where: (t) => t.noteId.equals(note.id), transaction: transaction);
      await NoteItem.db.delete(session, items, transaction: transaction);
      await Note.db.deleteRow(session, note, transaction: transaction);
      return items;
    });
    return (items: items, files: files);
  }

  /// Puts a deleted note back (same id) with its [items] and [files].
  Future<void> restore(Note note, List<NoteItem> items, [List<Attachment> files = const []]) async {
    await writeInHousehold(ref, (session, transaction) async {
      await Note.db.insertRow(session, note, transaction: transaction);
      await NoteItem.db.insert(session, items, transaction: transaction);
    });
    await ref.read(attachmentWriterProvider.notifier).restoreOwned(files);
  }

  /// Adds a point at the end of the note's checklist.
  Future<void> addItem(Note note, String text) => writeInHousehold(ref, (session, transaction) async {
    final now = clock.now().toUtc();
    await NoteItem.db.insertRow(
      session,
      NoteItem(noteId: note.id!, text: text, createdAt: now),
      transaction: transaction,
    );
    await _touch(session, note, transaction);
  });

  Future<void> setDone(Note note, NoteItem item, {required bool done}) =>
      writeInHousehold(ref, (session, transaction) async {
        await item.changeStored(session, (stored) => stored.copyWith(done: done), transaction: transaction);
        await _touch(session, note, transaction);
      });

  Future<void> deleteItem(Note note, NoteItem item) => writeInHousehold(ref, (session, transaction) async {
    await NoteItem.db.deleteRow(session, item, transaction: transaction);
    await _touch(session, note, transaction);
  });

  /// Removes the ticked points; returns them for [restoreItems].
  Future<List<NoteItem>> clearDone(Note note) => writeInHousehold(ref, (session, transaction) async {
    final done = await NoteItem.db.find(
      session,
      where: (t) => t.noteId.equals(note.id) & t.done.equals(true),
      transaction: transaction,
    );
    await NoteItem.db.delete(session, done, transaction: transaction);
    await _touch(session, note, transaction);
    return done;
  });

  Future<void> restoreItems(List<NoteItem> items) =>
      writeInHousehold(ref, (session, transaction) => NoteItem.db.insert(session, items, transaction: transaction));

  /// A change to the checklist counts as a change to the note: it moves up the list.
  Future<void> _touch(OfflineSyncDatabaseSession session, Note note, Transaction transaction) =>
      note.changeStored(session, (stored) => stored.copyWith(updatedAt: clock.now().toUtc()), transaction: transaction);
}
