import "package:domownik/config/trips_config.dart";
import "package:domownik/features/trips/utils/trip_labels.dart";
import "package:domownik/i18n/strings.g.dart";
import "package:flutter_test/flutter_test.dart";

void main() {
  test("the usual tags are shown in the app's language, the others as typed", () async {
    final labels = TripsConfig.tags.map(tagLabel);
    expect(labels, ["góry", "plaża", "za granicą", "praca"]);
    await LocaleSettings.setLocale(AppLocale.en);
    addTearDown(() => LocaleSettings.setLocale(AppLocale.pl));
    expect(labels, ["mountains", "beach", "abroad", "work"]);
    expect(tagLabel("Babcia"), "Babcia");
  });
}
