// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'household_form.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$HouseholdForm {

@RfControl(validators: [RequiredValidator()]) String get householdName;@RfControl(validators: [RequiredValidator()]) String get myName;
/// Create a copy of HouseholdForm
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HouseholdFormCopyWith<HouseholdForm> get copyWith => _$HouseholdFormCopyWithImpl<HouseholdForm>(this as HouseholdForm, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as HouseholdForm;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HouseholdForm&&(identical(other.householdName, _this.householdName) || other.householdName == _this.householdName)&&(identical(other.myName, _this.myName) || other.myName == _this.myName));
}


@override
int get hashCode {
  final _this = this as HouseholdForm;
  return Object.hash(runtimeType,_this.householdName,_this.myName);
}

@override
String toString() {
  final _this = this as HouseholdForm;
  return 'HouseholdForm(householdName: ${_this.householdName}, myName: ${_this.myName})';
}


}

/// @nodoc
abstract mixin class $HouseholdFormCopyWith<$Res>  {
  factory $HouseholdFormCopyWith(HouseholdForm value, $Res Function(HouseholdForm) _then) = _$HouseholdFormCopyWithImpl;
@useResult
$Res call({
@RfControl(validators: [RequiredValidator()]) String householdName,@RfControl(validators: [RequiredValidator()]) String myName
});




}
/// @nodoc
class _$HouseholdFormCopyWithImpl<$Res>
    implements $HouseholdFormCopyWith<$Res> {
  _$HouseholdFormCopyWithImpl(this._self, this._then);

  final HouseholdForm _self;
  final $Res Function(HouseholdForm) _then;

/// Create a copy of HouseholdForm
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? householdName = null,Object? myName = null,}) {
  return _then(HouseholdForm(
householdName: null == householdName ? _self.householdName : householdName // ignore: cast_nullable_to_non_nullable
as String,myName: null == myName ? _self.myName : myName // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [HouseholdForm].
extension HouseholdFormPatterns on HouseholdForm {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HouseholdForm value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HouseholdForm() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HouseholdForm value)  $default,){
final _that = this;
switch (_that) {
case _HouseholdForm():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HouseholdForm value)?  $default,){
final _that = this;
switch (_that) {
case _HouseholdForm() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@RfControl(validators: [RequiredValidator()])  String householdName, @RfControl(validators: [RequiredValidator()])  String myName)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HouseholdForm() when $default != null:
return $default(_that.householdName,_that.myName);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@RfControl(validators: [RequiredValidator()])  String householdName, @RfControl(validators: [RequiredValidator()])  String myName)  $default,) {final _that = this;
switch (_that) {
case _HouseholdForm():
return $default(_that.householdName,_that.myName);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@RfControl(validators: [RequiredValidator()])  String householdName, @RfControl(validators: [RequiredValidator()])  String myName)?  $default,) {final _that = this;
switch (_that) {
case _HouseholdForm() when $default != null:
return $default(_that.householdName,_that.myName);case _:
  return null;

}
}

}

/// @nodoc


class _HouseholdForm implements HouseholdForm {
  const _HouseholdForm({@RfControl(validators: [RequiredValidator()]) this.householdName = "", @RfControl(validators: [RequiredValidator()]) this.myName = ""});
  

@override@JsonKey()@RfControl(validators: [RequiredValidator()]) final  String householdName;
@override@JsonKey()@RfControl(validators: [RequiredValidator()]) final  String myName;

/// Create a copy of HouseholdForm
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HouseholdFormCopyWith<_HouseholdForm> get copyWith => __$HouseholdFormCopyWithImpl<_HouseholdForm>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _HouseholdForm&&(identical(other.householdName, householdName) || other.householdName == householdName)&&(identical(other.myName, myName) || other.myName == myName));
}


@override
int get hashCode {
    return Object.hash(runtimeType,householdName,myName);
}

@override
String toString() {
    return 'HouseholdForm(householdName: $householdName, myName: $myName)';
}


}

/// @nodoc
abstract mixin class _$HouseholdFormCopyWith<$Res> implements $HouseholdFormCopyWith<$Res> {
  factory _$HouseholdFormCopyWith(_HouseholdForm value, $Res Function(_HouseholdForm) _then) = __$HouseholdFormCopyWithImpl;
@override @useResult
$Res call({
@RfControl(validators: [RequiredValidator()]) String householdName,@RfControl(validators: [RequiredValidator()]) String myName
});




}
/// @nodoc
class __$HouseholdFormCopyWithImpl<$Res>
    implements _$HouseholdFormCopyWith<$Res> {
  __$HouseholdFormCopyWithImpl(this._self, this._then);

  final _HouseholdForm _self;
  final $Res Function(_HouseholdForm) _then;

/// Create a copy of HouseholdForm
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? householdName = null,Object? myName = null,}) {
  return _then(_HouseholdForm(
householdName: null == householdName ? _self.householdName : householdName // ignore: cast_nullable_to_non_nullable
as String,myName: null == myName ? _self.myName : myName // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
