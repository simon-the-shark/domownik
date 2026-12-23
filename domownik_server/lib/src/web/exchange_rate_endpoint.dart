import "dart:convert";

import "package:serverpod/serverpod.dart";

import "../core/days.dart";
import "../core/recent_cache.dart";
import "../generated/protocol.dart";
import "web_fetch.dart";

/// NBP mid rates (table A) for expenses in foreign currencies. The app calls this when online and falls back to
/// a rate typed by hand.
class ExchangeRateEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  /// NBP publishes on working days only, so look back this far for the last table before a weekend or holiday.
  static const _lookBack = Duration(days: 10);

  /// A published rate never changes, so it is kept until newer ones push it out.
  static final _cache = RecentCache<ExchangeRate>(maxEntries: 500);

  /// The mid rate of [currency] (ISO code, e.g. "EUR") on [day], or on the last NBP working day before it.
  Future<ExchangeRate> midRate(Session session, String currency, DateTime day) async {
    final code = currency.trim().toUpperCase();
    if (!RegExp(r"^[A-Z]{3}$").hasMatch(code)) throw WebFetchException(reason: WebFetchError.invalidUrl);
    if (code == "PLN") return ExchangeRate(currency: code, rate: 1, effectiveOn: utcDay(day));
    final end = utcDay(day);
    final key = "$code ${dayKey(end)}";
    final now = DateTime.now();
    final cached = _cache.get(key, now);
    if (cached != null) return cached;

    final start = end.subtract(_lookBack);
    final url = Uri.parse(
      "https://api.nbp.pl/api/exchangerates/rates/a/${code.toLowerCase()}/${dayKey(start)}/${dayKey(end)}/",
    ).replace(queryParameters: {"format": "json"});
    final body = await WebFetch.text(session, url, accept: "application/json");
    final rate = parseNbpRates(code, body);
    if (rate == null) throw WebFetchException(reason: WebFetchError.notFound);
    // A table for an earlier day can still be followed by the one for [end] (NBP publishes around noon), so only
    // a rate for [end] itself is final.
    if (rate.effectiveOn == end) _cache.put(key, rate, now);
    return rate;
  }
}

/// The last rate of an NBP "rates" response, or null when there is none.
ExchangeRate? parseNbpRates(String currency, String body) {
  final Object? json;
  try {
    json = jsonDecode(body);
  } on FormatException {
    return null;
  }
  if (json is! Map<String, Object?>) return null;
  final rates = json["rates"];
  if (rates is! List || rates.isEmpty) return null;
  final last = rates.last;
  if (last is! Map<String, Object?>) return null;
  final mid = last["mid"];
  final date = DateTime.tryParse("${last["effectiveDate"]}");
  if (mid is! num || date == null) return null;
  return ExchangeRate(currency: currency, rate: mid.toDouble(), effectiveOn: utcDay(date));
}
