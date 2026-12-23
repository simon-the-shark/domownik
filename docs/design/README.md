# Domownik: projekt graficzny (motyw Ceramika)

Ten folder jest źródłem prawdy dla wyglądu apki. Czytaj go razem z `AGENTS.md`; gdy coś się gryzie, AGENTS.md wygrywa w sprawach kodu, ten folder w sprawach wyglądu.

## Co tu jest

| Plik | Do czego |
| --- | --- |
| `design-system.md` | Zasady: kolory i ich role, typografia, kształty, ruch, ikony (Phosphor), ton tekstów, mapowanie na pliki Fluttera. **Czytaj pierwszy.** |
| `tokens.json` | Wszystkie wartości: kolory (motyw `light` i `dark`), style tekstu, odstępy, zaokrąglenia, cienie, wymiary, krycia. Jedyne źródło liczb. |
| `components/*.md` | Wytyczne dla współdzielonych widgetów (`widgets/`): co robi, warianty, czego potrzebuje od konsumenta. |
| `screens/*.dc.html` | Makiety ekranów w HTML (390 px szerokości). **To referencja układu, tekstów i stanów, nie kod do przepisania.** Kolory są w nich wpisane na sztywno; w Flutterze zawsze przez tokeny. |
| `brand/` | Logo „Dom z oczkiem”: `icon-square-*` i `icon-rounded-*` w czterech wariantach rozmiaru (`lg` ≥192 px, `md` 96–191, `sm` 58–95, `xs` <58), `mark-light`/`mark-dark`/`mark-mono` do zestawienia z napisem. Ikony platform: `scripts/generate_icons.sh`. |
| `HANDOFF.md` | Plan wdrożenia w krokach, każdy krok = jeden PR, z gotowym poleceniem dla agenta. |

## Ekrany → feature'y → trasy

Nazwy folderów to propozycja: dopasuj do `taxonomy.md`, jeśli mówi inaczej.

| Makieta | Feature | URL (go_router) |
| --- | --- | --- |
| `Main.dc.html` (Dziś) | `today` | `/` |
| `Zakupy.dc.html` | `shopping` | `/shopping` |
| `Przepis.dc.html` | `recipes` | `/recipes/:id` |
| `Gotowanie.dc.html` | `recipes` (tryb gotowania) | `/recipes/:id/cook` |
| `Apteczka.dc.html` (ciemny motyw) | `medicine` | `/medicine` |
| `Kalendarz.dc.html` | `calendar` + `tasks` (sklejone w pliku trasy) | `/calendar` |
| `Sejf.dc.html` | `deadlines` | `/deadlines` |
| `Wydatek.dc.html` | `expenses` | `/expenses/new` |
| `Rozliczenie.dc.html` | `settlement` | `/settlement/:month` |
| `Onboarding.dc.html` | `onboarding` | `/onboarding` |

Pasek zakładek (Dziś, Zakupy, Kalendarz, Wydatki, Więcej) to `StatefulShellRoute.indexedStack` (`TypedStatefulShellRoute` w `routes/app_routes.dart`). Przycisk „Aparat” jest w nagłówku ekranów tych zakładek (poza Więcej), patrz `components/TabBar.md`. Makiety są telefonowe; układ na tablecie i komputerze opisuje „Większe ekrany” w `design-system.md`.

## Wartości zastępcze w makietach

„Ola”, „Szymon”, kwoty, daty, nazwy sklepów i przepisów to dane przykładowe: w kodzie idą do fixture'ów (`*_fixtures.dart`, skeletony), nie do UI. Teksty w [NAWIASACH] (zdjęcie przepisu, źródło, kod QR) to miejsca na prawdziwe dane.
