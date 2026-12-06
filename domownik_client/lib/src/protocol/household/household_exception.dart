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

import '../household/household_error.dart' as _ino6ba2u;

abstract class HouseholdException
    implements _isc.SerializableException, _isc.SerializableModel, _isc.ProtocolSerialization {
  HouseholdException._({required this.reason});

  factory HouseholdException({required _ino6ba2u.HouseholdError reason}) = _HouseholdExceptionImpl;

  factory HouseholdException.fromJson(Map<String, dynamic> jsonSerialization) {
    return HouseholdException(reason: _ino6ba2u.HouseholdError.fromJson((jsonSerialization['reason'] as String)));
  }

  _ino6ba2u.HouseholdError reason;

  /// Returns a shallow copy of this [HouseholdException]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  HouseholdException copyWith({_ino6ba2u.HouseholdError? reason});
  @override
  Map<String, dynamic> toJson() {
    return {'__className__': 'HouseholdException', 'reason': reason.toJson()};
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {'__className__': 'HouseholdException', 'reason': reason.toJson()};
  }

  @override
  String toString() {
    return 'HouseholdException(reason: $reason)';
  }
}

class _HouseholdExceptionImpl extends HouseholdException {
  _HouseholdExceptionImpl({required _ino6ba2u.HouseholdError reason}) : super._(reason: reason);

  /// Returns a shallow copy of this [HouseholdException]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  HouseholdException copyWith({_ino6ba2u.HouseholdError? reason}) {
    return HouseholdException(reason: reason ?? this.reason);
  }
}
