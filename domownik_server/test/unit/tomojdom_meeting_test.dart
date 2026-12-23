import "package:domownik_server/src/apartment/tomojdom_meeting.dart";
import "package:domownik_server/src/generated/protocol.dart";
import "package:test/test.dart";

void main() {
  final at = DateTime.utc(2027, 3, 10, 17);
  CalendarEvent event({String? notes, String? place}) =>
      CalendarEvent(title: "Zebranie", startsAt: at, allDay: false, notes: notes, place: place, createdAt: at);

  test("what the portal leaves empty and notes written before stay", () {
    final updated = meetingEvent(
      (key: "7", title: "", startsAt: at, place: null, link: null),
      startsAt: at,
      onto: event(notes: "Zabrać pełnomocnictwo", place: "Świetlica"),
    );
    expect((updated.title, updated.place), ("Zebranie", "Świetlica"));
    expect(updated.notes, "Zabrać pełnomocnictwo\nZ ToMojDom");
    expect(isMarkedMeeting(updated), isTrue);
    expect(releasedMeeting(updated).notes, "Zabrać pełnomocnictwo");
  });

  test("the mark is found in the notes Google turned into HTML, not in the middle of a sentence", () {
    expect(isMarkedMeeting(event(notes: "https://example.com<br>Z ToMojDom")), isTrue);
    expect(isMarkedMeeting(event(notes: "Z ToMojDom przyszło pismo")), isFalse);
    expect(isMarkedMeeting(event()), isFalse);
    expect(releasedMeeting(event(notes: "Z ToMojDom")).notes, isNull);
  });
}
