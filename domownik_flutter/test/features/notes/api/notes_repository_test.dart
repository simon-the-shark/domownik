import "package:domownik/features/notes/api/notes_provider.dart";
import "package:domownik/features/notes/api/notes_repository.dart";
import "package:domownik/features/search/api/search_results_provider.dart";
import "package:domownik/features/search/models/search_hit.dart";
import "package:domownik_client/domownik_client.dart";
import "package:flutter_test/flutter_test.dart";

import "../../../testing/create_container.dart";
import "../../../testing/eventually.dart";
import "../../../testing/fake_household.dart";

void main() {
  test("pinning from a screen that shows an older note keeps what changed since", () async {
    final fake = await FakeHousehold.create();
    final repository = fake.container().read(notesRepositoryProvider.notifier);
    final now = DateTime.utc(2026, 12, 21);
    final seen = await repository.save(Note(title: "Kody", updatedAt: now, createdAt: now));
    await repository.save(seen.copyWith(body: "Brama 1234"), before: seen);
    await repository.change(seen, (stored) => stored.copyWith(pinned: true));
    // A second tap before the screen caught up: the same row, the other way round.
    await repository.change(seen, (stored) => stored.copyWith(pinned: false));

    final stored = (await Note.db.find(fake.session)).single;
    expect(stored.body, "Brama 1234");
    expect(stored.pinned, isFalse);
  });

  test(
    "notes keep a checklist, pinned ones come first and a deleted one comes back with its points and files",
    () async {
      final fake = await FakeHousehold.create();
      final container = fake.container();
      container.listen(notesProvider, (_, _) {});
      final repository = container.read(notesRepositoryProvider.notifier);
      final now = DateTime.utc(2026, 12, 21);

      final codes = await repository.save(Note(title: "Kody", body: "Brama 1234", updatedAt: now, createdAt: now));
      expect(codes.memberId, fake.me.id, reason: "written by me");
      final bathroom = await repository.save(Note(title: "Do łazienki", updatedAt: now, createdAt: now));
      await repository.addItem(bathroom, "Ręczniki");
      await repository.addItem(bathroom, "Mydło");

      List<String> titles() => [...?container.read(notesProvider).value?.map((view) => view.note.title)];
      await eventually(() => expect(titles(), ["Do łazienki", "Kody"]));

      await repository.save(codes.copyWith(pinned: true, onToday: true));
      await eventually(() => expect(titles(), ["Kody", "Do łazienki"]));
      expect((await container.read(todayNotesProvider.future)).single.note.title, "Kody");

      final towels = (await container.read(noteProvider(bathroom.id.toString()).future))!.items.first;
      await repository.setDone(bathroom, towels, done: true);
      final cleared = await repository.clearDone(bathroom);
      expect(cleared.single.text, "Ręczniki");
      expect((await NoteItem.db.find(fake.session)).single.text, "Mydło");

      final search = searchResultsProvider("mydło");
      final hits = await readAsync(container, search, container.read(search.future));
      expect(hits.map((hit) => (hit.kind, hit.title)), [(SearchKind.note, "Do łazienki")]);

      await Attachment.db.insertRow(
        fake.session,
        Attachment(
          ownerKind: AttachmentOwner.note,
          ownerId: bathroom.id!,
          storagePath: "space/plan.jpg",
          fileName: "plan.jpg",
          mimeType: "image/jpeg",
          sizeBytes: 3,
          createdAt: now,
        ),
      );

      final (:items, :files) = await repository.delete(bathroom);
      expect(await Note.db.count(fake.session), 1);
      expect(await NoteItem.db.count(fake.session), 0);
      expect(await Attachment.db.count(fake.session), 0, reason: "the note's files go with it");
      await repository.restore(bathroom, items, files);
      expect(await NoteItem.db.count(fake.session), 1);
      expect(
        (await Attachment.db.find(fake.session)).single.ownerId,
        bathroom.id,
        reason: "undo brings the files back",
      );
    },
  );
}
