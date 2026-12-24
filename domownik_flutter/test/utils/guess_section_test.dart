import "package:domownik/utils/guess_section.dart";
import "package:domownik_client/domownik_client.dart";
import "package:flutter_test/flutter_test.dart";

void main() {
  test("what the name starts with decides, the longest match first", () {
    const expected = {
      "mleko 2%": ShopSection.dairy,
      "Ser żółty": ShopSection.dairy,
      "serwetki": ShopSection.household,
      "kawa mielona": ShopSection.drinks,
      "mięso mielone": ShopSection.meat,
      "winogrona": ShopSection.vegetables,
      "wino": ShopSection.drinks,
      "bułka tarta": ShopSection.dry,
      "bułki": ShopSection.bakery,
      "herbatniki": ShopSection.sweets,
      "tabletki do zmywarki": ShopSection.household,
      "tabletki na gardło": ShopSection.pharmacy,
      "szpinak mrożony": ShopSection.frozen,
      "cukru": ShopSection.dry,
      "soli": ShopSection.dry,
      "wody": ShopSection.drinks,
      "miodu": ShopSection.dry,
      "marchwi": ShopSection.vegetables,
      "proszku do pieczenia": ShopSection.dry,
      "proszek do prania": ShopSection.household,
      "płatki owsiane": ShopSection.dry,
      "płatki kosmetyczne": ShopSection.cosmetics,
      "śmietanka kremówka": ShopSection.dairy,
      "kremowy serek": ShopSection.dairy,
      "krem do rąk": ShopSection.cosmetics,
      "kawałek sera": ShopSection.dairy,
      "lekkie mleko": ShopSection.dairy,
      "leki na alergię": ShopSection.pharmacy,
      "coś innego": ShopSection.other,
    };
    expect({for (final name in expected.keys) name: guessSection(name)}, expected);
  });
}
