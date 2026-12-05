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

/// Invitation code for the second person. Server only: the code grants access to the household space.
abstract class HouseholdInvite implements _isc.SerializableModel, _isc.ProtocolSerialization {
  HouseholdInvite._({
    this.id,
    required this.code,
    required this.spaceUuid,
    required this.createdBy,
    required this.expiresAt,
    this.usedBy,
  });

  factory HouseholdInvite({
    int? id,
    required String code,
    required _isc.UuidValue spaceUuid,
    required _isc.UuidValue createdBy,
    required DateTime expiresAt,
    _isc.UuidValue? usedBy,
  }) = _HouseholdInviteImpl;

  factory HouseholdInvite.fromJson(Map<String, dynamic> jsonSerialization) {
    return HouseholdInvite(
      id: jsonSerialization['id'] as int?,
      code: jsonSerialization['code'] as String,
      spaceUuid: _isc.UuidValueJsonExtension.fromJson(jsonSerialization['spaceUuid']),
      createdBy: _isc.UuidValueJsonExtension.fromJson(jsonSerialization['createdBy']),
      expiresAt: _isc.DateTimeJsonExtension.fromJson(jsonSerialization['expiresAt']),
      usedBy: jsonSerialization['usedBy'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(jsonSerialization['usedBy']),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  String code;

  _isc.UuidValue spaceUuid;

  _isc.UuidValue createdBy;

  DateTime expiresAt;

  _isc.UuidValue? usedBy;

  /// Returns a shallow copy of this [HouseholdInvite]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  HouseholdInvite copyWith({
    int? id,
    String? code,
    _isc.UuidValue? spaceUuid,
    _isc.UuidValue? createdBy,
    DateTime? expiresAt,
    _isc.UuidValue? usedBy = const _isc.$UndefinedUuidValue(),
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'HouseholdInvite',
      if (id != null) 'id': id,
      'code': code,
      'spaceUuid': spaceUuid.toJson(),
      'createdBy': createdBy.toJson(),
      'expiresAt': expiresAt.toJson(),
      if (usedBy != null) 'usedBy': usedBy?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'HouseholdInvite',
      if (id != null) 'id': id,
      'code': code,
      'spaceUuid': spaceUuid.toJson(),
      'createdBy': createdBy.toJson(),
      'expiresAt': expiresAt.toJson(),
      if (usedBy != null) 'usedBy': usedBy?.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _HouseholdInviteImpl extends HouseholdInvite {
  _HouseholdInviteImpl({
    int? id,
    required String code,
    required _isc.UuidValue spaceUuid,
    required _isc.UuidValue createdBy,
    required DateTime expiresAt,
    _isc.UuidValue? usedBy,
  }) : super._(id: id, code: code, spaceUuid: spaceUuid, createdBy: createdBy, expiresAt: expiresAt, usedBy: usedBy);

  /// Returns a shallow copy of this [HouseholdInvite]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  HouseholdInvite copyWith({
    Object? id = _Undefined,
    String? code,
    _isc.UuidValue? spaceUuid,
    _isc.UuidValue? createdBy,
    DateTime? expiresAt,
    _isc.UuidValue? usedBy = const _isc.$UndefinedUuidValue(),
  }) {
    return HouseholdInvite(
      id: id is int? ? id : this.id,
      code: code ?? this.code,
      spaceUuid: spaceUuid ?? this.spaceUuid,
      createdBy: createdBy ?? this.createdBy,
      expiresAt: expiresAt ?? this.expiresAt,
      usedBy: usedBy is _isc.UndefinedSentinel ? this.usedBy : usedBy,
    );
  }
}
