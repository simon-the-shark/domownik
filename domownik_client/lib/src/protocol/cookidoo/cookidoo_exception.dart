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

import '../cookidoo/cookidoo_error.dart' as _iicr9nsw;

abstract class CookidooException
    implements _isc.SerializableException, _isc.SerializableModel, _isc.ProtocolSerialization {
  CookidooException._({required this.reason});

  factory CookidooException({required _iicr9nsw.CookidooError reason}) = _CookidooExceptionImpl;

  factory CookidooException.fromJson(Map<String, dynamic> jsonSerialization) {
    return CookidooException(reason: _iicr9nsw.CookidooError.fromJson((jsonSerialization['reason'] as String)));
  }

  _iicr9nsw.CookidooError reason;

  /// Returns a shallow copy of this [CookidooException]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  CookidooException copyWith({_iicr9nsw.CookidooError? reason});
  @override
  Map<String, dynamic> toJson() {
    return {'__className__': 'CookidooException', 'reason': reason.toJson()};
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {'__className__': 'CookidooException', 'reason': reason.toJson()};
  }

  @override
  String toString() {
    return 'CookidooException(reason: $reason)';
  }
}

class _CookidooExceptionImpl extends CookidooException {
  _CookidooExceptionImpl({required _iicr9nsw.CookidooError reason}) : super._(reason: reason);

  /// Returns a shallow copy of this [CookidooException]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  CookidooException copyWith({_iicr9nsw.CookidooError? reason}) {
    return CookidooException(reason: reason ?? this.reason);
  }
}
