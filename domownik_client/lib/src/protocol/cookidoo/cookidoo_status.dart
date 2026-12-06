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

/// Cookidoo connection of the household, for the settings and the shopping list badge.
abstract class CookidooStatus implements _isc.SerializableModel, _isc.ProtocolSerialization {
  CookidooStatus._({required this.connected, this.email, required this.pushAdditional, this.error});

  factory CookidooStatus({
    required bool connected,
    String? email,
    required bool pushAdditional,
    _iicr9nsw.CookidooError? error,
  }) = _CookidooStatusImpl;

  factory CookidooStatus.fromJson(Map<String, dynamic> jsonSerialization) {
    return CookidooStatus(
      connected: _isc.BoolJsonExtension.fromJson(jsonSerialization['connected']),
      email: jsonSerialization['email'] as String?,
      pushAdditional: _isc.BoolJsonExtension.fromJson(jsonSerialization['pushAdditional']),
      error: jsonSerialization['error'] == null
          ? null
          : _iicr9nsw.CookidooError.fromJson((jsonSerialization['error'] as String)),
    );
  }

  bool connected;

  String? email;

  bool pushAdditional;

  /// Set when the last call to Cookidoo failed.
  _iicr9nsw.CookidooError? error;

  /// Returns a shallow copy of this [CookidooStatus]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  CookidooStatus copyWith({bool? connected, String? email, bool? pushAdditional, _iicr9nsw.CookidooError? error});
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'CookidooStatus',
      'connected': connected,
      if (email != null) 'email': email,
      'pushAdditional': pushAdditional,
      if (error != null) 'error': error?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'CookidooStatus',
      'connected': connected,
      if (email != null) 'email': email,
      'pushAdditional': pushAdditional,
      if (error != null) 'error': error?.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _CookidooStatusImpl extends CookidooStatus {
  _CookidooStatusImpl({
    required bool connected,
    String? email,
    required bool pushAdditional,
    _iicr9nsw.CookidooError? error,
  }) : super._(connected: connected, email: email, pushAdditional: pushAdditional, error: error);

  /// Returns a shallow copy of this [CookidooStatus]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  CookidooStatus copyWith({
    bool? connected,
    Object? email = _Undefined,
    bool? pushAdditional,
    Object? error = _Undefined,
  }) {
    return CookidooStatus(
      connected: connected ?? this.connected,
      email: email is String? ? email : this.email,
      pushAdditional: pushAdditional ?? this.pushAdditional,
      error: error is _iicr9nsw.CookidooError? ? error : this.error,
    );
  }
}
