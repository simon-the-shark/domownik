# SaldoCard

Karta bieżącego salda na ekranie Dziś i w widgecie: kto komu oddaje, kwota, liczba wydatków i akcja „Rozlicz”.

- Tło `cobalt-soft`, kwota w stylu `amount` w kolorze `cobalt`, reszta `on-cobalt-soft`. Oczko w prawym górnym rogu, przycięte przez kartę.
- Zdanie zawsze z imieniem: „Ola oddaje Ci”, „Oddajesz Oli”, „Jesteście kwita”. Kwota bez znaku minus i bez czerwieni.
- Stuknięcie w kwotę otwiera rozpiskę. „Rozlicz” pojawia się od pierwszego dnia miesiąca, wcześniej jest „Rozpiska”.
- Konsument podaje: kwotę, kierunek, nazwę miesiąca, liczbę wydatków, `onSettle`, `onOpenBreakdown`.
