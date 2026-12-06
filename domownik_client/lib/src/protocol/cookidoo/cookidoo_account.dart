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

/// The household's Cookidoo login (one per household). Server only. The password is never stored: only the tokens
/// Vorwerk issues. When they stop working, someone signs in again from the settings.
abstract class CookidooAccount implements _isc.SerializableModel, _isc.ProtocolSerialization {
  CookidooAccount._({
    this.id,
    required this.spaceUuid,
    required this.email,
    required this.locale,
    required this.accessToken,
    required this.refreshToken,
    required this.expiresAt,
    bool? pushAdditional,
    this.lastError,
    required this.updatedAt,
  }) : pushAdditional = pushAdditional ?? false;

  factory CookidooAccount({
    int? id,
    required _isc.UuidValue spaceUuid,
    required String email,
    required String locale,
    required String accessToken,
    required String refreshToken,
    required DateTime expiresAt,
    bool? pushAdditional,
    String? lastError,
    required DateTime updatedAt,
  }) = _CookidooAccountImpl;

  factory CookidooAccount.fromJson(Map<String, dynamic> jsonSerialization) {
    return CookidooAccount(
      id: jsonSerialization['id'] as int?,
      spaceUuid: _isc.UuidValueJsonExtension.fromJson(jsonSerialization['spaceUuid']),
      email: jsonSerialization['email'] as String,
      locale: jsonSerialization['locale'] as String,
      accessToken: jsonSerialization['accessToken'] as String,
      refreshToken: jsonSerialization['refreshToken'] as String,
      expiresAt: _isc.DateTimeJsonExtension.fromJson(jsonSerialization['expiresAt']),
      pushAdditional: jsonSerialization['pushAdditional'] == null
          ? null
          : _isc.BoolJsonExtension.fromJson(jsonSerialization['pushAdditional']),
      lastError: jsonSerialization['lastError'] as String?,
      updatedAt: _isc.DateTimeJsonExtension.fromJson(jsonSerialization['updatedAt']),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  _isc.UuidValue spaceUuid;

  String email;

  /// Cookidoo localization, e.g. "pl-PL".
  String locale;

  String accessToken;

  String refreshToken;

  DateTime expiresAt;

  /// Also send manual items to Cookidoo's "dodatkowe zakupy" (off by default).
  bool pushAdditional;

  String? lastError;

  DateTime updatedAt;

  /// Returns a shallow copy of this [CookidooAccount]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  CookidooAccount copyWith({
    int? id,
    _isc.UuidValue? spaceUuid,
    String? email,
    String? locale,
    String? accessToken,
    String? refreshToken,
    DateTime? expiresAt,
    bool? pushAdditional,
    String? lastError,
    DateTime? updatedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'CookidooAccount',
      if (id != null) 'id': id,
      'spaceUuid': spaceUuid.toJson(),
      'email': email,
      'locale': locale,
      'accessToken': accessToken,
      'refreshToken': refreshToken,
      'expiresAt': expiresAt.toJson(),
      'pushAdditional': pushAdditional,
      if (lastError != null) 'lastError': lastError,
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'CookidooAccount',
      if (id != null) 'id': id,
      'spaceUuid': spaceUuid.toJson(),
      'email': email,
      'locale': locale,
      'accessToken': accessToken,
      'refreshToken': refreshToken,
      'expiresAt': expiresAt.toJson(),
      'pushAdditional': pushAdditional,
      if (lastError != null) 'lastError': lastError,
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _CookidooAccountImpl extends CookidooAccount {
  _CookidooAccountImpl({
    int? id,
    required _isc.UuidValue spaceUuid,
    required String email,
    required String locale,
    required String accessToken,
    required String refreshToken,
    required DateTime expiresAt,
    bool? pushAdditional,
    String? lastError,
    required DateTime updatedAt,
  }) : super._(
         id: id,
         spaceUuid: spaceUuid,
         email: email,
         locale: locale,
         accessToken: accessToken,
         refreshToken: refreshToken,
         expiresAt: expiresAt,
         pushAdditional: pushAdditional,
         lastError: lastError,
         updatedAt: updatedAt,
       );

  /// Returns a shallow copy of this [CookidooAccount]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  CookidooAccount copyWith({
    Object? id = _Undefined,
    _isc.UuidValue? spaceUuid,
    String? email,
    String? locale,
    String? accessToken,
    String? refreshToken,
    DateTime? expiresAt,
    bool? pushAdditional,
    Object? lastError = _Undefined,
    DateTime? updatedAt,
  }) {
    return CookidooAccount(
      id: id is int? ? id : this.id,
      spaceUuid: spaceUuid ?? this.spaceUuid,
      email: email ?? this.email,
      locale: locale ?? this.locale,
      accessToken: accessToken ?? this.accessToken,
      refreshToken: refreshToken ?? this.refreshToken,
      expiresAt: expiresAt ?? this.expiresAt,
      pushAdditional: pushAdditional ?? this.pushAdditional,
      lastError: lastError is String? ? lastError : this.lastError,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
