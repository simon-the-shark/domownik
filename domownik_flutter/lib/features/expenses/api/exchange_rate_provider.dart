import "package:domownik_client/domownik_client.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";

import "../../../core/serverpod_client.dart";
import "../../../utils/dates.dart";

part "exchange_rate_provider.g.dart";

/// The NBP mid rate of [currency] on [day] (or the last one before it), asked from the server, which caches it.
@riverpod
Future<ExchangeRate> exchangeRate(Ref ref, String currency, DateTime day) =>
    ref.read(serverpodClientProvider).exchangeRate.midRate(currency, storeDay(day));
