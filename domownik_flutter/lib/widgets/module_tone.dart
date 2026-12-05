// Used by the tab shell and the features (HANDOFF steps 4+). Remove this line once something imports it.
// ignore_for_file: unused-files, unused-code
import "package:flutter/widgets.dart";

import "../theme/app_colors.dart";

/// Module colours (docs/design/design-system.md → Kolory w modułach).
enum ModuleTone {
  deadlines,
  medicine,
  kitchen,
  settlement,
  neutral;

  /// Tile background and the text/icon colour on it.
  (Color background, Color foreground, Color icon) colors(AppColors c) => switch (this) {
    deadlines => (c.mustardSoft, c.onMustardSoft, c.onMustardSoft),
    medicine => (c.sageSoft, c.onSageSoft, c.onSageSoft),
    kitchen => (c.claySoft, c.onClaySoft, c.clay),
    settlement => (c.cobaltSoft, c.onCobaltSoft, c.cobalt),
    neutral => (c.surface, c.ink, c.cobalt),
  };
}
