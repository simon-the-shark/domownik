// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'exchange_rate_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The NBP mid rate of [currency] on [day] (or the last one before it), asked from the server, which caches it.

@ProviderFor(exchangeRate)
final exchangeRateProvider = ExchangeRateFamily._();

/// The NBP mid rate of [currency] on [day] (or the last one before it), asked from the server, which caches it.

final class ExchangeRateProvider
    extends $FunctionalProvider<AsyncValue<ExchangeRate>, ExchangeRate, FutureOr<ExchangeRate>>
    with $FutureModifier<ExchangeRate>, $FutureProvider<ExchangeRate> {
  /// The NBP mid rate of [currency] on [day] (or the last one before it), asked from the server, which caches it.
  ExchangeRateProvider._({required ExchangeRateFamily super.from, required (String, DateTime) super.argument})
    : super(
        retry: null,
        name: r'exchangeRateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$exchangeRateHash();

  @override
  String toString() {
    return r'exchangeRateProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<ExchangeRate> $createElement($ProviderPointer pointer) => $FutureProviderElement(pointer);

  @override
  FutureOr<ExchangeRate> create(Ref ref) {
    final argument = this.argument as (String, DateTime);
    return exchangeRate(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is ExchangeRateProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$exchangeRateHash() => r'2d8d63d45c9dbf8982f46ae439d0802e09e488d3';

/// The NBP mid rate of [currency] on [day] (or the last one before it), asked from the server, which caches it.

final class ExchangeRateFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<ExchangeRate>, (String, DateTime)> {
  ExchangeRateFamily._()
    : super(
        retry: null,
        name: r'exchangeRateProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The NBP mid rate of [currency] on [day] (or the last one before it), asked from the server, which caches it.

  ExchangeRateProvider call(String currency, DateTime day) =>
      ExchangeRateProvider._(argument: (currency, day), from: this);

  @override
  String toString() => r'exchangeRateProvider';
}
