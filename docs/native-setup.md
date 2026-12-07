# Wejścia do apki spoza niej: konfiguracja natywna

Widgety, skróty z ikony, Siri i Asystent Google, udostępnianie do apki. Logika siedzi w Darcie; natywnie tylko układ widgetów, intencje głosowe i odbiór udostępnień.

## Jak to działa

| Wejście | Natywnie | Dart |
| --- | --- | --- |
| Skróty z ikony (Dodaj paragon, Lista zakupów, Nowy wydatek) | `quick_actions`; ikony Androida w `res/drawable/shortcut_*.xml` | `app/incoming.dart` → typowane trasy |
| Widgety (lista z odhaczaniem, Dziś, saldo + szybki wydatek) | Android: `HomeWidgets.kt` + `res/layout/widget_*.xml`; iOS: `ios/DomownikWidgets/` | `utils/home_widget_snapshot.dart` (JSON z gotowymi tekstami), `core/home_widgets.dart` |
| Siri „Dodaj do listy w Domowniku” | `ios/Runner/DomownikIntents.swift` (App Intents, bez otwierania apki) | `providers/quick_commands_provider.dart` |
| Asystent Google „Dodaj mleko do listy w Domowniku” | `res/xml/shortcuts.xml` (App Actions, custom intent) → `domownik://app/shopping?add=mleko` | `ShoppingRoute(add:)` |
| Udostępnianie (link, PDF, zdjęcie, e-paragon) | Android: filtry `SEND` w manifeście; iOS: `ios/ShareExtension/` | link → nowy przepis; pliki i tekst → „Do przejrzenia” (`providers/shared_inbox_provider.dart`) |

Kolejka: widgety i Siri dopisują polecenia (linie JSON) pod kluczem `domownik.queue` we wspólnym magazynie (`HomeWidgetPreferences` na Androidzie, App Group `group.space.serverpod.domownik` na iOS). Apka wykonuje je na lokalnej bazie przy starcie i po powrocie na pierwszy plan; synchronizacja zanosi zmiany na drugi telefon. Widgety dostają dane pod kluczem `domownik.snapshot`, a apka odświeża je chwilę po każdej zmianie danych.

Linki `domownik://app/<trasa>` obsługuje go_router (deep linking Fluttera włączony w manifeście i w `Info.plist`).

## Android

Wszystko jest w repo (manifest, zasoby, `HomeWidgets.kt`). Do sprawdzenia na urządzeniu:

- widgety: dodać z listy widgetów launchera, odhaczyć pozycję na liście, otworzyć apkę i sprawdzić, że pozycja jest kupiona;
- Asystent: App Actions test tool w Android Studio (plugin „Google Assistant”). Custom intents rozpoznają frazy tylko w językach obsługiwanych przez Asystenta; po polsku może być potrzebne wywołanie przez „Otwórz Domownik” albo skrót na ekranie;
- skróty z ikony: przytrzymać ikonę apki.

## iOS (Xcode, jednorazowo)

`DomownikIntents.swift`, `Runner.entitlements`, schematy URL i `AppGroupId` w `Info.plist` są już w projekcie Runner. Dwa cele rozszerzeń trzeba dodać w Xcode, bo wymagają podpisu i zmian w projekcie, których nie da się bezpiecznie wygenerować poza Xcode:

1. **App Group.** W Signing & Capabilities celu Runner włączyć App Groups z `group.space.serverpod.domownik` (plik uprawnień już jest).
2. **Widgety.** File → New → Target → Widget Extension, nazwa `DomownikWidgets`, bez Live Activity i bez intencji konfiguracji. Usunąć wygenerowane pliki Swift i dodać `ios/DomownikWidgets/DomownikWidgets.swift`. Uprawnienia: `ios/DomownikWidgets/DomownikWidgets.entitlements` (App Group). W Assets celu dodać kolory `Surface`, `Ink`, `InkMuted`, `Cobalt`, `OnCobalt`, `CobaltSoft`, `OnCobaltSoft` z wariantem ciemnym, wartości z `docs/design/tokens.json`. Minimalny iOS taki jak Runnera (odhaczanie na widgecie działa od iOS 17).
3. **Udostępnianie.** File → New → Target → Share Extension, nazwa `ShareExtension`. Zastąpić pliki tymi z `ios/ShareExtension/` (`ShareViewController.swift`, `Info.plist`, uprawnienia). W General → Frameworks and Libraries dodać bibliotekę `receive-sharing-intent` z pakietu Swift `receive_sharing_intent`. W Build Phases celu Runner przenieść „Embed Foundation Extensions” nad „Thin Binary”.
4. **Ikony skrótów.** `quick_actions` szuka obrazów `shortcut_receipt`, `shortcut_shopping`, `shortcut_expense` w Assets Runnera; bez nich skróty działają, tylko bez ikon.

Sprawdzić: Siri („Dodaj do listy w Domowniku”, potem nazwa produktu), widgety na ekranie, udostępnienie PDF-a z Plików i linku z Safari.
