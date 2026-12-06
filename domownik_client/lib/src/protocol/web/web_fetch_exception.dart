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

import '../web/web_fetch_error.dart' as _iplw01v5;

/// A server-side fetch (recipe page, NBP rate) failed: invalidUrl (not a public http(s) address), unreachable
/// (the site did not answer), notFound (no recipe on the page, no rate for that day).
abstract class WebFetchException
    implements _isc.SerializableException, _isc.SerializableModel, _isc.ProtocolSerialization {
  WebFetchException._({required this.reason});

  factory WebFetchException({required _iplw01v5.WebFetchError reason}) = _WebFetchExceptionImpl;

  factory WebFetchException.fromJson(Map<String, dynamic> jsonSerialization) {
    return WebFetchException(reason: _iplw01v5.WebFetchError.fromJson((jsonSerialization['reason'] as String)));
  }

  _iplw01v5.WebFetchError reason;

  /// Returns a shallow copy of this [WebFetchException]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  WebFetchException copyWith({_iplw01v5.WebFetchError? reason});
  @override
  Map<String, dynamic> toJson() {
    return {'__className__': 'WebFetchException', 'reason': reason.toJson()};
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {'__className__': 'WebFetchException', 'reason': reason.toJson()};
  }

  @override
  String toString() {
    return 'WebFetchException(reason: $reason)';
  }
}

class _WebFetchExceptionImpl extends WebFetchException {
  _WebFetchExceptionImpl({required _iplw01v5.WebFetchError reason}) : super._(reason: reason);

  /// Returns a shallow copy of this [WebFetchException]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  WebFetchException copyWith({_iplw01v5.WebFetchError? reason}) {
    return WebFetchException(reason: reason ?? this.reason);
  }
}
