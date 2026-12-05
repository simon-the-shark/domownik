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

enum DeadlineType implements _isc.SerializableModel {
  carInsurance,
  carInspection,
  idCard,
  passport,
  drivingLicence,
  warranty,
  lease,
  internetPhone,
  medicalCheck,
  subscription,
  invoice,
  other;

  static DeadlineType fromJson(String name) {
    switch (name) {
      case 'carInsurance':
        return DeadlineType.carInsurance;
      case 'carInspection':
        return DeadlineType.carInspection;
      case 'idCard':
        return DeadlineType.idCard;
      case 'passport':
        return DeadlineType.passport;
      case 'drivingLicence':
        return DeadlineType.drivingLicence;
      case 'warranty':
        return DeadlineType.warranty;
      case 'lease':
        return DeadlineType.lease;
      case 'internetPhone':
        return DeadlineType.internetPhone;
      case 'medicalCheck':
        return DeadlineType.medicalCheck;
      case 'subscription':
        return DeadlineType.subscription;
      case 'invoice':
        return DeadlineType.invoice;
      case 'other':
        return DeadlineType.other;
      default:
        throw ArgumentError('Value "$name" cannot be converted to "DeadlineType"');
    }
  }

  @override
  String toJson() => name;

  @override
  String toString() => name;
}
