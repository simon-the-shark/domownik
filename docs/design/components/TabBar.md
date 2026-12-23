# TabBar

Własny pasek zakładek, identyczny na iOS i Androidzie: Dziś, Zakupy, Kalendarz, Wydatki, Więcej.

- Tło `surface`, wysokość `size-tabbar` 64 plus safe area. Etykiety zawsze widoczne (`caption`).
- Aktywna zakładka: ikona wypełniona i etykieta w `cobalt`; nieaktywne w `ink-muted`.
- Tylko pięć zakładek, bez przycisku akcji w pasku. Aparat jest w nagłówku ekranów Dziś, Zakupy, Kalendarz i Wydatki: ostatni z prawej, okrągły `AppIconButton(filled: true)` (`cobalt`, ikona `camera` w `on-cobalt`, średnica `size-tap` 48, etykieta „Aparat” dla czytnika ekranu). Otwiera aparat i nie zmienia aktywnej zakładki. Więcej nie ma aparatu: każdy moduł ma tam własne skanowanie. Nie ma pływającego przycisku nad treścią.
- Więcej: ikona `dotsThreeCircle` (wypełniona, gdy aktywna), bo wypełnione samo `dotsThree` zlewa się w kleks.
- Przepisy, Apteczka, Sejf terminów, Rozliczenie i Ustawienia są pod „Więcej” oraz dostępne z kafli na ekranie Dziś.
- W go_routerze to `StatefulShellRoute.indexedStack` w `routes/app_routes.dart`; pasek dostaje indeks i callback, sam nie nawiguje.

## Szyna i panel boczny (`AppSideBar`)

Od `size-window-medium` (600) te same zakładki stoją z boku, a pasek na dole znika.

- **Szyna** (600–1199): szerokość `size-rail` 88, zakładki wyglądają jak w pasku.
- **Panel** (od `size-window-wide` 1200): szerokość `size-sidebar` 240, u góry nazwa aplikacji w `cobalt`. Pozycja: ikona i etykieta `button`, wysokość `size-sidebar-row` 44, aktywna na `cobalt-soft`. Pod zakładkami, za linią `line`, moduły z „Więcej”, więc każdy jest o jedno kliknięcie; przy „Do przejrzenia” liczba nowych dokumentów.
- Tło `surface`, od treści oddziela linia `line`. Przy niskim oknie zawartość się przewija.
- Moduł z panelu otwiera się przez `.go`, jak zakładka: przełączanie nie odkłada ekranów na stos, a wstecz prowadzi przez „Więcej” na Dziś.
