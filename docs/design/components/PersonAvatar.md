# PersonAvatar

Kółko z inicjałem osoby w jej kolorze: osoba A na `person-a-fill` (kobalt), osoba B na `person-b-fill` (musztarda). Kolejni domownicy (poza rozliczeniem) na przemian na `person-c-fill` (glina, inicjał `on-clay-soft`) i `person-d-fill` (szałwia, inicjał `on-sage-soft`).

- Kto ustawi zdjęcie profilowe (Ustawienia → Gospodarstwo → aparat przy swoim imieniu), ma je zamiast inicjału: kadr do koła, dookoła pierścień 2 px w kolorze osoby, więc kolor dalej mówi, kto to. Inicjał zostaje, dopóki zdjęcie się nie wczyta i gdy nie da się go pobrać.
- W kodzie domownika pokazuje `MemberAvatar` / `MemberAvatarPair` (same znajdują zdjęcie), `PersonAvatar` to sam wygląd.
- Rozmiar `size-avatar` 28, w kalendarzu i wierszach list 20, podgląd zdjęcia w Ustawieniach `size-avatar-large` 96. Para nakłada się o 8 px z obwódką w kolorze tła; para oznacza „wspólne”.
- Kropka osoby (`person-a` / `person-b` / `person-c` / `person-d`, 8 px) przy wydarzeniach i wydatkach zawsze stoi obok imienia lub inicjału.
- Kolor przypisuje się przy dołączeniu do gospodarstwa: zakładający dostaje A, pierwsza dołączająca osoba B, kolejni C lub D (stałe dla osoby, z jej identyfikatora). Nie ma wyboru innych kolorów, żeby kalendarz zawsze wyglądał tak samo.
