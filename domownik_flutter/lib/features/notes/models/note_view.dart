import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";

/// A note with its checklist, the points in the order they were added, and how many files it keeps.
typedef NoteView = ({Note note, IList<NoteItem> items, int files});
