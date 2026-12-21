import "package:clock/clock.dart";
import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";

import "../models/note_view.dart";

/// Fake notes rendered under the skeleton while the real ones load.
List<NoteView> get notesScreenFixture {
  final now = clock.now().toUtc();
  return [
    for (final (title, body) in [("Kody i hasła", "Brama 1234, Wi-Fi w szafce"), ("Do łazienki", "Ręczniki, mydło")])
      (
        note: Note(title: title, body: body, updatedAt: now, createdAt: now),
        items: const IListConst<NoteItem>([]),
        files: 0,
      ),
  ];
}
