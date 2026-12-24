# Wejścia do apki spoza niej: konfiguracja natywna

Widgety, skróty z ikony, Siri i Asystent Google, udostępnianie do apki. Logika siedzi w Darcie; natywnie tylko układ widgetów, intencje głosowe i odbiór udostępnień.

## Jak to działa

| Wejście | Natywnie | Dart |
| --- | --- | --- |
| Skróty z ikony (Zrób zdjęcie, Lista zakupów, Nowy wydatek) | `quick_actions`; ikony Androida w `res/drawable/shortcut_*.xml` | `app/incoming.dart` → typowane trasy |
| Widgety (lista z odhaczaniem, Dziś, Zadania z odhaczaniem, Terminy, saldo + szybki wydatek; na iOS lista i Terminy także na ekranie blokady) | Android: `HomeWidgets.kt` + `res/layout/widget_*.xml`; iOS: `ios/DomownikWidgets/` | `utils/home_widget_snapshot.dart` (JSON z gotowymi tekstami), `core/home_widgets.dart` |
| Siri „Dodaj do listy w Domowniku” | `ios/Runner/DomownikIntents.swift` (App Intents, bez otwierania apki) | `providers/quick_commands_provider.dart` |
| Asystent Google „Dodaj mleko do listy w Domowniku” | `res/xml/shortcuts.xml` (App Actions, custom intent) → `domownik://app/shopping?add=mleko` | `ShoppingRoute(add:)` |
| Udostępnianie (link, PDF, zdjęcie, e-paragon) | Android: filtry `SEND` w manifeście; iOS: `ios/ShareExtension/` | link → nowy przepis; pliki i tekst → „Do przejrzenia” (`providers/shared_inbox_provider.dart`) |

Kolejka: widgety i Siri dopisują polecenia (linie JSON) pod kluczem `domownik.queue` we wspólnym magazynie (`HomeWidgetPreferences` na Androidzie, App Group `group.dev.kowalinski.domownik` na iOS). Apka wykonuje je na lokalnej bazie przy starcie i po powrocie na pierwszy plan; synchronizacja zanosi zmiany na drugi telefon. Widgety dostają dane pod kluczem `domownik.snapshot`, a apka odświeża je chwilę po każdej zmianie danych.

Układ widgetów:

- **Lista zakupów** (mały, średni, duży): licznik, „+” (otwiera listę z kursorem w polu dodawania, `ShoppingRoute(focus: true)`), tyle pozycji, ile się mieści, reszta jako „+N”. Pusta lista: „Wszystko kupione” i przycisk „Dodaj” zamiast pustego miejsca.
- **Dziś** (mały, średni, duży): jedna lista od najpilniejszego: zaległe i dzisiejsze zadania, potem wykupy sprzętu i terminy z najbliższych `ShortcutsConfig.todayHorizonDays` dni. Puste sekcje się nie pokazują; gdy nie ma nic, widget mówi, co jest najbliżej. Kropka przy wierszu: zadanie (cobalt), sprzęt (sage), termin (mustard).
- **Zadania** (mały, średni, duży): tylko lista zadań (moje i wspólne), od zaległych, potem po terminie; stuknięcie odhacza zadanie (`task.done` w kolejce; powtarzalne dostaje kolejny termin jak w apce). Zadania bez terminu idą na koniec; w Ustawieniach można je wyłączyć („Widżet z zadaniami: Tylko z terminem”).
- **Terminy** (mały, średni; tło `mustard-soft` modułu): liczba dni do najbliższego terminu dużą cyfrą; od średniego rozmiaru obok kolejne terminy.
- **Saldo** (mały): po rozliczeniu ptaszek zamiast „0,00 zł”.

Treść jest przypięta do góry: jeśli coś się nie zmieści, ucina się dół, nigdy tytuł. Liczbę wierszy natywna strona dobiera do wysokości widgetu (iOS 16+: `FittingList` z `ViewThatFits` bierze najdłuższą listę, która się mieści, także przy większym tekście; iOS 15: stałe `RowLimit`; Android: wysokość z `getAppWidgetOptions`, przeliczana po zmianie rozmiaru).

Linki `domownik://app/<trasa>` obsługuje go_router (deep linking Fluttera włączony w manifeście i w `Info.plist`).

## Android

Wszystko jest w repo (manifest, zasoby, `HomeWidgets.kt`). Do sprawdzenia na urządzeniu:

- widgety: dodać z listy widgetów launchera, odhaczyć pozycję na liście i zadanie na „Zadaniach”, otworzyć apkę i sprawdzić, że pozycja jest kupiona, a zadanie zrobione; zmienić rozmiar „Dziś” i „Listy zakupów” (więcej wierszy) oraz „Terminów” (lista obok od szerokości 4 kolumn);
- Asystent: App Actions test tool w Android Studio (plugin „Google Assistant”). Custom intents rozpoznają frazy tylko w językach obsługiwanych przez Asystenta; po polsku może być potrzebne wywołanie przez „Otwórz Domownik” albo skrót na ekranie;
- skróty z ikony: przytrzymać ikonę apki.

## iOS

`DomownikIntents.swift`, `Runner.entitlements`, schematy URL i `AppGroupId` w `Info.plist` są w projekcie Runner. Cele rozszerzeń `DomownikWidgets` i `ShareExtension` są już w `Runner.xcodeproj` (dodał je `scripts/add_ios_extensions.rb`; skrypt nic nie robi, gdy cele istnieją). Ich pliki leżą w `ios/DomownikWidgets/` i `ios/ShareExtension/`:

- widgety: `DomownikWidgets.swift`, `Info.plist`, uprawnienia z App Group, `Assets.xcassets` z kolorami `Surface`, `Ink`, `InkMuted`, `Cobalt`, `OnCobalt`, `CobaltSoft`, `OnCobaltSoft`, `Mustard`, `MustardSoft`, `OnMustardSoft`, `Sage`, `Danger` (jasny i ciemny wariant z `docs/design/tokens.json`);
- udostępnianie: `ShareViewController.swift`, `Info.plist`, uprawnienia; biblioteka `receive-sharing-intent` z pakietu Swift wtyczki, dołączana przez wygenerowany pakiet Fluttera;
- Runner osadza oba rozszerzenia w fazie „Embed Foundation Extensions” przed „Thin Binary”;
- ikony skrótów `shortcut_camera`, `shortcut_shopping`, `shortcut_expense` są w Assets Runnera (PDF jako szablon, z tych samych ścieżek co drawable Androida).

Zostaje ręcznie, raz, na koncie Apple Developer (team z Runnera; identyfikatory i podpis do sklepu: `docs/release.md`):

1. W Xcode → Signing & Capabilities każdego z trzech celów (Runner, DomownikWidgets, ShareExtension) sprawdzić, że wybrany jest team i że App Groups pokazuje `group.dev.kowalinski.domownik` (zaznaczyć, jeśli Xcode poprosi o rejestrację grupy).
2. Na urządzeniu: pierwsze uruchomienie z Xcode albo `flutter run`, potem sprawdzić poniższe.

Sprawdzić: Siri („Dodaj do listy w Domowniku”, potem nazwa produktu), widgety na ekranie w każdym rozmiarze i na ekranie blokady (Terminy, Lista zakupów), udostępnienie PDF-a z Plików i linku z Safari.

## macOS

Widżety na biurko i w Centrum powiadomień (macOS 14+) to ten sam kod co na iOS: cel `DomownikWidgets` w `macos/Runner.xcodeproj` (dodał go `scripts/add_macos_widgets.rb`) kompiluje pliki z `ios/DomownikWidgets/`, a różnice są za `#if os(macOS)`. Osobne są tylko uprawnienia (`macos/DomownikWidgets/`).

- `home_widget` nie obsługuje macOS, więc wspólny magazyn, odświeżanie i linki `domownik://` robi `macos/Runner/WidgetBridge.swift` (Dart: `core/mac_widget_bridge.dart`, używany przez `core/home_widgets.dart`).
- Grupa to `KWQW4NSRZ4.dev.kowalinski.domownik`: na Macu grupa z prefiksem teamu nie potrzebuje rejestracji ani profilu.
- Na Macu apka zwykle działa obok widżetów, więc odhaczenie od razu ją budzi (powiadomienie Darwin `….queue`); na telefonie polecenia czekają do otwarcia apki.
- Build debug nie ma podpisu ani grupy, więc widżety nie dostają danych. Sprawdzać na buildzie release podpisanym certyfikatem Apple Development albo z TestFlight.

Sprawdzić: dodać każdy widżet (prawy przycisk na biurku → „Edytuj widżety”), odhaczyć pozycję i zadanie przy otwartej i przy zamkniętej apce, kliknąć widżet przy zamkniętej apce (otwiera właściwy ekran).
