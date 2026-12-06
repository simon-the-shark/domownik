import "package:material_ui/material_ui.dart";

import "../gen/fonts.gen.dart";
import "app_colors.dart";

/// Text styles of the Ceramika theme (docs/design/tokens.json → type). Read through `context.typo`.
@immutable
class AppTypography extends ThemeExtension<AppTypography> {
  const AppTypography({
    required this.screenTitle,
    required this.amount,
    required this.title,
    required this.section,
    required this.bodyStrong,
    required this.body,
    required this.secondary,
    required this.button,
    required this.caption,
    required this.badge,
    required this.cookingStep,
  });

  factory AppTypography.from(AppColors colors) => AppTypography(
    screenTitle: TextStyle(
      fontFamily: FontFamily.gabarito,
      fontSize: 30,
      height: 34 / 30,
      fontWeight: FontWeight.w800,
      color: colors.ink,
      letterSpacing: -0.4,
    ),
    amount: TextStyle(
      fontFamily: FontFamily.gabarito,
      fontSize: 36,
      height: 40 / 36,
      fontWeight: FontWeight.w800,
      color: colors.ink,
      letterSpacing: -0.4,
      fontFeatures: const [FontFeature.tabularFigures()],
    ),
    title: TextStyle(
      fontFamily: FontFamily.gabarito,
      fontSize: 22,
      height: 28 / 22,
      fontWeight: FontWeight.w700,
      color: colors.ink,
    ),
    section: TextStyle(
      fontFamily: FontFamily.gabarito,
      fontSize: 17,
      height: 22 / 17,
      fontWeight: FontWeight.w700,
      color: colors.ink,
    ),
    bodyStrong: TextStyle(
      fontFamily: FontFamily.onest,
      fontSize: 16,
      height: 22 / 16,
      fontWeight: FontWeight.w600,
      color: colors.ink,
    ),
    body: TextStyle(
      fontFamily: FontFamily.onest,
      fontSize: 16,
      height: 22 / 16,
      fontWeight: FontWeight.w400,
      color: colors.ink,
    ),
    secondary: TextStyle(
      fontFamily: FontFamily.onest,
      fontSize: 14,
      height: 19 / 14,
      fontWeight: FontWeight.w400,
      color: colors.inkMuted,
    ),
    button: TextStyle(
      fontFamily: FontFamily.onest,
      fontSize: 15,
      height: 20 / 15,
      fontWeight: FontWeight.w600,
      color: colors.ink,
    ),
    caption: TextStyle(
      fontFamily: FontFamily.onest,
      fontSize: 12,
      height: 16 / 12,
      fontWeight: FontWeight.w500,
      color: colors.ink,
    ),
    badge: TextStyle(
      fontFamily: FontFamily.onest,
      fontSize: 12,
      height: 16 / 12,
      fontWeight: FontWeight.w600,
      color: colors.ink,
    ),
    cookingStep: TextStyle(
      fontFamily: FontFamily.onest,
      fontSize: 24,
      height: 33 / 24,
      fontWeight: FontWeight.w500,
      color: colors.ink,
    ),
  );

  /// Tytuł ekranu u góry (zamiast systemowego large title). Kolor cobalt na ekranie Dziś, ink na pozostałych.
  final TextStyle screenTitle;

  /// Saldo, suma paragonu. Cyfry tabelaryczne.
  final TextStyle amount;

  /// Nazwa przepisu, tytuł bottom sheetu, tytuł szczegółów.
  final TextStyle title;

  /// Nagłówek karty i sekcji na ekranie.
  final TextStyle section;

  /// Główny wiersz pozycji listy, leku, wydatku, terminu.
  final TextStyle bodyStrong;

  /// Treść, notatki, pola formularza.
  final TextStyle body;

  /// Drugi wiersz pozycji, podpisy, daty. Kolor ink-muted.
  final TextStyle secondary;

  /// Przyciski i akcje w snackbarze.
  final TextStyle button;

  /// Metadane, podpisy pod kaflami, etykiety zakładek.
  final TextStyle caption;

  /// Plakietki, znaczniki źródła, chipy.
  final TextStyle badge;

  /// Krok w trybie gotowania, czytany z odległości.
  final TextStyle cookingStep;

  @override
  AppTypography copyWith() => this;

  @override
  AppTypography lerp(AppTypography? other, double t) {
    if (other == null) return this;
    return AppTypography(
      screenTitle: TextStyle.lerp(screenTitle, other.screenTitle, t)!,
      amount: TextStyle.lerp(amount, other.amount, t)!,
      title: TextStyle.lerp(title, other.title, t)!,
      section: TextStyle.lerp(section, other.section, t)!,
      bodyStrong: TextStyle.lerp(bodyStrong, other.bodyStrong, t)!,
      body: TextStyle.lerp(body, other.body, t)!,
      secondary: TextStyle.lerp(secondary, other.secondary, t)!,
      button: TextStyle.lerp(button, other.button, t)!,
      caption: TextStyle.lerp(caption, other.caption, t)!,
      badge: TextStyle.lerp(badge, other.badge, t)!,
      cookingStep: TextStyle.lerp(cookingStep, other.cookingStep, t)!,
    );
  }
}
