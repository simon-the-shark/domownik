import "package:clock/clock.dart";
import "package:domownik/features/calendar/models/agenda_entry.dart";
import "package:domownik/features/calendar/widgets/agenda_row.dart";
import "package:domownik/features/calendar/widgets/month_grid.dart";
import "package:domownik/features/calendar/widgets/week_strip.dart";
import "package:domownik/i18n/strings.g.dart";
import "package:domownik_client/domownik_client.dart";
import "package:flutter/rendering.dart";
import "package:flutter/services.dart";
import "package:flutter/widgets.dart";
import "package:flutter_test/flutter_test.dart";

import "../../../testing/fake_household.dart";
import "../../../testing/pump_app.dart";

const _narrow = Size(320, 1200);
final _day = DateTime(2026, 12, 23);

void main() {
  // The font of tests is as wide as it is high; whether a number fits is only known with the app's own.
  setUpAll(() async {
    final onest = FontLoader("Onest");
    for (final weight in ["Regular", "Medium", "SemiBold", "Bold"]) {
      onest.addFont(rootBundle.load("assets/fonts/Onest-$weight.ttf"));
    }
    await onest.load();
  });

  Future<void> pump(WidgetTester tester, Widget child) => withClock(
    Clock.fixed(_day),
    () => pumpApp(
      tester,
      MediaQuery(
        data: const MediaQueryData(size: _narrow, textScaler: TextScaler.linear(2)),
        child: Padding(padding: const EdgeInsets.all(16), child: child),
      ),
      window: _narrow,
      overrides: widgetTestOverrides(),
    ),
  );

  /// How many lines [text] takes, and whether all of it fits its cell.
  void expectOneLine(WidgetTester tester, String text) {
    final paragraph = tester.renderObject<RenderParagraph>(find.text(text).first);
    expect(paragraph.size.height, lessThan(paragraph.textScaler.scale(paragraph.text.style!.fontSize!) * 2));
    expect(paragraph.getMaxIntrinsicWidth(double.infinity), lessThanOrEqualTo(paragraph.size.width + 0.5));
  }

  testWidgets("the week strip keeps its days on one line, and says which are busy", (tester) async {
    await pump(tester, WeekStrip(selected: _day, busyDays: {DateTime(2026, 12, 24)}, onSelect: (_) {}));
    for (final text in ["21", "27", ...t.common.dates.weekdaysShort]) {
      expectOneLine(tester, text);
    }
    expect(find.bySemanticsLabel(RegExp("^24 grudnia, ${t.calendar.hasEntries}")), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp("^25 grudnia, ")), findsNothing);
  });

  testWidgets("the month grid keeps its days on one line", (tester) async {
    await pump(
      tester,
      SingleChildScrollView(
        child: MonthGrid(
          selected: _day,
          entriesOf: (_) => const [],
          household: fixtureHouseholdState(),
          onSelect: (_) {},
        ),
      ),
    );
    for (final text in ["21", "27", ...t.common.dates.weekdaysShort]) {
      expectOneLine(tester, text);
    }
  });

  testWidgets("\"all day\" breaks only between the words", (tester) async {
    await pump(
      tester,
      Center(
        child: AgendaRow(
          entry: AgendaEntry.event(
            CalendarEvent(title: "Urlop", startsAt: DateTime.utc(2026, 12, 23), allDay: true, createdAt: _day),
          ),
          day: _day,
          household: fixtureHouseholdState(),
          onTap: () {},
        ),
      ),
    );
    final paragraph = tester.renderObject<RenderParagraph>(find.text(t.calendar.allDay));
    expect(paragraph.getMinIntrinsicWidth(double.infinity), lessThanOrEqualTo(paragraph.size.width));
  });
}
