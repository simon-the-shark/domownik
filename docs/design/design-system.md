# Domownik

Domownik to wspólna apka domowa dla dwojga: przepisy, lista zakupów, apteczka, kalendarz, terminy i rozliczenie miesiąca. Motyw **Ceramika** czerpie z kuchennych kubków z Bolesławca: kremowa glina, kobaltowe szkliwo, musztardowe kropki. Ma być ciepło i domowo, ale świeżo: dużo światła, pastelowe kafle modułów, okrągłe pigułki zamiast kanciastych przycisków.

Jeden wygląd na iPhone'a i Androida. Nie naśladujemy ani Material, ani Cupertino: przyciski, karty, listy, zakładki i arkusze to nasze własne widgety. Z platformy bierzemy tylko to, co ludzie znają z palców: gest wstecz, haptykę, safe area.

## Zasady

1. **Krem i atrament.** Tło to `bg` (kremowa glina), karty `surface` o ton jaśniejsze. Tekst nie jest czarny, tylko granatowy (`ink`). Cień tylko dla rzeczy unoszących się nad treścią.
2. **Kobalt prowadzi.** `cobalt` to marka i akcja: jeden główny przycisk na ekran, aktywna zakładka, zaznaczenie, kwota salda.
3. **Musztarda to przyprawa.** `mustard` tylko jako wypełnienie (avatar, licznik, środek oczka), nigdy jako tekst na jasnym tle.
4. **Każdy moduł ma swój kafel.** Terminy `mustard-soft`, Apteczka `sage-soft`, Kuchnia `clay-soft`, Rozliczenie `cobalt-soft`. Kolor modułu żyje w kaflach, ikonach i znacznikach, nie w tle całego ekranu.
5. **Osoby to inicjał plus kolor.** Osoba A kobaltowa, osoba B musztardowa, zawsze z inicjałem lub imieniem.
6. **Spokojnie.** Czerwień (`danger`) tylko dla błędów i rzeczy po dacie. Saldo „do oddania” to zwykła informacja.
7. **Offline jest normalny.** Mała plakietka „bez sieci” w `ink-muted`, nigdy kolor błędu.

## Oczko

Znak apki: kropkowany pierścień (`oczko-ring`), musztardowy dysk (`oczko-disc`), środek (`oczko-center`), jak wzór z ceramiki. Pojawia się w trzech miejscach: w rogu karty salda, na ekranie startowym i jako ikona apki. Jedno oczko na ekran. Nie robimy z niego tapety ani pustych stanów z ilustracjami.

## Kolory w modułach

| Moduł / rzecz | Tokeny |
| --- | --- |
| Akcje, nawigacja, zaznaczenia | `cobalt`, `on-cobalt` |
| Rozliczenie i saldo | `cobalt-soft`, kwota w `cobalt` |
| Terminy, kalendarz „Dom” | `mustard-soft`, `on-mustard-soft` |
| Apteczka, cukrzyca | `sage-soft`, `on-sage-soft`, ikony `sage` |
| Przepisy, Cookidoo | `clay-soft`, `on-clay-soft`, ikony `clay` |
| Osoba A / B | `person-a` / `person-b`, avatary `person-a-fill` / `person-b-fill` |
| Kolejni domownicy | na przemian `person-c` / `person-d` (glina / szałwia), avatary `person-c-fill` / `person-d-fill` |
| Zbliża się / po dacie / załatwione | `warning-soft` / `danger-soft` / `sage-soft` |
| Cofnij | `inverse`, `inverse-action` |

Progi: `warning` przy terminie ≤7 dni, leku ważnym ≤30 dni i zapasie, który skończy się przed wykupem; `danger` dopiero po dacie. Kalendarz: wydarzenia z godziną w kolorze osoby (`cobalt-soft` / `mustard-soft`, u kolejnych domowników `clay-soft` / `sage-soft`, z kropką osoby), całodniowe terminy jako pasek `mustard-soft` z ikoną typu.

Kontrast sprawdzony w obu motywach: tekst ≥4,5:1 na swoich tłach (`ink-muted` ≥5:1 nawet na `surface-sunk` i `cobalt-soft`), obrysy kontrolek ≥3:1. Ciemny motyw to granatowe szkliwo z tymi samymi rolami, nie osobny projekt.

Bez kolorów Cookidoo czy Thermomiksa: znacznik źródła to słowo „Cookidoo” na `clay-soft`.

## Typografia

- **Gabarito** (`display`, 700–800): tytuły ekranów, nagłówki kart, kwoty. Krągła, ciepła, z charakterem.
- **Onest** (`sans`, 400–600): cały interfejs i treść.

Obie na licencji OFL. Fonty dołączamy jako pliki w `assets/fonts/` (przez `flutter_gen`), bez pakietu `google_fonts`, żeby działały offline. Przed startem sprawdzić w obu fontach ą ć ę ł ń ó ś ź ż i cyfry tabelaryczne (`FontFeature.tabularFigures()`) dla kwot; gdyby Gabarito ich nie miało, kwoty idą w Onest 700.

Własna skala zamiast Materialowej: `screen-title` 30, `amount` 36, `title` 22, `section` 17, `body` 16, `secondary` 14, `button` 15, `caption`/`badge` 12, `cooking-step` 24. Kwoty zawsze `1 234,56 zł` przez `NumberFormat.currency(locale: "pl")`. Tekst skaluje się z ustawieniami systemu; układ kafli musi to wytrzymać do 200%.

## Kształty i odstępy

- Siatka 4 px, skala `space-2xs` 2 → `space-3xl` 48. Margines ekranu `space-lg` (16), przy treści od `size-window-medium` (600) `space-2xl` (32). Szerokości treści: „Większe ekrany” niżej.
- Zaokrąglenia: checkbox `radius-xs` 6, pola `radius-sm` 10, kafle `radius-md` 16, karty `radius-lg` 22, arkusze `radius-xl` 30, przyciski i plakietki `radius-full`. Rogi rysujemy jako superelipsę (`ContinuousRectangleBorder` / squircle), żeby wyglądały tak samo miękko na obu platformach.
- Dotyk minimum `size-tap` 48, wiersz listy minimum `size-row` 52.

## Większe ekrany

Nawigacja i arkusze zależą od szerokości **okna** (`context.windowSize`), układ treści od miejsca, które ekran **dostał** (`AppScreen`), więc zmiana rozmiaru okna działa tak samo jak inny sprzęt.

| Okno | Nawigacja | Arkusze |
| --- | --- | --- |
| do 599 (telefon) | pasek zakładek na dole | z dołu, z uchwytem |
| 600–1199 (tablet, telefon poziomo, małe okno) | szyna `size-rail` (88) z zakładkami | okno na środku, max `size-dialog` (560), przycisk „Zamknij” |
| od 1200 (komputer) | panel `size-sidebar` (240) z zakładkami i modułami z „Więcej” | jak wyżej |

- **Jedna kolumna** (formularze, teksty, listy do czytania): max `size-content-max` (600), na środku.
- **Dwie kolumny** (`AppScreen(side: …)`), gdy na treść jest `size-two-columns-min` (840): główna i węższa w stosunku 3:2, razem max `size-content-wide` (1120). W węższej jest podsumowanie, filtr albo to, co się przydaje obok treści (składniki przy krokach przepisu). Węziej ta sama treść stoi pod główną albo nad nią (`sideFirst`).
- **Siatka kart** (`AppScreen(wide: true)` ze `SliverCards` albo `MasonryColumns`): tyle kolumn, ile zmieści się kart po `size-card-min` (320). Pole wyszukiwania i przełączniki nad siatką zostają w jednej kolumnie (`ReadingWidth`).
- Pełnoekranowe formularze i gotowanie nie mają panelu bocznego.
- **Mysz:** kursor dłoni i warstwa `ink` z kryciem `hover-overlay`, przyciski z samą ikoną mają dymek z nazwą. **Klawiatura:** Tab przechodzi po elementach (obwódka `cobalt`), Enter i spacja naciskają, Escape zamyka okno, strzałki zmieniają krok gotowania.

## Zachowanie: jeden wygląd, obie platformy

- **Naciśnięcie:** bez Materialowego ripple (`splashFactory: NoSplash.splashFactory`). Element zmniejsza się do 0.97 i dostaje warstwę `ink` z kryciem `pressed-overlay`, plus lekka haptyka z `core/haptics.dart`.
- **Przewijanie:** `BouncingScrollPhysics` wszędzie, bez glow na Androidzie.
- **Przejścia:** natywne dla platformy: na iOS przejście Cupertino z gestem wstecz od krawędzi, na Androidzie predictive back. Bez własnego buildera (zabiera gest wstecz na iOS).
- **Arkusze zamiast dialogów:** formularze i potwierdzenia jako bottom sheet `radius-xl`, z uchwytem. Na szerszym oknie ten sam arkusz otwiera się na środku.
- **Zakładki:** własny pasek `surface` z 5 ikonami i etykietami `caption`, aktywna w `cobalt` z wypełnioną ikoną.
- **Usunięcie:** snackbar „Usunięto „Mleko”” z akcją „Cofnij” (`inverse`), nigdy „Na pewno?”.

## Ruch

Wartości w `config/motion_config.dart`. Zawsze respektujemy `MediaQuery.disableAnimations`: wtedy zmiana jest natychmiastowa.

| Sytuacja | Jak |
| --- | --- |
| Odhaczenie, przełącznik, naciśnięcie | `motor`: `CupertinoMotion.snappy()` |
| Odhaczona pozycja zjeżdża na dół | `motor`: `CupertinoMotion.smooth()` |
| Bottom sheet, rozwinięcie „skąd 3 cebule” | `motor`: `CupertinoMotion.smooth()` |
| Pozycja dodana przez drugą osobę | `flutter_animate`: `fadeIn` + `slideY(begin: -0.1)`, 200 ms |
| Snackbar „Cofnij” | `flutter_animate`: `slideY(begin: 1)` + `fadeIn`, 200 ms, znika po 5 s |
| Zaznaczenie checkboxa | wypełnienie `cobalt` + ptaszek rysowany 150 ms |

Kwoty i daty nie skaczą ani nie liczą się animowanie.

## Ikony

**Phosphor** (pakiet `phosphor_flutter`, zatwierdzony 2 grudnia 2026). Waga `regular` w całym UI, `fill` tylko dla aktywnej zakładki, `bold` nigdy. Rozmiar `size-icon` 22, w plakietkach 14–18. Kolor `ink-muted`, aktywne `cobalt`, w kaflach `on-*-soft` modułu. Zero `Icons.*` z Materiala. Ikony: Dziś `house`, Zakupy `basket`, Kalendarz `calendarBlank`, Wydatki `receipt`, Więcej `dotsThreeCircle`, terminy `shieldCheck`, apteczka `firstAidKit`, cukrzyca `drop`, sensor `target`, przepisy `cookingPot`, aparat `camera`, sklep `storefront`, synchronizacja `cloudCheck`, offline `cloudSlash`.

## Ton i teksty

- Po polsku, na „Ty”, krótko. Przyciski to czasowniki: „Rozlicz”, „Dodaj paragon”, „Biorę to”, „Załatwione”.
- Imiona zamiast ról: „Ola dodała 3 pozycje”, „Ola oddaje Ci 620 zł”.
- Bez wykrzykników i straszenia: „OC kończy się za 7 dni”.
- Puste stany zapraszają: „Dodaj pierwszy przepis” + przycisk, bez ilustracji.
- Dawek leków nie podpowiadamy (zasada ze specyfikacji).

## Mapowanie na kod Fluttera

| Plik | Zawartość |
| --- | --- |
| `theme/colors.dart` | `abstract class AppPalette`: wszystkie wartości z tego systemu dla obu motywów (jedyne miejsce z `Color(0x…)`) |
| `theme/app_colors.dart` | `AppColors extends ThemeExtension<AppColors>`: każdy token koloru stąd jako pole (`bg`, `surface`, `ink`, `cobalt`, `mustardSoft`, `personA`…), `light` / `dark`, `lerp` |
| `theme/typography.dart` | `AppTypography extends ThemeExtension`: `screenTitle`, `amount`, `title`, `section`, `body`, `bodyStrong`, `secondary`, `button`, `caption`, `badge`, `cookingStep` |
| `theme/app_theme.dart` | `AppTheme.light()` / `.dark()`: `ThemeData` tylko jako baza (rozszerzenia, `NoSplash`, `scaffoldBackgroundColor`, kursor i zaznaczenie tekstu w `cobalt`, domyślny `pageTransitionsTheme`, czyli natywne przejścia) |
| `config/spacing_config.dart` | `AppSpacing`, `AppRadius`, `AppSizes` |
| `config/motion_config.dart` | czasy i presety `motor` |
| `widgets/` | `AppButton`, `AppCard`, `ModuleTile`, `AppCheckbox`, `PersonAvatar`, `StatusBadge`, `AppSheet`, `AppTabBar`, `AppSideBar`, `UndoSnackbar`, `Oczko` (CustomPainter), każdy z historyjką w Widgetbooku |

W widgetach: `context.appColors.cobalt`, `context.typo.section`, `Gap(AppSpacing.md)`. Motyw jasny lub ciemny według systemu, z wyborem w ustawieniach (`settings_provider.dart`).
