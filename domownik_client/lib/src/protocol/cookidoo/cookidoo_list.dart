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

import '../cookidoo/cookidoo_item.dart' as _iaeqfnfb;

/// The Cookidoo shopping list after applying the app's changes.
abstract class CookidooList implements _isc.SerializableModel, _isc.ProtocolSerialization {
  CookidooList._({required this.items});

  factory CookidooList({required List<_iaeqfnfb.CookidooItem> items}) = _CookidooListImpl;

  factory CookidooList.fromJson(Map<String, dynamic> jsonSerialization) {
    return CookidooList(
      items: _im1tmqz6.Protocol().deserialize<List<_iaeqfnfb.CookidooItem>>(jsonSerialization['items']),
    );
  }

  List<_iaeqfnfb.CookidooItem> items;

  /// Returns a shallow copy of this [CookidooList]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  CookidooList copyWith({List<_iaeqfnfb.CookidooItem>? items});
  @override
  Map<String, dynamic> toJson() {
    return {'__className__': 'CookidooList', 'items': items.toJson(valueToJson: (v) => v.toJson())};
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {'__className__': 'CookidooList', 'items': items.toJson(valueToJson: (v) => v.toJsonForProtocol())};
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _CookidooListImpl extends CookidooList {
  _CookidooListImpl({required List<_iaeqfnfb.CookidooItem> items}) : super._(items: items);

  /// Returns a shallow copy of this [CookidooList]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  CookidooList copyWith({List<_iaeqfnfb.CookidooItem>? items}) {
    return CookidooList(items: items ?? this.items.map((e0) => e0.copyWith()).toList());
  }
}
