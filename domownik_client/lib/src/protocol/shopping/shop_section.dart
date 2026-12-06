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

enum ShopSection implements _isc.SerializableModel {
  vegetables,
  bakery,
  dairy,
  meat,
  dry,
  frozen,
  drinks,
  sweets,
  household,
  cosmetics,
  pharmacy,
  other;

  static ShopSection fromJson(String name) {
    switch (name) {
      case 'vegetables':
        return ShopSection.vegetables;
      case 'bakery':
        return ShopSection.bakery;
      case 'dairy':
        return ShopSection.dairy;
      case 'meat':
        return ShopSection.meat;
      case 'dry':
        return ShopSection.dry;
      case 'frozen':
        return ShopSection.frozen;
      case 'drinks':
        return ShopSection.drinks;
      case 'sweets':
        return ShopSection.sweets;
      case 'household':
        return ShopSection.household;
      case 'cosmetics':
        return ShopSection.cosmetics;
      case 'pharmacy':
        return ShopSection.pharmacy;
      case 'other':
        return ShopSection.other;
      default:
        throw ArgumentError('Value "$name" cannot be converted to "ShopSection"');
    }
  }

  @override
  String toJson() => name;

  @override
  String toString() => name;
}
