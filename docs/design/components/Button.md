# Button

Pigułkowy przycisk w czterech wariantach: główny (`cobalt`), miękki (`cobalt-soft`), obrysowany (`line-strong`) i tekstowy.

- Jeden główny przycisk na ekran, dla tego, po co ekran jest („Rozlicz listopad”, „Zapisz wydatek”).
- Miękki dla częstych akcji pobocznych („Dodaj paragon”, „Biorę to”), obrysowany dla alternatywy w powiadomieniu albo arkuszu („Przypomnij jutro”), tekstowy dla „Anuluj”.
- Wysokość `size-button` 48, mały wariant 34 tylko wewnątrz kart. Etykieta to czasownik, styl `button`.
- Naciśnięcie: skala 0.97 + warstwa `pressed-overlay`, haptyka lekka. Bez ripple.
- Flutter: `AppButton(variant: AppButtonVariant.primary, label: t.common.save, onPressed: …, icon: …)` w `widgets/`.
