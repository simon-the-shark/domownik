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

/// A recipe read from a web page, to be checked and saved by the user.
abstract class WebRecipe implements _isc.SerializableModel, _isc.ProtocolSerialization {
  WebRecipe._({
    required this.name,
    required this.sourceUrl,
    this.imageUrl,
    this.servings,
    this.minutes,
    required this.ingredients,
    required this.steps,
  });

  factory WebRecipe({
    required String name,
    required String sourceUrl,
    String? imageUrl,
    int? servings,
    int? minutes,
    required List<String> ingredients,
    required List<String> steps,
  }) = _WebRecipeImpl;

  factory WebRecipe.fromJson(Map<String, dynamic> jsonSerialization) {
    return WebRecipe(
      name: jsonSerialization['name'] as String,
      sourceUrl: jsonSerialization['sourceUrl'] as String,
      imageUrl: jsonSerialization['imageUrl'] as String?,
      servings: jsonSerialization['servings'] as int?,
      minutes: jsonSerialization['minutes'] as int?,
      ingredients: _im1tmqz6.Protocol().deserialize<List<String>>(jsonSerialization['ingredients']),
      steps: _im1tmqz6.Protocol().deserialize<List<String>>(jsonSerialization['steps']),
    );
  }

  String name;

  String sourceUrl;

  String? imageUrl;

  int? servings;

  int? minutes;

  List<String> ingredients;

  List<String> steps;

  /// Returns a shallow copy of this [WebRecipe]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  WebRecipe copyWith({
    String? name,
    String? sourceUrl,
    String? imageUrl,
    int? servings,
    int? minutes,
    List<String>? ingredients,
    List<String>? steps,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'WebRecipe',
      'name': name,
      'sourceUrl': sourceUrl,
      if (imageUrl != null) 'imageUrl': imageUrl,
      if (servings != null) 'servings': servings,
      if (minutes != null) 'minutes': minutes,
      'ingredients': ingredients.toJson(),
      'steps': steps.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'WebRecipe',
      'name': name,
      'sourceUrl': sourceUrl,
      if (imageUrl != null) 'imageUrl': imageUrl,
      if (servings != null) 'servings': servings,
      if (minutes != null) 'minutes': minutes,
      'ingredients': ingredients.toJson(),
      'steps': steps.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _WebRecipeImpl extends WebRecipe {
  _WebRecipeImpl({
    required String name,
    required String sourceUrl,
    String? imageUrl,
    int? servings,
    int? minutes,
    required List<String> ingredients,
    required List<String> steps,
  }) : super._(
         name: name,
         sourceUrl: sourceUrl,
         imageUrl: imageUrl,
         servings: servings,
         minutes: minutes,
         ingredients: ingredients,
         steps: steps,
       );

  /// Returns a shallow copy of this [WebRecipe]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  WebRecipe copyWith({
    String? name,
    String? sourceUrl,
    Object? imageUrl = _Undefined,
    Object? servings = _Undefined,
    Object? minutes = _Undefined,
    List<String>? ingredients,
    List<String>? steps,
  }) {
    return WebRecipe(
      name: name ?? this.name,
      sourceUrl: sourceUrl ?? this.sourceUrl,
      imageUrl: imageUrl is String? ? imageUrl : this.imageUrl,
      servings: servings is int? ? servings : this.servings,
      minutes: minutes is int? ? minutes : this.minutes,
      ingredients: ingredients ?? this.ingredients.map((e0) => e0).toList(),
      steps: steps ?? this.steps.map((e0) => e0).toList(),
    );
  }
}
