# ShoppingItem

Wiersz listy zakupów: checkbox, nazwa, ilość ze źródłem, znacznik źródła i opcjonalnie inicjał osoby, która dodała pozycję.

- Wysokość min. `size-row` 52; cały wiersz jest celem dotyku odhaczenia, dłuższe przytrzymanie otwiera szczegóły.
- Znacznik źródła: „przepis” i „Cookidoo” na `clay-soft`, „apteczka” na `sage-soft`; pozycje ręczne bez znacznika.
- Scalona ilość („3 szt. · z 2 przepisów”) rozwija się po stuknięciu w metadane.
- Odhaczona: checkbox `cobalt`, tekst w kryciu `checked-item` z przekreśleniem, po chwili zjeżdża na dół (`CupertinoMotion.smooth()`).
- Sekcje to działy sklepu w nagłówku `section`, w kolejności z profilu sklepu.
