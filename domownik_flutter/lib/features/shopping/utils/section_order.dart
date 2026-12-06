import "package:domownik_client/domownik_client.dart";

String encodeSectionOrder(List<ShopSection> order) => order.map((section) => section.name).join(",");

/// Sections in the store's order; sections missing from the stored order (added later) go to the end.
List<ShopSection> decodeSectionOrder(String? encoded) {
  final known = {for (final section in ShopSection.values) section.name: section};
  final order = [for (final name in (encoded ?? "").split(",")) ?known[name.trim()]];
  return [...order, ...ShopSection.values.where((section) => !order.contains(section))];
}
