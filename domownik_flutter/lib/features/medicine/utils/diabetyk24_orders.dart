import "package:html/dom.dart";
import "package:html/parser.dart" as html;

import "../../../config/diabetyk24_config.dart";
import "../models/diabetyk24_order.dart";

/// Reads the orders from the Diabetyk24 order history page (`/account/orders-history`). Each order is a
/// `.orders-history .order` with labelled `.details-item`s and `.order-products__item` lines. Orders the page shows
/// without a number or a date are skipped.
List<Diabetyk24Order> parseDiabetyk24Orders(String page) {
  final document = html.parse(page);
  return [for (final order in document.querySelectorAll(".orders-history .order")) ?_order(order)];
}

/// The address of the page after [page] of the order history, read from the pager of [html]; null when [page] is the
/// last one. A full page without any pager is followed by the shop's usual "?page=" address.
String? nextOrdersPath(String page, {required int number}) {
  final list = Uri.parse("${Diabetyk24Config.baseUrl}${Diabetyk24Config.ordersPath}");
  final pages = <int, String>{};
  for (final link in html.parse(page).querySelectorAll("a[href]")) {
    final href = Uri.tryParse(link.attributes["href"] ?? "");
    if (href == null) continue;
    final address = list.resolveUri(href);
    // Only this list on this shop: the request carries the session.
    if (address.replace(query: "").removeFragment() != list.replace(query: "")) continue;
    if (int.tryParse(address.queryParameters[_pageParameter] ?? "") case final target?) {
      pages[target] = "${address.path}?${address.query}";
    }
  }
  if (pages.isNotEmpty) return pages[number + 1];
  return parseDiabetyk24Orders(page).length < Diabetyk24Config.ordersPerPage
      ? null
      : "${Diabetyk24Config.ordersPath}?$_pageParameter=${number + 1}";
}

const _pageParameter = "page";

Diabetyk24Order? _order(Element order) {
  final details = <String, String>{
    for (final item in order.querySelectorAll(".order-header .details-item"))
      _text(item.querySelector(".details-label")): _text(item.querySelector(".details-value")),
  };
  final number = details[_numberLabel];
  final placedOn = _day(details[_dateLabel]);
  if (number == null || number.isEmpty || placedOn == null) return null;
  return (
    number: number,
    placedOn: placedOn,
    status: details[_statusLabel] ?? "",
    items: [for (final line in order.querySelectorAll(".order-products__item")) ?_item(line)],
  );
}

Diabetyk24Item? _item(Element line) {
  final link = line.querySelector("a.name");
  if (link == null) return null;
  final name = _text(link);
  final slug = (link.attributes["href"] ?? "").replaceFirst(RegExp("^/+"), "");
  if (name.isEmpty || slug.isEmpty) return null;
  // The name itself can hold "1 szt." (a pack size), so the count is looked for outside the link.
  final rest = _collapse(line.text).replaceFirst(name, "");
  final units = _units.firstMatch(rest)?.group(1);
  return (name: name, slug: slug, units: units == null ? null : int.tryParse(units));
}

/// "16.12.2026" or "1.12.2026".
DateTime? _day(String? text) {
  final match = _date.firstMatch(text ?? "");
  if (match == null) return null;
  final [day, month, year] = [for (var i = 1; i <= 3; i++) int.parse(match.group(i)!)];
  return DateTime(year, month, day);
}

String _text(Element? element) => element == null ? "" : _collapse(element.text);

String _collapse(String text) => text.replaceAll(RegExp(r"\s+"), " ").trim();

// The shop's own labels (Polish only), not app strings.
const _statusLabel = "Status";
const _dateLabel = "Data złożenia";
const _numberLabel = "Nr zamówienia";

final _date = RegExp(r"(\d{1,2})\.(\d{1,2})\.(\d{4})");
final _units = RegExp(r"(\d+)\s*szt\b");

/// The orders as JSON, for the cache of the last check (SharedPreferences).
List<Map<String, Object?>> diabetyk24OrdersToJson(List<Diabetyk24Order> orders) => [
  for (final order in orders)
    {
      "number": order.number,
      "placedOn": order.placedOn.toIso8601String(),
      "status": order.status,
      "items": [
        for (final item in order.items) {"name": item.name, "slug": item.slug, "units": item.units},
      ],
    },
];

/// Reads [diabetyk24OrdersToJson] back; anything malformed is dropped.
List<Diabetyk24Order> diabetyk24OrdersFromJson(Object? json) => [
  if (json is List)
    for (final order in json)
      if (order case {
        "number": final String number,
        "placedOn": final String placedOn,
        "status": final String status,
        "items": final List<Object?> items,
      })
        if (DateTime.tryParse(placedOn) case final day?)
          (
            number: number,
            placedOn: day,
            status: status,
            items: [
              for (final item in items)
                if (item case {"name": final String name, "slug": final String slug, "units": final int? units})
                  (name: name, slug: slug, units: units),
            ],
          ),
];
