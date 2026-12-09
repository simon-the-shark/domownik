# TabBar

Własny pasek zakładek, identyczny na iOS i Androidzie: Dziś, Zakupy, Kalendarz, Wydatki, Więcej.

- Tło `surface`, wysokość `size-tabbar` 64 plus safe area. Etykiety zawsze widoczne (`caption`).
- Aktywna zakładka: ikona wypełniona i etykieta w `cobalt`; nieaktywne w `ink-muted`.
- Tylko pięć zakładek, bez przycisku akcji w pasku. Aparat jest w nagłówku ekranów Dziś, Zakupy, Kalendarz i Wydatki: ostatni z prawej, okrągły `AppIconButton(filled: true)` (`cobalt`, ikona `camera` w `on-cobalt`, średnica `size-tap` 48, etykieta „Aparat” dla czytnika ekranu). Otwiera aparat i nie zmienia aktywnej zakładki. Więcej nie ma aparatu: każdy moduł ma tam własne skanowanie. Nie ma pływającego przycisku nad treścią.
- Więcej: ikona `dotsThreeCircle` (wypełniona, gdy aktywna), bo wypełnione samo `dotsThree` zlewa się w kleks.
- Przepisy, Apteczka, Sejf terminów, Rozliczenie i Ustawienia są pod „Więcej” oraz dostępne z kafli na ekranie Dziś.
- W go_routerze to `StatefulShellRoute.indexedStack` w `routes/app_routes.dart`; pasek dostaje indeks i callback, sam nie nawiguje.
