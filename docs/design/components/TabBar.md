# TabBar

Własny pasek zakładek, identyczny na iOS i Androidzie: Dziś, Zakupy, Kalendarz, Wydatki, Więcej.

- Tło `surface`, wysokość `size-tabbar` 64 plus safe area. Etykiety zawsze widoczne (`caption`).
- Aktywna zakładka: ikona wypełniona i etykieta w `cobalt`; nieaktywne w `ink-muted`.
- Przepisy, Apteczka, Sejf terminów, Rozliczenie i Ustawienia są pod „Więcej” oraz dostępne z kafli na ekranie Dziś.
- W go_routerze to `StatefulShellRoute.indexedStack` w `routes/app_routes.dart`; pasek dostaje indeks i callback, sam nie nawiguje.
