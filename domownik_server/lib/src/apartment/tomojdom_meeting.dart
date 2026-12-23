import "../generated/protocol.dart";
import "apartment_texts.dart";
import "tomojdom_data.dart";

/// How long a meeting is planned in the calendar (ToMojDom gives only the start).
const meetingLength = Duration(hours: 2);

/// The start of a meeting's `TomojdomLink` key.
const meetingKeyPrefix = "meeting:";

/// The line that marks a meeting. Google Calendar may hand the notes back as HTML, so a tag can stand next to it.
final _mark = RegExp("(?:^|\\n|(?<=>))[ \\t]*${ApartmentTexts.fromTomojdom}[ \\t]*(?=\$|\\n|<)");

bool isMarkedMeeting(CalendarEvent event) => _mark.hasMatch(event.notes ?? "");

/// [onto] with what ToMojDom says about [meeting]. What the portal leaves empty stays, and so do notes people wrote
/// before meetings became read-only.
CalendarEvent meetingEvent(TomojdomMeeting meeting, {required DateTime startsAt, required CalendarEvent onto}) {
  final notes = onto.notes ?? "";
  final link = meeting.link;
  return onto.copyWith(
    title: meeting.title.isEmpty ? onto.title : meeting.title,
    startsAt: startsAt,
    endsAt: startsAt.add(meetingLength),
    allDay: false,
    place: meeting.place ?? onto.place,
    notes: [
      if (link != null && !notes.contains(link)) link,
      if (notes.isNotEmpty) notes,
      if (!isMarkedMeeting(onto)) ApartmentTexts.fromTomojdom,
    ].join("\n"),
  );
}

/// [event] without the mark: an ordinary event the household can edit.
CalendarEvent releasedMeeting(CalendarEvent event) {
  final notes = (event.notes ?? "").replaceFirst(_mark, "").trim();
  return event.copyWith()..notes = notes.isEmpty ? null : notes;
}
