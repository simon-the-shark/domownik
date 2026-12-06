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

/// The household address and its trusted senders, for the settings screen.
abstract class MailboxInfo implements _isc.SerializableModel, _isc.ProtocolSerialization {
  MailboxInfo._({this.address, required this.ownAddresses, required this.trustedSenders});

  factory MailboxInfo({String? address, required List<String> ownAddresses, required List<String> trustedSenders}) =
      _MailboxInfoImpl;

  factory MailboxInfo.fromJson(Map<String, dynamic> jsonSerialization) {
    return MailboxInfo(
      address: jsonSerialization['address'] as String?,
      ownAddresses: _im1tmqz6.Protocol().deserialize<List<String>>(jsonSerialization['ownAddresses']),
      trustedSenders: _im1tmqz6.Protocol().deserialize<List<String>>(jsonSerialization['trustedSenders']),
    );
  }

  /// Null when the server has no IMAP mailbox configured.
  String? address;

  List<String> ownAddresses;

  List<String> trustedSenders;

  /// Returns a shallow copy of this [MailboxInfo]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  MailboxInfo copyWith({String? address, List<String>? ownAddresses, List<String>? trustedSenders});
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'MailboxInfo',
      if (address != null) 'address': address,
      'ownAddresses': ownAddresses.toJson(),
      'trustedSenders': trustedSenders.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'MailboxInfo',
      if (address != null) 'address': address,
      'ownAddresses': ownAddresses.toJson(),
      'trustedSenders': trustedSenders.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _MailboxInfoImpl extends MailboxInfo {
  _MailboxInfoImpl({String? address, required List<String> ownAddresses, required List<String> trustedSenders})
    : super._(address: address, ownAddresses: ownAddresses, trustedSenders: trustedSenders);

  /// Returns a shallow copy of this [MailboxInfo]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  MailboxInfo copyWith({Object? address = _Undefined, List<String>? ownAddresses, List<String>? trustedSenders}) {
    return MailboxInfo(
      address: address is String? ? address : this.address,
      ownAddresses: ownAddresses ?? this.ownAddresses.map((e0) => e0).toList(),
      trustedSenders: trustedSenders ?? this.trustedSenders.map((e0) => e0).toList(),
    );
  }
}
