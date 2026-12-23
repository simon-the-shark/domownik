import "package:domownik_client/domownik_client.dart";

/// The line the server puts in the notes of a meeting from ToMojDom (`ApartmentTexts.fromTomojdom` there). Google
/// Calendar may hand the notes back as HTML, so the line can also end with a tag.
final _mark = RegExp(r"(?:^|\n|(?<=>))[ \t]*Z ToMojDom[ \t]*(?=$|\n|<)");

/// Whether the event is a meeting of the housing community. The server keeps it as ToMojDom has it, so it is only
/// shown, not edited. After disconnecting ToMojDom it becomes an ordinary event.
bool isTomojdomMeeting(CalendarEvent event) => _mark.hasMatch(event.notes ?? "");

/// The meeting's notes without the line that marks it; null when nothing else is there.
String? meetingNotes(CalendarEvent event) {
  final notes = (event.notes ?? "").replaceFirst(_mark, "").trim();
  return notes.isEmpty ? null : notes;
}
