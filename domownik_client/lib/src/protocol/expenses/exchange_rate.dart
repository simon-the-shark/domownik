/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:serverpod_client/serverpod_client.dart' as _isc;

/// The NBP mid rate of a currency in zloty, from table A of the given day (or the last one before it).
abstract class ExchangeRate implements _isc.SerializableModel, _isc.ProtocolSerialization {
  ExchangeRate._({required this.currency, required this.rate, required this.effectiveOn});

  factory ExchangeRate({required String currency, required double rate, required DateTime effectiveOn}) =
      _ExchangeRateImpl;

  factory ExchangeRate.fromJson(Map<String, dynamic> jsonSerialization) {
    return ExchangeRate(
      currency: jsonSerialization['currency'] as String,
      rate: (jsonSerialization['rate'] as num).toDouble(),
      effectiveOn: _isc.DateTimeJsonExtension.fromJson(jsonSerialization['effectiveOn']),
    );
  }

  String currency;

  /// Zloty per unit, e.g. 4.2856 for EUR.
  double rate;

  /// The day of the NBP table the rate comes from.
  DateTime effectiveOn;

  /// Returns a shallow copy of this [ExchangeRate]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  ExchangeRate copyWith({String? currency, double? rate, DateTime? effectiveOn});
  @override
  Map<String, dynamic> toJson() {
    return {'__className__': 'ExchangeRate', 'currency': currency, 'rate': rate, 'effectiveOn': effectiveOn.toJson()};
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {'__className__': 'ExchangeRate', 'currency': currency, 'rate': rate, 'effectiveOn': effectiveOn.toJson()};
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _ExchangeRateImpl extends ExchangeRate {
  _ExchangeRateImpl({required String currency, required double rate, required DateTime effectiveOn})
    : super._(currency: currency, rate: rate, effectiveOn: effectiveOn);

  /// Returns a shallow copy of this [ExchangeRate]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  ExchangeRate copyWith({String? currency, double? rate, DateTime? effectiveOn}) {
    return ExchangeRate(
      currency: currency ?? this.currency,
      rate: rate ?? this.rate,
      effectiveOn: effectiveOn ?? this.effectiveOn,
    );
  }
}
