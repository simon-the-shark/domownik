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
import 'package:domownik_client/src/protocol/protocol.dart' as _im1tmqz6;
import 'package:serverpod_client/serverpod_client.dart' as _isc;

/// The household e-mail address. Server only: the address is the IMAP mailbox's plus alias with [code].
abstract class HouseholdMailbox implements _isc.SerializableModel, _isc.ProtocolSerialization {
  HouseholdMailbox._({
    this.id,
    required this.spaceUuid,
    required this.code,
    required this.ownerUserId,
    required this.trustedSenders,
    required this.createdAt,
  });

  factory HouseholdMailbox({
    int? id,
    required _isc.UuidValue spaceUuid,
    required String code,
    required _isc.UuidValue ownerUserId,
    required List<String> trustedSenders,
    required DateTime createdAt,
  }) = _HouseholdMailboxImpl;

  factory HouseholdMailbox.fromJson(Map<String, dynamic> jsonSerialization) {
    return HouseholdMailbox(
      id: jsonSerialization['id'] as int?,
      spaceUuid: _isc.UuidValueJsonExtension.fromJson(jsonSerialization['spaceUuid']),
      code: jsonSerialization['code'] as String,
      ownerUserId: _isc.UuidValueJsonExtension.fromJson(jsonSerialization['ownerUserId']),
      trustedSenders: _im1tmqz6.Protocol().deserialize<List<String>>(jsonSerialization['trustedSenders']),
      createdAt: _isc.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  _isc.UuidValue spaceUuid;

  /// Lowercase alias, the part after "+" in the address.
  String code;

  /// Member whose identity the server uses to write delivered messages into the household space.
  _isc.UuidValue ownerUserId;

  /// Addresses allowed to send besides your own accounts (automatic forwarding from suppliers).
  List<String> trustedSenders;

  DateTime createdAt;

  /// Returns a shallow copy of this [HouseholdMailbox]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  HouseholdMailbox copyWith({
    int? id,
    _isc.UuidValue? spaceUuid,
    String? code,
    _isc.UuidValue? ownerUserId,
    List<String>? trustedSenders,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'HouseholdMailbox',
      if (id != null) 'id': id,
      'spaceUuid': spaceUuid.toJson(),
      'code': code,
      'ownerUserId': ownerUserId.toJson(),
      'trustedSenders': trustedSenders.toJson(),
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'HouseholdMailbox',
      if (id != null) 'id': id,
      'spaceUuid': spaceUuid.toJson(),
      'code': code,
      'ownerUserId': ownerUserId.toJson(),
      'trustedSenders': trustedSenders.toJson(),
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _HouseholdMailboxImpl extends HouseholdMailbox {
  _HouseholdMailboxImpl({
    int? id,
    required _isc.UuidValue spaceUuid,
    required String code,
    required _isc.UuidValue ownerUserId,
    required List<String> trustedSenders,
    required DateTime createdAt,
  }) : super._(
         id: id,
         spaceUuid: spaceUuid,
         code: code,
         ownerUserId: ownerUserId,
         trustedSenders: trustedSenders,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [HouseholdMailbox]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  HouseholdMailbox copyWith({
    Object? id = _Undefined,
    _isc.UuidValue? spaceUuid,
    String? code,
    _isc.UuidValue? ownerUserId,
    List<String>? trustedSenders,
    DateTime? createdAt,
  }) {
    return HouseholdMailbox(
      id: id is int? ? id : this.id,
      spaceUuid: spaceUuid ?? this.spaceUuid,
      code: code ?? this.code,
      ownerUserId: ownerUserId ?? this.ownerUserId,
      trustedSenders: trustedSenders ?? this.trustedSenders.map((e0) => e0).toList(),
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
