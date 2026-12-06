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

import '../attachments/attachment_error.dart' as _ig0gjs7z;

abstract class AttachmentException
    implements _isc.SerializableException, _isc.SerializableModel, _isc.ProtocolSerialization {
  AttachmentException._({required this.reason});

  factory AttachmentException({required _ig0gjs7z.AttachmentError reason}) = _AttachmentExceptionImpl;

  factory AttachmentException.fromJson(Map<String, dynamic> jsonSerialization) {
    return AttachmentException(reason: _ig0gjs7z.AttachmentError.fromJson((jsonSerialization['reason'] as String)));
  }

  _ig0gjs7z.AttachmentError reason;

  /// Returns a shallow copy of this [AttachmentException]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  AttachmentException copyWith({_ig0gjs7z.AttachmentError? reason});
  @override
  Map<String, dynamic> toJson() {
    return {'__className__': 'AttachmentException', 'reason': reason.toJson()};
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {'__className__': 'AttachmentException', 'reason': reason.toJson()};
  }

  @override
  String toString() {
    return 'AttachmentException(reason: $reason)';
  }
}

class _AttachmentExceptionImpl extends AttachmentException {
  _AttachmentExceptionImpl({required _ig0gjs7z.AttachmentError reason}) : super._(reason: reason);

  /// Returns a shallow copy of this [AttachmentException]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  AttachmentException copyWith({_ig0gjs7z.AttachmentError? reason}) {
    return AttachmentException(reason: reason ?? this.reason);
  }
}
