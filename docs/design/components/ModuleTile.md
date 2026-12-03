# ModuleTile

Mały kafel z najważniejszą rzeczą z jednego modułu: ikona, nazwa i jedna linia stanu, w pastelowym kolorze tego modułu.

- Terminy `mustard-soft`, Apteczka `sage-soft`, Kuchnia `clay-soft`, Rozliczenie `cobalt-soft`; tekst i ikona w odpowiednim `on-*-soft`.
- Siatka po dwa na ekranie Dziś, odstęp `space-sm`, rogi `radius-md`. Ten sam kafel jest widgetem na ekranie telefonu.
- Gdy stan jest pilny, kolor kafla zostaje, a obok linii stanu pojawia się plakietka `warning` lub `danger` (StatusBadge). Kafel nie zmienia koloru na alarmowy.
- Konsument podaje: moduł (enum), ikonę, tytuł, linię stanu, opcjonalną plakietkę, `onTap`.
