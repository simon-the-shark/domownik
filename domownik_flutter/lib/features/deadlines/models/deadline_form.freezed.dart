// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'deadline_form.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$DeadlineForm {

@RfControl(validators: [RequiredValidator()]) String get title;@RfControl<String>() String get notes;
/// Create a copy of DeadlineForm
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DeadlineFormCopyWith<DeadlineForm> get copyWith => _$DeadlineFormCopyWithImpl<DeadlineForm>(this as DeadlineForm, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as DeadlineForm;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DeadlineForm&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.notes, _this.notes) || other.notes == _this.notes));
}


@override
int get hashCode {
  final _this = this as DeadlineForm;
  return Object.hash(runtimeType,_this.title,_this.notes);
}

@override
String toString() {
  final _this = this as DeadlineForm;
  return 'DeadlineForm(title: ${_this.title}, notes: ${_this.notes})';
}


}

/// @nodoc
abstract mixin class $DeadlineFormCopyWith<$Res>  {
  factory $DeadlineFormCopyWith(DeadlineForm value, $Res Function(DeadlineForm) _then) = _$DeadlineFormCopyWithImpl;
@useResult
$Res call({
@RfControl(validators: [RequiredValidator()]) String title,@RfControl<String>() String notes
});




}
/// @nodoc
class _$DeadlineFormCopyWithImpl<$Res>
    implements $DeadlineFormCopyWith<$Res> {
  _$DeadlineFormCopyWithImpl(this._self, this._then);

  final DeadlineForm _self;
  final $Res Function(DeadlineForm) _then;

/// Create a copy of DeadlineForm
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? title = null,Object? notes = null,}) {
  return _then(DeadlineForm(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,notes: null == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [DeadlineForm].
extension DeadlineFormPatterns on DeadlineForm {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DeadlineForm value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DeadlineForm() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DeadlineForm value)  $default,){
final _that = this;
switch (_that) {
case _DeadlineForm():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DeadlineForm value)?  $default,){
final _that = this;
switch (_that) {
case _DeadlineForm() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@RfControl(validators: [RequiredValidator()])  String title, @RfControl<String>()  String notes)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DeadlineForm() when $default != null:
return $default(_that.title,_that.notes);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@RfControl(validators: [RequiredValidator()])  String title, @RfControl<String>()  String notes)  $default,) {final _that = this;
switch (_that) {
case _DeadlineForm():
return $default(_that.title,_that.notes);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@RfControl(validators: [RequiredValidator()])  String title, @RfControl<String>()  String notes)?  $default,) {final _that = this;
switch (_that) {
case _DeadlineForm() when $default != null:
return $default(_that.title,_that.notes);case _:
  return null;

}
}

}

/// @nodoc


class _DeadlineForm implements DeadlineForm {
  const _DeadlineForm({@RfControl(validators: [RequiredValidator()]) this.title = "", @RfControl<String>() this.notes = ""});
  

@override@JsonKey()@RfControl(validators: [RequiredValidator()]) final  String title;
@override@JsonKey()@RfControl<String>() final  String notes;

/// Create a copy of DeadlineForm
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DeadlineFormCopyWith<_DeadlineForm> get copyWith => __$DeadlineFormCopyWithImpl<_DeadlineForm>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DeadlineForm&&(identical(other.title, title) || other.title == title)&&(identical(other.notes, notes) || other.notes == notes));
}


@override
int get hashCode {
    return Object.hash(runtimeType,title,notes);
}

@override
String toString() {
    return 'DeadlineForm(title: $title, notes: $notes)';
}


}

/// @nodoc
abstract mixin class _$DeadlineFormCopyWith<$Res> implements $DeadlineFormCopyWith<$Res> {
  factory _$DeadlineFormCopyWith(_DeadlineForm value, $Res Function(_DeadlineForm) _then) = __$DeadlineFormCopyWithImpl;
@override @useResult
$Res call({
@RfControl(validators: [RequiredValidator()]) String title,@RfControl<String>() String notes
});




}
/// @nodoc
class __$DeadlineFormCopyWithImpl<$Res>
    implements _$DeadlineFormCopyWith<$Res> {
  __$DeadlineFormCopyWithImpl(this._self, this._then);

  final _DeadlineForm _self;
  final $Res Function(_DeadlineForm) _then;

/// Create a copy of DeadlineForm
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? title = null,Object? notes = null,}) {
  return _then(_DeadlineForm(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,notes: null == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
