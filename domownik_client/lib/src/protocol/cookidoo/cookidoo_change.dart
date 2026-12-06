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

/// A check-off made in the app, to apply in Cookidoo.
abstract class CookidooChange implements _isc.SerializableModel, _isc.ProtocolSerialization {
  CookidooChange._({required this.id, required this.isOwned, required this.additional});

  factory CookidooChange({required String id, required bool isOwned, required bool additional}) = _CookidooChangeImpl;

  factory CookidooChange.fromJson(Map<String, dynamic> jsonSerialization) {
    return CookidooChange(
      id: jsonSerialization['id'] as String,
      isOwned: _isc.BoolJsonExtension.fromJson(jsonSerialization['isOwned']),
      additional: _isc.BoolJsonExtension.fromJson(jsonSerialization['additional']),
    );
  }

  String id;

  bool isOwned;

  bool additional;

  /// Returns a shallow copy of this [CookidooChange]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  CookidooChange copyWith({String? id, bool? isOwned, bool? additional});
  @override
  Map<String, dynamic> toJson() {
    return {'__className__': 'CookidooChange', 'id': id, 'isOwned': isOwned, 'additional': additional};
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {'__className__': 'CookidooChange', 'id': id, 'isOwned': isOwned, 'additional': additional};
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _CookidooChangeImpl extends CookidooChange {
  _CookidooChangeImpl({required String id, required bool isOwned, required bool additional})
    : super._(id: id, isOwned: isOwned, additional: additional);

  /// Returns a shallow copy of this [CookidooChange]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  CookidooChange copyWith({String? id, bool? isOwned, bool? additional}) {
    return CookidooChange(
      id: id ?? this.id,
      isOwned: isOwned ?? this.isOwned,
      additional: additional ?? this.additional,
    );
  }
}
