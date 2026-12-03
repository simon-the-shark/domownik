# Plan wdrożenia wyglądu

Jeden krok = jedna sesja agenta = jeden PR. Nie łącz kroków: małe PR-y łatwo przejrzeć, a agent nie gubi kontekstu. Po każdym kroku „Done” z AGENTS.md (codegen, analyze, format, import check, testy).

## Krok 0: przygotowanie (ręcznie, 10 minut)

1. Skopiuj folder `docs/design/` do repo.
2. Pobierz fonty z Google Fonts (licencja OFL): **Gabarito** (600, 700, 800) i **Onest** (400, 500, 600, 700), pliki `.ttf`, do `<project>_flutter/assets/fonts/`.
3. Dopisz do `AGENTS.md`:

```markdown
## Design
Wygląd apki opisuje `docs/design/` (motyw Ceramika). Przed pracą nad UI przeczytaj `docs/design/README.md` i `docs/design/design-system.md`.
- Wartości tylko z `docs/design/tokens.json`, przez `theme/` i `config/`. Makiety w `docs/design/screens/` to referencja układu, nie kod.
- Jeden wygląd na iOS i Android: własne widgety z `widgets/`, bez Material/Cupertino look (bez ripple, bez `Icons.*`).
- Ikony: `phosphor_flutter` (zatwierdzony 2026-12-02).
```

…i dopisz `phosphor_flutter` do tabeli „Stack (approved packages)”.

## Krok 1: zależności i fonty

> Przeczytaj AGENTS.md i docs/design/README.md. Dodaj `phosphor_flutter` do pubspec aplikacji i zarejestruj fonty Gabarito i Onest z `assets/fonts/` (rodziny „Gabarito” i „Onest”, wszystkie wagi), tak żeby flutter_gen wygenerował `FontFamily`. Sprawdź, czy Gabarito ma polskie znaki i cyfry tabelaryczne (`FontFeature.tabularFigures()`); wynik zapisz w opisie PR. Commit `chore(theme): add fonts and phosphor icons`.

## Krok 2: tokeny → motyw

> Przeczytaj AGENTS.md, docs/design/design-system.md (sekcja „Mapowanie na kod Fluttera”) i docs/design/tokens.json. Zaimplementuj: `theme/colors.dart` (AppPalette, oba motywy), `theme/app_colors.dart` (ThemeExtension z polem na każdy token koloru, lerp), `theme/typography.dart` (AppTypography jako ThemeExtension, style z `type.groups`), `theme/app_theme.dart` (AppTheme.light/dark: NoSplash, kolor tła, zaznaczenie tekstu w cobalt, jedno przejście stron, BouncingScrollPhysics przez ScrollBehavior), `config/spacing_config.dart` (AppSpacing, AppRadius, AppSizes) i `config/motion_config.dart`. Dodaj rozszerzenia `context.appColors` i `context.typo`. Napisz test, który parsuje docs/design/tokens.json i sprawdza, że każda wartość koloru, odstępu i promienia w Dart jest równa tokenowi (pilnuje rozjazdu). Nie dotykaj ekranów. Commit `feat(theme): add Ceramika theme from design tokens`.

## Krok 3: widgety bazowe

> Przeczytaj AGENTS.md, docs/design/design-system.md i wszystkie pliki docs/design/components/*.md. Zbuduj w `widgets/`: AppButton (4 warianty), AppCard, ModuleTile, AppCheckbox, PersonAvatar (+ para), StatusBadge, AppSheet, AppTabBar, UndoSnackbar i Oczko (CustomPainter). Naciśnięcie: skala 0.97 + warstwa pressed-overlay + haptyka z core/haptics.dart. Rogi jako superelipsa. Każdy widget dostaje use case w Widgetbooku z knobem jasny/ciemny i testy spot. Układ i proporcje sprawdzaj z makietami w docs/design/screens/. Commit `feat(widgets): add Ceramika base widgets`.

## Krok 4: szkielet nawigacji

> Przeczytaj AGENTS.md i docs/design/README.md (tabela tras). Zrób w `routes/app_routes.dart` powłokę `TypedStatefulShellRoute` (StatefulShellRoute.indexedStack) z AppTabBar (Dziś, Zakupy, Kalendarz, Wydatki, Więcej) i pływającym przyciskiem „Aparat” jak w docs/design/screens/Main.dc.html. Ekrany zakładek mogą być na razie pustymi stanami. Przełączanie motywu (system/jasny/ciemny) przez providers/settings_provider.dart. Commit `feat(app): add tab shell`.

## Kroki 5+: ekrany, po jednym feature

Kolejność: today → shopping → recipes (karta + tryb gotowania) → calendar i tasks → deadlines → medicine → expenses → settlement → onboarding.

Szablon polecenia:

> Przeczytaj AGENTS.md, docs/design/README.md i docs/design/design-system.md. Zbuduj ekran `<feature>` według makiety docs/design/screens/<Makieta>.dc.html i specyfikacji Domownika (sekcja <nazwa>). Najpierw UI na fixture'ach (`*_fixtures.dart`, użyte też w skeletonie), potem repozytorium w api/ na lokalnej sesji sync. Używaj tylko widgetów z widgets/, tokenów z theme/ i config/, tekstów przez slang (pl + en). Dane z makiety są przykładowe. Commit `feat(<feature>): ...`.

## Wskazówki

- Gdy agent ma podgląd obrazów, dołącz zrzut makiety z kanwy (przycisk eksportu) obok pliku `.dc.html`: zobaczy wygląd, a z HTML weźmie dokładne odstępy i teksty.
- Jeśli coś w makiecie nie pasuje do tokenów, wygrywają tokeny; zgłoś to w opisie PR zamiast dodawać nowy kolor.
- Zmiana wyglądu zaczyna się w design systemie (tokens.json), dopiero potem kod.
