import "package:domownik/features/notes/api/notes_provider.dart";
import "package:domownik/features/notes/notes.dart";
import "package:domownik/i18n/strings.g.dart";
import "package:domownik/theme/app_icons.dart";
import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter_test/flutter_test.dart";
import "package:spot/spot.dart";

import "../../../testing/fake_household.dart";
import "../../../testing/pump_app.dart";

void main() {
  final now = DateTime.utc(2026, 12, 21);

  testWidgets("shows pinned notes first with their open points and opens a note", (tester) async {
    final opened = <String>[];
    final codes = Note(
      id: UuidValue.fromString("0193f3a2-0000-7000-8000-000000000001"),
      title: "Kody",
      body: "Brama 1234",
      pinned: true,
      updatedAt: now,
      createdAt: now,
    );
    final bathroom = Note(
      id: UuidValue.fromString("0193f3a2-0000-7000-8000-000000000002"),
      title: "Do łazienki",
      updatedAt: now,
      createdAt: now,
    );
    await pumpApp(
      tester,
      NotesScreen(onBack: () {}, onOpenNote: opened.add),
      overrides: [
        ...widgetTestOverrides(),
        notesProvider.overrideWith(
          (ref) => Stream.value(
            [
              (note: codes, items: const IListConst<NoteItem>([]), files: 0),
              (
                note: bathroom,
                items: [
                  NoteItem(noteId: bathroom.id!, text: "Ręczniki", done: true, createdAt: now),
                  NoteItem(noteId: bathroom.id!, text: "Mydło", createdAt: now),
                ].lock,
                files: 2,
              ),
            ].lock,
          ),
        ),
      ],
    );

    spot<NotesScreen>().spotText(t.notes.title).existsOnce();
    spotText(t.notes.pinnedSection.toUpperCase()).existsOnce();
    spotText("Brama 1234").existsOnce();
    spotText("• Mydło").existsOnce();
    spotText("• Ręczniki").doesNotExist();
    spotText(t.notes.progress(done: 1, total: 2)).existsOnce();
    // Only the note with files shows the paperclip.
    spotIcon(AppIcons.paperclip).existsOnce();

    await act.tap(spotText("Do łazienki"));
    expect(opened, [bathroom.id.toString()]);
  });

  testWidgets("invites to write the first note", (tester) async {
    await pumpApp(
      tester,
      NotesScreen(onBack: () {}, onOpenNote: (_) {}),
      overrides: [...widgetTestOverrides(), notesProvider.overrideWith((ref) => Stream.value(const IListConst([])))],
    );

    spotText(t.notes.empty).existsOnce();
  });
}
