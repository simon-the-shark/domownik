// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'scheme_form.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SchemeForm {

@RfControl(validators: [RequiredValidator()]) String get name;
/// Create a copy of SchemeForm
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SchemeFormCopyWith<SchemeForm> get copyWith => _$SchemeFormCopyWithImpl<SchemeForm>(this as SchemeForm, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SchemeForm;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SchemeForm&&(identical(other.name, _this.name) || other.name == _this.name));
}


@override
int get hashCode {
  final _this = this as SchemeForm;
  return Object.hash(runtimeType,_this.name);
}

@override
String toString() {
  final _this = this as SchemeForm;
  return 'SchemeForm(name: ${_this.name})';
}


}

/// @nodoc
abstract mixin class $SchemeFormCopyWith<$Res>  {
  factory $SchemeFormCopyWith(SchemeForm value, $Res Function(SchemeForm) _then) = _$SchemeFormCopyWithImpl;
@useResult
$Res call({
@RfControl(validators: [RequiredValidator()]) String name
});




}
/// @nodoc
class _$SchemeFormCopyWithImpl<$Res>
    implements $SchemeFormCopyWith<$Res> {
  _$SchemeFormCopyWithImpl(this._self, this._then);

  final SchemeForm _self;
  final $Res Function(SchemeForm) _then;

/// Create a copy of SchemeForm
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,}) {
  return _then(SchemeForm(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [SchemeForm].
extension SchemeFormPatterns on SchemeForm {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SchemeForm value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SchemeForm() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SchemeForm value)  $default,){
final _that = this;
switch (_that) {
case _SchemeForm():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SchemeForm value)?  $default,){
final _that = this;
switch (_that) {
case _SchemeForm() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@RfControl(validators: [RequiredValidator()])  String name)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SchemeForm() when $default != null:
return $default(_that.name);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@RfControl(validators: [RequiredValidator()])  String name)  $default,) {final _that = this;
switch (_that) {
case _SchemeForm():
return $default(_that.name);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@RfControl(validators: [RequiredValidator()])  String name)?  $default,) {final _that = this;
switch (_that) {
case _SchemeForm() when $default != null:
return $default(_that.name);case _:
  return null;

}
}

}

/// @nodoc


class _SchemeForm implements SchemeForm {
  const _SchemeForm({@RfControl(validators: [RequiredValidator()]) this.name = ""});
  

@override@JsonKey()@RfControl(validators: [RequiredValidator()]) final  String name;

/// Create a copy of SchemeForm
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SchemeFormCopyWith<_SchemeForm> get copyWith => __$SchemeFormCopyWithImpl<_SchemeForm>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SchemeForm&&(identical(other.name, name) || other.name == name));
}


@override
int get hashCode {
    return Object.hash(runtimeType,name);
}

@override
String toString() {
    return 'SchemeForm(name: $name)';
}


}

/// @nodoc
abstract mixin class _$SchemeFormCopyWith<$Res> implements $SchemeFormCopyWith<$Res> {
  factory _$SchemeFormCopyWith(_SchemeForm value, $Res Function(_SchemeForm) _then) = __$SchemeFormCopyWithImpl;
@override @useResult
$Res call({
@RfControl(validators: [RequiredValidator()]) String name
});




}
/// @nodoc
class __$SchemeFormCopyWithImpl<$Res>
    implements _$SchemeFormCopyWith<$Res> {
  __$SchemeFormCopyWithImpl(this._self, this._then);

  final _SchemeForm _self;
  final $Res Function(_SchemeForm) _then;

/// Create a copy of SchemeForm
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,}) {
  return _then(_SchemeForm(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
