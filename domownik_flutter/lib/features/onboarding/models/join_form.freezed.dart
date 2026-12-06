// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'join_form.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$JoinForm {

@RfControl(validators: [RequiredValidator()]) String get code;@RfControl(validators: [RequiredValidator()]) String get myName;
/// Create a copy of JoinForm
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$JoinFormCopyWith<JoinForm> get copyWith => _$JoinFormCopyWithImpl<JoinForm>(this as JoinForm, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as JoinForm;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is JoinForm&&(identical(other.code, _this.code) || other.code == _this.code)&&(identical(other.myName, _this.myName) || other.myName == _this.myName));
}


@override
int get hashCode {
  final _this = this as JoinForm;
  return Object.hash(runtimeType,_this.code,_this.myName);
}

@override
String toString() {
  final _this = this as JoinForm;
  return 'JoinForm(code: ${_this.code}, myName: ${_this.myName})';
}


}

/// @nodoc
abstract mixin class $JoinFormCopyWith<$Res>  {
  factory $JoinFormCopyWith(JoinForm value, $Res Function(JoinForm) _then) = _$JoinFormCopyWithImpl;
@useResult
$Res call({
@RfControl(validators: [RequiredValidator()]) String code,@RfControl(validators: [RequiredValidator()]) String myName
});




}
/// @nodoc
class _$JoinFormCopyWithImpl<$Res>
    implements $JoinFormCopyWith<$Res> {
  _$JoinFormCopyWithImpl(this._self, this._then);

  final JoinForm _self;
  final $Res Function(JoinForm) _then;

/// Create a copy of JoinForm
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? code = null,Object? myName = null,}) {
  return _then(JoinForm(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,myName: null == myName ? _self.myName : myName // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [JoinForm].
extension JoinFormPatterns on JoinForm {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _JoinForm value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _JoinForm() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _JoinForm value)  $default,){
final _that = this;
switch (_that) {
case _JoinForm():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _JoinForm value)?  $default,){
final _that = this;
switch (_that) {
case _JoinForm() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@RfControl(validators: [RequiredValidator()])  String code, @RfControl(validators: [RequiredValidator()])  String myName)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _JoinForm() when $default != null:
return $default(_that.code,_that.myName);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@RfControl(validators: [RequiredValidator()])  String code, @RfControl(validators: [RequiredValidator()])  String myName)  $default,) {final _that = this;
switch (_that) {
case _JoinForm():
return $default(_that.code,_that.myName);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@RfControl(validators: [RequiredValidator()])  String code, @RfControl(validators: [RequiredValidator()])  String myName)?  $default,) {final _that = this;
switch (_that) {
case _JoinForm() when $default != null:
return $default(_that.code,_that.myName);case _:
  return null;

}
}

}

/// @nodoc


class _JoinForm implements JoinForm {
  const _JoinForm({@RfControl(validators: [RequiredValidator()]) this.code = "", @RfControl(validators: [RequiredValidator()]) this.myName = ""});
  

@override@JsonKey()@RfControl(validators: [RequiredValidator()]) final  String code;
@override@JsonKey()@RfControl(validators: [RequiredValidator()]) final  String myName;

/// Create a copy of JoinForm
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$JoinFormCopyWith<_JoinForm> get copyWith => __$JoinFormCopyWithImpl<_JoinForm>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _JoinForm&&(identical(other.code, code) || other.code == code)&&(identical(other.myName, myName) || other.myName == myName));
}


@override
int get hashCode {
    return Object.hash(runtimeType,code,myName);
}

@override
String toString() {
    return 'JoinForm(code: $code, myName: $myName)';
}


}

/// @nodoc
abstract mixin class _$JoinFormCopyWith<$Res> implements $JoinFormCopyWith<$Res> {
  factory _$JoinFormCopyWith(_JoinForm value, $Res Function(_JoinForm) _then) = __$JoinFormCopyWithImpl;
@override @useResult
$Res call({
@RfControl(validators: [RequiredValidator()]) String code,@RfControl(validators: [RequiredValidator()]) String myName
});




}
/// @nodoc
class __$JoinFormCopyWithImpl<$Res>
    implements _$JoinFormCopyWith<$Res> {
  __$JoinFormCopyWithImpl(this._self, this._then);

  final _JoinForm _self;
  final $Res Function(_JoinForm) _then;

/// Create a copy of JoinForm
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? code = null,Object? myName = null,}) {
  return _then(_JoinForm(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,myName: null == myName ? _self.myName : myName // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
