import "package:domownik_client/domownik_client.dart";

final _at = DateTime.utc(2026);

/// Fake recipes rendered under the skeleton while the real ones load.
final recipesScreenFixture = [
  for (final (index, title) in ["Żurek z jajkiem", "Leczo", "Naleśniki z serem"].indexed)
    Recipe(
      id: UuidValue.fromString("01900000-0000-7000-8000-00000000000$index"),
      title: title,
      servings: 4,
      totalMinutes: 45,
      tags: "obiad",
      favorite: false,
      createdAt: _at,
      updatedAt: _at,
    ),
];
