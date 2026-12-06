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

/// One line of the Cookidoo shopping list: an ingredient of a recipe or an additional item.
abstract class CookidooItem implements _isc.SerializableModel, _isc.ProtocolSerialization {
  CookidooItem._({
    required this.id,
    required this.name,
    this.description,
    this.recipe,
    required this.isOwned,
    required this.additional,
  });

  factory CookidooItem({
    required String id,
    required String name,
    String? description,
    String? recipe,
    required bool isOwned,
    required bool additional,
  }) = _CookidooItemImpl;

  factory CookidooItem.fromJson(Map<String, dynamic> jsonSerialization) {
    return CookidooItem(
      id: jsonSerialization['id'] as String,
      name: jsonSerialization['name'] as String,
      description: jsonSerialization['description'] as String?,
      recipe: jsonSerialization['recipe'] as String?,
      isOwned: _isc.BoolJsonExtension.fromJson(jsonSerialization['isOwned']),
      additional: _isc.BoolJsonExtension.fromJson(jsonSerialization['additional']),
    );
  }

  String id;

  String name;

  /// Quantity and unit as Cookidoo writes them ("200 g").
  String? description;

  /// Recipe title for ingredients; null for additional items.
  String? recipe;

  bool isOwned;

  bool additional;

  /// Returns a shallow copy of this [CookidooItem]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  CookidooItem copyWith({
    String? id,
    String? name,
    String? description,
    String? recipe,
    bool? isOwned,
    bool? additional,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'CookidooItem',
      'id': id,
      'name': name,
      if (description != null) 'description': description,
      if (recipe != null) 'recipe': recipe,
      'isOwned': isOwned,
      'additional': additional,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'CookidooItem',
      'id': id,
      'name': name,
      if (description != null) 'description': description,
      if (recipe != null) 'recipe': recipe,
      'isOwned': isOwned,
      'additional': additional,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _CookidooItemImpl extends CookidooItem {
  _CookidooItemImpl({
    required String id,
    required String name,
    String? description,
    String? recipe,
    required bool isOwned,
    required bool additional,
  }) : super._(id: id, name: name, description: description, recipe: recipe, isOwned: isOwned, additional: additional);

  /// Returns a shallow copy of this [CookidooItem]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  CookidooItem copyWith({
    String? id,
    String? name,
    Object? description = _Undefined,
    Object? recipe = _Undefined,
    bool? isOwned,
    bool? additional,
  }) {
    return CookidooItem(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description is String? ? description : this.description,
      recipe: recipe is String? ? recipe : this.recipe,
      isOwned: isOwned ?? this.isOwned,
      additional: additional ?? this.additional,
    );
  }
}
