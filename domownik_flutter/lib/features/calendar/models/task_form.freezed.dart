// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'task_form.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$TaskForm {

@RfControl(validators: [RequiredValidator()]) String get title;@RfControl<String>() String get notes;
/// Create a copy of TaskForm
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TaskFormCopyWith<TaskForm> get copyWith => _$TaskFormCopyWithImpl<TaskForm>(this as TaskForm, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as TaskForm;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TaskForm&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.notes, _this.notes) || other.notes == _this.notes));
}


@override
int get hashCode {
  final _this = this as TaskForm;
  return Object.hash(runtimeType,_this.title,_this.notes);
}

@override
String toString() {
  final _this = this as TaskForm;
  return 'TaskForm(title: ${_this.title}, notes: ${_this.notes})';
}


}

/// @nodoc
abstract mixin class $TaskFormCopyWith<$Res>  {
  factory $TaskFormCopyWith(TaskForm value, $Res Function(TaskForm) _then) = _$TaskFormCopyWithImpl;
@useResult
$Res call({
@RfControl(validators: [RequiredValidator()]) String title,@RfControl<String>() String notes
});




}
/// @nodoc
class _$TaskFormCopyWithImpl<$Res>
    implements $TaskFormCopyWith<$Res> {
  _$TaskFormCopyWithImpl(this._self, this._then);

  final TaskForm _self;
  final $Res Function(TaskForm) _then;

/// Create a copy of TaskForm
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? title = null,Object? notes = null,}) {
  return _then(TaskForm(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,notes: null == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [TaskForm].
extension TaskFormPatterns on TaskForm {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TaskForm value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TaskForm() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TaskForm value)  $default,){
final _that = this;
switch (_that) {
case _TaskForm():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TaskForm value)?  $default,){
final _that = this;
switch (_that) {
case _TaskForm() when $default != null:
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
case _TaskForm() when $default != null:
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
case _TaskForm():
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
case _TaskForm() when $default != null:
return $default(_that.title,_that.notes);case _:
  return null;

}
}

}

/// @nodoc


class _TaskForm implements TaskForm {
  const _TaskForm({@RfControl(validators: [RequiredValidator()]) this.title = "", @RfControl<String>() this.notes = ""});
  

@override@JsonKey()@RfControl(validators: [RequiredValidator()]) final  String title;
@override@JsonKey()@RfControl<String>() final  String notes;

/// Create a copy of TaskForm
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TaskFormCopyWith<_TaskForm> get copyWith => __$TaskFormCopyWithImpl<_TaskForm>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TaskForm&&(identical(other.title, title) || other.title == title)&&(identical(other.notes, notes) || other.notes == notes));
}


@override
int get hashCode {
    return Object.hash(runtimeType,title,notes);
}

@override
String toString() {
    return 'TaskForm(title: $title, notes: $notes)';
}


}

/// @nodoc
abstract mixin class _$TaskFormCopyWith<$Res> implements $TaskFormCopyWith<$Res> {
  factory _$TaskFormCopyWith(_TaskForm value, $Res Function(_TaskForm) _then) = __$TaskFormCopyWithImpl;
@override @useResult
$Res call({
@RfControl(validators: [RequiredValidator()]) String title,@RfControl<String>() String notes
});




}
/// @nodoc
class __$TaskFormCopyWithImpl<$Res>
    implements _$TaskFormCopyWith<$Res> {
  __$TaskFormCopyWithImpl(this._self, this._then);

  final _TaskForm _self;
  final $Res Function(_TaskForm) _then;

/// Create a copy of TaskForm
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? title = null,Object? notes = null,}) {
  return _then(_TaskForm(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,notes: null == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
