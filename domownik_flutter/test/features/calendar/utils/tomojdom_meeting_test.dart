import "package:domownik/features/calendar/utils/tomojdom_meeting.dart";
import "package:domownik_client/domownik_client.dart";
import "package:flutter_test/flutter_test.dart";

void main() {
  CalendarEvent event(String? notes) => CalendarEvent(
    title: "Zebranie",
    startsAt: DateTime.utc(2027, 3, 10, 17),
    allDay: false,
    notes: notes,
    createdAt: DateTime.utc(2026),
  );

  test("a meeting is told by the server's line in the notes, which is not shown", () {
    final meeting = event("https://example.com/z\nZ ToMojDom");
    expect(isTomojdomMeeting(meeting), isTrue);
    expect(meetingNotes(meeting), "https://example.com/z");
    expect(meetingNotes(event("Z ToMojDom")), isNull);
    expect(isTomojdomMeeting(event("Agenda<br>Z ToMojDom")), isTrue);
    expect(isTomojdomMeeting(event("Z ToMojDom przyszło pismo")), isFalse);
    expect(isTomojdomMeeting(event(null)), isFalse);
  });
}
