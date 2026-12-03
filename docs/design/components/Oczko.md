# Oczko

Znak Domownika wzięty z bolesławieckiej ceramiki: kropkowany pierścień, musztardowy dysk i środek, rysowany w kodzie, nie jako obrazek.

- Tokeny: `oczko-ring` (krycie `oczko-ring-opacity` w kartach), `oczko-disc`, `oczko-center`. Proporcje: pierścień r, dysk 0,64 r, środek 0,23 r; kropki co około 9 px przy 104 px.
- Miejsca: róg karty salda (przycięte), ekran startowy, ikona apki (oczko na kobalcie, pierścień w `on-cobalt`). Jedno na ekran.
- Nie jako wypełniacz pustych stanów, tło czy wzór.
- Flutter: `Oczko(size: …)` jako `CustomPainter` w `widgets/`, kolory z `context.appColors`.
