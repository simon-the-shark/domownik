import "dart:convert";

import "package:serverpod/serverpod.dart";

import "../generated/protocol.dart";
import "web_fetch.dart";

/// NBP mid rates (table A) for expenses in foreign currencies. The app calls this when online and falls back to
/// a rate typed by hand.
class ExchangeRateEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  /// NBP publishes on working days only, so look back this far for the last table before a weekend or holiday.
  static const _lookBack = Duration(days: 10);

  static final _cache = <String, ExchangeRate>{};

  /// The mid rate of [currency] (ISO code, e.g. "EUR") on [day], or on the last NBP working day before it.
  Future<ExchangeRate> midRate(Session session, String currency, DateTime day) async {
    final code = currency.trim().toUpperCase();
    if (!RegExp(r"^[A-Z]{3}$").hasMatch(code)) throw WebFetchException(reason: WebFetchError.invalidUrl);
    if (code == "PLN") return ExchangeRate(currency: code, rate: 1, effectiveOn: _day(day));
    final end = _day(day);
    final key = "$code ${_format(end)}";
    final cached = _cache[key];
    if (cached != null) return cached;

    final start = end.subtract(_lookBack);
    final url = Uri.parse(
      "https://api.nbp.pl/api/exchangerates/rates/a/${code.toLowerCase()}/${_format(start)}/${_format(end)}/",
    ).replace(queryParameters: {"format": "json"});
    final body = await WebFetch.text(url, accept: "application/json");
    final rate = parseNbpRates(code, body);
    if (rate == null) throw WebFetchException(reason: WebFetchError.notFound);
    // A table for an earlier day can still be followed by the one for [end] (NBP publishes around noon), so only
    // a rate for [end] itself is final.
    if (rate.effectiveOn == end) _cache[key] = rate;
    return rate;
  }

  static DateTime _day(DateTime day) => DateTime.utc(day.year, day.month, day.day);

  static String _format(DateTime day) =>
      "${day.year.toString().padLeft(4, "0")}-${day.month.toString().padLeft(2, "0")}-"
      "${day.day.toString().padLeft(2, "0")}";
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
  return ExchangeRate(
    currency: currency,
    rate: mid.toDouble(),
    effectiveOn: DateTime.utc(date.year, date.month, date.day),
  );
}
