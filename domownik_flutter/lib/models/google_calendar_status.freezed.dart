// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'google_calendar_status.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$GoogleCalendarStatus {

/// Google client ids are configured in `.env`.
 bool get available; bool get enabled; String? get email; bool get syncing; DateTime? get lastSyncAt; GoogleSyncError? get error;
/// Create a copy of GoogleCalendarStatus
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GoogleCalendarStatusCopyWith<GoogleCalendarStatus> get copyWith => _$GoogleCalendarStatusCopyWithImpl<GoogleCalendarStatus>(this as GoogleCalendarStatus, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as GoogleCalendarStatus;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GoogleCalendarStatus&&(identical(other.available, _this.available) || other.available == _this.available)&&(identical(other.enabled, _this.enabled) || other.enabled == _this.enabled)&&(identical(other.email, _this.email) || other.email == _this.email)&&(identical(other.syncing, _this.syncing) || other.syncing == _this.syncing)&&(identical(other.lastSyncAt, _this.lastSyncAt) || other.lastSyncAt == _this.lastSyncAt)&&(identical(other.error, _this.error) || other.error == _this.error));
}


@override
int get hashCode {
  final _this = this as GoogleCalendarStatus;
  return Object.hash(runtimeType,_this.available,_this.enabled,_this.email,_this.syncing,_this.lastSyncAt,_this.error);
}

@override
String toString() {
  final _this = this as GoogleCalendarStatus;
  return 'GoogleCalendarStatus(available: ${_this.available}, enabled: ${_this.enabled}, email: ${_this.email}, syncing: ${_this.syncing}, lastSyncAt: ${_this.lastSyncAt}, error: ${_this.error})';
}


}

/// @nodoc
abstract mixin class $GoogleCalendarStatusCopyWith<$Res>  {
  factory $GoogleCalendarStatusCopyWith(GoogleCalendarStatus value, $Res Function(GoogleCalendarStatus) _then) = _$GoogleCalendarStatusCopyWithImpl;
@useResult
$Res call({
 bool available, bool enabled, String? email, bool syncing, DateTime? lastSyncAt, GoogleSyncError? error
});




}
/// @nodoc
class _$GoogleCalendarStatusCopyWithImpl<$Res>
    implements $GoogleCalendarStatusCopyWith<$Res> {
  _$GoogleCalendarStatusCopyWithImpl(this._self, this._then);

  final GoogleCalendarStatus _self;
  final $Res Function(GoogleCalendarStatus) _then;

/// Create a copy of GoogleCalendarStatus
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? available = null,Object? enabled = null,Object? email = freezed,Object? syncing = null,Object? lastSyncAt = freezed,Object? error = freezed,}) {
  return _then(GoogleCalendarStatus(
available: null == available ? _self.available : available // ignore: cast_nullable_to_non_nullable
as bool,enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,syncing: null == syncing ? _self.syncing : syncing // ignore: cast_nullable_to_non_nullable
as bool,lastSyncAt: freezed == lastSyncAt ? _self.lastSyncAt : lastSyncAt // ignore: cast_nullable_to_non_nullable
as DateTime?,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as GoogleSyncError?,
  ));
}

}


/// Adds pattern-matching-related methods to [GoogleCalendarStatus].
extension GoogleCalendarStatusPatterns on GoogleCalendarStatus {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GoogleCalendarStatus value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GoogleCalendarStatus() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GoogleCalendarStatus value)  $default,){
final _that = this;
switch (_that) {
case _GoogleCalendarStatus():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GoogleCalendarStatus value)?  $default,){
final _that = this;
switch (_that) {
case _GoogleCalendarStatus() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool available,  bool enabled,  String? email,  bool syncing,  DateTime? lastSyncAt,  GoogleSyncError? error)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GoogleCalendarStatus() when $default != null:
return $default(_that.available,_that.enabled,_that.email,_that.syncing,_that.lastSyncAt,_that.error);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool available,  bool enabled,  String? email,  bool syncing,  DateTime? lastSyncAt,  GoogleSyncError? error)  $default,) {final _that = this;
switch (_that) {
case _GoogleCalendarStatus():
return $default(_that.available,_that.enabled,_that.email,_that.syncing,_that.lastSyncAt,_that.error);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool available,  bool enabled,  String? email,  bool syncing,  DateTime? lastSyncAt,  GoogleSyncError? error)?  $default,) {final _that = this;
switch (_that) {
case _GoogleCalendarStatus() when $default != null:
return $default(_that.available,_that.enabled,_that.email,_that.syncing,_that.lastSyncAt,_that.error);case _:
  return null;

}
}

}

/// @nodoc


class _GoogleCalendarStatus implements GoogleCalendarStatus {
  const _GoogleCalendarStatus({this.available = false, this.enabled = false, this.email, this.syncing = false, this.lastSyncAt, this.error});
  

/// Google client ids are configured in `.env`.
@override@JsonKey() final  bool available;
@override@JsonKey() final  bool enabled;
@override final  String? email;
@override@JsonKey() final  bool syncing;
@override final  DateTime? lastSyncAt;
@override final  GoogleSyncError? error;

/// Create a copy of GoogleCalendarStatus
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GoogleCalendarStatusCopyWith<_GoogleCalendarStatus> get copyWith => __$GoogleCalendarStatusCopyWithImpl<_GoogleCalendarStatus>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GoogleCalendarStatus&&(identical(other.available, available) || other.available == available)&&(identical(other.enabled, enabled) || other.enabled == enabled)&&(identical(other.email, email) || other.email == email)&&(identical(other.syncing, syncing) || other.syncing == syncing)&&(identical(other.lastSyncAt, lastSyncAt) || other.lastSyncAt == lastSyncAt)&&(identical(other.error, error) || other.error == error));
}


@override
int get hashCode {
    return Object.hash(runtimeType,available,enabled,email,syncing,lastSyncAt,error);
}

@override
String toString() {
    return 'GoogleCalendarStatus(available: $available, enabled: $enabled, email: $email, syncing: $syncing, lastSyncAt: $lastSyncAt, error: $error)';
}


}

/// @nodoc
abstract mixin class _$GoogleCalendarStatusCopyWith<$Res> implements $GoogleCalendarStatusCopyWith<$Res> {
  factory _$GoogleCalendarStatusCopyWith(_GoogleCalendarStatus value, $Res Function(_GoogleCalendarStatus) _then) = __$GoogleCalendarStatusCopyWithImpl;
@override @useResult
$Res call({
 bool available, bool enabled, String? email, bool syncing, DateTime? lastSyncAt, GoogleSyncError? error
});




}
/// @nodoc
class __$GoogleCalendarStatusCopyWithImpl<$Res>
    implements _$GoogleCalendarStatusCopyWith<$Res> {
  __$GoogleCalendarStatusCopyWithImpl(this._self, this._then);

  final _GoogleCalendarStatus _self;
  final $Res Function(_GoogleCalendarStatus) _then;

/// Create a copy of GoogleCalendarStatus
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? available = null,Object? enabled = null,Object? email = freezed,Object? syncing = null,Object? lastSyncAt = freezed,Object? error = freezed,}) {
  return _then(_GoogleCalendarStatus(
available: null == available ? _self.available : available // ignore: cast_nullable_to_non_nullable
as bool,enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,syncing: null == syncing ? _self.syncing : syncing // ignore: cast_nullable_to_non_nullable
as bool,lastSyncAt: freezed == lastSyncAt ? _self.lastSyncAt : lastSyncAt // ignore: cast_nullable_to_non_nullable
as DateTime?,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as GoogleSyncError?,
  ));
}


}

// dart format on
