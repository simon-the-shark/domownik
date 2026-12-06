import "package:domownik_client/domownik_client.dart";

import "../../../i18n/strings.g.dart";

String sectionName(ShopSection section) {
  final s = t.shopping.sections;
  return switch (section) {
    ShopSection.vegetables => s.vegetables,
    ShopSection.bakery => s.bakery,
    ShopSection.dairy => s.dairy,
    ShopSection.meat => s.meat,
    ShopSection.dry => s.dry,
    ShopSection.frozen => s.frozen,
    ShopSection.drinks => s.drinks,
    ShopSection.sweets => s.sweets,
    ShopSection.household => s.household,
    ShopSection.cosmetics => s.cosmetics,
    ShopSection.pharmacy => s.pharmacy,
    ShopSection.other => s.other,
  };
}
