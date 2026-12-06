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

enum ExpenseCategory implements _isc.SerializableModel {
  groceries,
  home,
  bills,
  transport,
  health,
  cosmetics,
  eatingOut,
  entertainment,
  clothes,
  gifts,
  travel,
  other;

  static ExpenseCategory fromJson(String name) {
    switch (name) {
      case 'groceries':
        return ExpenseCategory.groceries;
      case 'home':
        return ExpenseCategory.home;
      case 'bills':
        return ExpenseCategory.bills;
      case 'transport':
        return ExpenseCategory.transport;
      case 'health':
        return ExpenseCategory.health;
      case 'cosmetics':
        return ExpenseCategory.cosmetics;
      case 'eatingOut':
        return ExpenseCategory.eatingOut;
      case 'entertainment':
        return ExpenseCategory.entertainment;
      case 'clothes':
        return ExpenseCategory.clothes;
      case 'gifts':
        return ExpenseCategory.gifts;
      case 'travel':
        return ExpenseCategory.travel;
      case 'other':
        return ExpenseCategory.other;
      default:
        throw ArgumentError('Value "$name" cannot be converted to "ExpenseCategory"');
    }
  }

  @override
  String toJson() => name;

  @override
  String toString() => name;
}
