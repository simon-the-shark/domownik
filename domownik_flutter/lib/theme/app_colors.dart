import "package:material_ui/material_ui.dart";

import "colors.dart";

/// Colour tokens of the Ceramika theme as a [ThemeExtension]. Read through `context.appColors`.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.bg,
    required this.surface,
    required this.surfaceSunk,
    required this.line,
    required this.lineStrong,
    required this.ink,
    required this.inkMuted,
    required this.cobalt,
    required this.onCobalt,
    required this.cobaltSoft,
    required this.onCobaltSoft,
    required this.mustard,
    required this.onMustard,
    required this.mustardSoft,
    required this.onMustardSoft,
    required this.clay,
    required this.claySoft,
    required this.onClaySoft,
    required this.sage,
    required this.sageSoft,
    required this.onSageSoft,
    required this.personA,
    required this.personAFill,
    required this.personB,
    required this.personBFill,
    required this.personC,
    required this.personCFill,
    required this.personD,
    required this.personDFill,
    required this.warning,
    required this.warningSoft,
    required this.onWarningSoft,
    required this.danger,
    required this.dangerSoft,
    required this.onDangerSoft,
    required this.inverse,
    required this.onInverse,
    required this.inverseAction,
    required this.oczkoRing,
    required this.oczkoDisc,
    required this.oczkoCenter,
    required this.scrim,
  });

  static const light = AppColors(
    bg: AppPalette.lightBg,
    surface: AppPalette.lightSurface,
    surfaceSunk: AppPalette.lightSurfaceSunk,
    line: AppPalette.lightLine,
    lineStrong: AppPalette.lightLineStrong,
    ink: AppPalette.lightInk,
    inkMuted: AppPalette.lightInkMuted,
    cobalt: AppPalette.lightCobalt,
    onCobalt: AppPalette.lightOnCobalt,
    cobaltSoft: AppPalette.lightCobaltSoft,
    onCobaltSoft: AppPalette.lightOnCobaltSoft,
    mustard: AppPalette.lightMustard,
    onMustard: AppPalette.lightOnMustard,
    mustardSoft: AppPalette.lightMustardSoft,
    onMustardSoft: AppPalette.lightOnMustardSoft,
    clay: AppPalette.lightClay,
    claySoft: AppPalette.lightClaySoft,
    onClaySoft: AppPalette.lightOnClaySoft,
    sage: AppPalette.lightSage,
    sageSoft: AppPalette.lightSageSoft,
    onSageSoft: AppPalette.lightOnSageSoft,
    personA: AppPalette.lightPersonA,
    personAFill: AppPalette.lightPersonAFill,
    personB: AppPalette.lightPersonB,
    personBFill: AppPalette.lightPersonBFill,
    personC: AppPalette.lightPersonC,
    personCFill: AppPalette.lightPersonCFill,
    personD: AppPalette.lightPersonD,
    personDFill: AppPalette.lightPersonDFill,
    warning: AppPalette.lightWarning,
    warningSoft: AppPalette.lightWarningSoft,
    onWarningSoft: AppPalette.lightOnWarningSoft,
    danger: AppPalette.lightDanger,
    dangerSoft: AppPalette.lightDangerSoft,
    onDangerSoft: AppPalette.lightOnDangerSoft,
    inverse: AppPalette.lightInverse,
    onInverse: AppPalette.lightOnInverse,
    inverseAction: AppPalette.lightInverseAction,
    oczkoRing: AppPalette.lightOczkoRing,
    oczkoDisc: AppPalette.lightOczkoDisc,
    oczkoCenter: AppPalette.lightOczkoCenter,
    scrim: AppPalette.lightScrim,
  );

  static const dark = AppColors(
    bg: AppPalette.darkBg,
    surface: AppPalette.darkSurface,
    surfaceSunk: AppPalette.darkSurfaceSunk,
    line: AppPalette.darkLine,
    lineStrong: AppPalette.darkLineStrong,
    ink: AppPalette.darkInk,
    inkMuted: AppPalette.darkInkMuted,
    cobalt: AppPalette.darkCobalt,
    onCobalt: AppPalette.darkOnCobalt,
    cobaltSoft: AppPalette.darkCobaltSoft,
    onCobaltSoft: AppPalette.darkOnCobaltSoft,
    mustard: AppPalette.darkMustard,
    onMustard: AppPalette.darkOnMustard,
    mustardSoft: AppPalette.darkMustardSoft,
    onMustardSoft: AppPalette.darkOnMustardSoft,
    clay: AppPalette.darkClay,
    claySoft: AppPalette.darkClaySoft,
    onClaySoft: AppPalette.darkOnClaySoft,
    sage: AppPalette.darkSage,
    sageSoft: AppPalette.darkSageSoft,
    onSageSoft: AppPalette.darkOnSageSoft,
    personA: AppPalette.darkPersonA,
    personAFill: AppPalette.darkPersonAFill,
    personB: AppPalette.darkPersonB,
    personBFill: AppPalette.darkPersonBFill,
    personC: AppPalette.darkPersonC,
    personCFill: AppPalette.darkPersonCFill,
    personD: AppPalette.darkPersonD,
    personDFill: AppPalette.darkPersonDFill,
    warning: AppPalette.darkWarning,
    warningSoft: AppPalette.darkWarningSoft,
    onWarningSoft: AppPalette.darkOnWarningSoft,
    danger: AppPalette.darkDanger,
    dangerSoft: AppPalette.darkDangerSoft,
    onDangerSoft: AppPalette.darkOnDangerSoft,
    inverse: AppPalette.darkInverse,
    onInverse: AppPalette.darkOnInverse,
    inverseAction: AppPalette.darkInverseAction,
    oczkoRing: AppPalette.darkOczkoRing,
    oczkoDisc: AppPalette.darkOczkoDisc,
    oczkoCenter: AppPalette.darkOczkoCenter,
    scrim: AppPalette.darkScrim,
  );

  final Color bg;
  final Color surface;
  final Color surfaceSunk;
  final Color line;
  final Color lineStrong;
  final Color ink;
  final Color inkMuted;
  final Color cobalt;
  final Color onCobalt;
  final Color cobaltSoft;
  final Color onCobaltSoft;
  final Color mustard;
  final Color onMustard;
  final Color mustardSoft;
  final Color onMustardSoft;
  final Color clay;
  final Color claySoft;
  final Color onClaySoft;
  final Color sage;
  final Color sageSoft;
  final Color onSageSoft;
  final Color personA;
  final Color personAFill;
  final Color personB;
  final Color personBFill;

  /// Household members outside the settlement alternate between C (clay) and D (sage).
  final Color personC;
  final Color personCFill;
  final Color personD;
  final Color personDFill;
  final Color warning;
  final Color warningSoft;
  final Color onWarningSoft;
  final Color danger;
  final Color dangerSoft;
  final Color onDangerSoft;
  final Color inverse;
  final Color onInverse;
  final Color inverseAction;
  final Color oczkoRing;
  final Color oczkoDisc;
  final Color oczkoCenter;
  final Color scrim;

  @override
  AppColors copyWith() => this;

  @override
  AppColors lerp(AppColors? other, double t) {
    if (other == null) return this;
    return AppColors(
      bg: Color.lerp(bg, other.bg, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceSunk: Color.lerp(surfaceSunk, other.surfaceSunk, t)!,
      line: Color.lerp(line, other.line, t)!,
      lineStrong: Color.lerp(lineStrong, other.lineStrong, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      inkMuted: Color.lerp(inkMuted, other.inkMuted, t)!,
      cobalt: Color.lerp(cobalt, other.cobalt, t)!,
      onCobalt: Color.lerp(onCobalt, other.onCobalt, t)!,
      cobaltSoft: Color.lerp(cobaltSoft, other.cobaltSoft, t)!,
      onCobaltSoft: Color.lerp(onCobaltSoft, other.onCobaltSoft, t)!,
      mustard: Color.lerp(mustard, other.mustard, t)!,
      onMustard: Color.lerp(onMustard, other.onMustard, t)!,
      mustardSoft: Color.lerp(mustardSoft, other.mustardSoft, t)!,
      onMustardSoft: Color.lerp(onMustardSoft, other.onMustardSoft, t)!,
      clay: Color.lerp(clay, other.clay, t)!,
      claySoft: Color.lerp(claySoft, other.claySoft, t)!,
      onClaySoft: Color.lerp(onClaySoft, other.onClaySoft, t)!,
      sage: Color.lerp(sage, other.sage, t)!,
      sageSoft: Color.lerp(sageSoft, other.sageSoft, t)!,
      onSageSoft: Color.lerp(onSageSoft, other.onSageSoft, t)!,
      personA: Color.lerp(personA, other.personA, t)!,
      personAFill: Color.lerp(personAFill, other.personAFill, t)!,
      personB: Color.lerp(personB, other.personB, t)!,
      personBFill: Color.lerp(personBFill, other.personBFill, t)!,
      personC: Color.lerp(personC, other.personC, t)!,
      personCFill: Color.lerp(personCFill, other.personCFill, t)!,
      personD: Color.lerp(personD, other.personD, t)!,
      personDFill: Color.lerp(personDFill, other.personDFill, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      warningSoft: Color.lerp(warningSoft, other.warningSoft, t)!,
      onWarningSoft: Color.lerp(onWarningSoft, other.onWarningSoft, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      dangerSoft: Color.lerp(dangerSoft, other.dangerSoft, t)!,
      onDangerSoft: Color.lerp(onDangerSoft, other.onDangerSoft, t)!,
      inverse: Color.lerp(inverse, other.inverse, t)!,
      onInverse: Color.lerp(onInverse, other.onInverse, t)!,
      inverseAction: Color.lerp(inverseAction, other.inverseAction, t)!,
      oczkoRing: Color.lerp(oczkoRing, other.oczkoRing, t)!,
      oczkoDisc: Color.lerp(oczkoDisc, other.oczkoDisc, t)!,
      oczkoCenter: Color.lerp(oczkoCenter, other.oczkoCenter, t)!,
      scrim: Color.lerp(scrim, other.scrim, t)!,
    );
  }
}
