// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'event_form.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$EventForm {

@RfControl(validators: [RequiredValidator()]) String get title;@RfControl(validators: [TimeValidator()]) String get start;@RfControl(validators: [TimeValidator()]) String get end;@RfControl<String>() String get place;@RfControl<String>() String get notes;
/// Create a copy of EventForm
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EventFormCopyWith<EventForm> get copyWith => _$EventFormCopyWithImpl<EventForm>(this as EventForm, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as EventForm;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EventForm&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.start, _this.start) || other.start == _this.start)&&(identical(other.end, _this.end) || other.end == _this.end)&&(identical(other.place, _this.place) || other.place == _this.place)&&(identical(other.notes, _this.notes) || other.notes == _this.notes));
}


@override
int get hashCode {
  final _this = this as EventForm;
  return Object.hash(runtimeType,_this.title,_this.start,_this.end,_this.place,_this.notes);
}

@override
String toString() {
  final _this = this as EventForm;
  return 'EventForm(title: ${_this.title}, start: ${_this.start}, end: ${_this.end}, place: ${_this.place}, notes: ${_this.notes})';
}


}

/// @nodoc
abstract mixin class $EventFormCopyWith<$Res>  {
  factory $EventFormCopyWith(EventForm value, $Res Function(EventForm) _then) = _$EventFormCopyWithImpl;
@useResult
$Res call({
@RfControl(validators: [RequiredValidator()]) String title,@RfControl(validators: [TimeValidator()]) String start,@RfControl(validators: [TimeValidator()]) String end,@RfControl<String>() String place,@RfControl<String>() String notes
});




}
/// @nodoc
class _$EventFormCopyWithImpl<$Res>
    implements $EventFormCopyWith<$Res> {
  _$EventFormCopyWithImpl(this._self, this._then);

  final EventForm _self;
  final $Res Function(EventForm) _then;

/// Create a copy of EventForm
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? title = null,Object? start = null,Object? end = null,Object? place = null,Object? notes = null,}) {
  return _then(EventForm(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,start: null == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as String,end: null == end ? _self.end : end // ignore: cast_nullable_to_non_nullable
as String,place: null == place ? _self.place : place // ignore: cast_nullable_to_non_nullable
as String,notes: null == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [EventForm].
extension EventFormPatterns on EventForm {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _EventForm value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _EventForm() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _EventForm value)  $default,){
final _that = this;
switch (_that) {
case _EventForm():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _EventForm value)?  $default,){
final _that = this;
switch (_that) {
case _EventForm() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@RfControl(validators: [RequiredValidator()])  String title, @RfControl(validators: [TimeValidator()])  String start, @RfControl(validators: [TimeValidator()])  String end, @RfControl<String>()  String place, @RfControl<String>()  String notes)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _EventForm() when $default != null:
return $default(_that.title,_that.start,_that.end,_that.place,_that.notes);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@RfControl(validators: [RequiredValidator()])  String title, @RfControl(validators: [TimeValidator()])  String start, @RfControl(validators: [TimeValidator()])  String end, @RfControl<String>()  String place, @RfControl<String>()  String notes)  $default,) {final _that = this;
switch (_that) {
case _EventForm():
return $default(_that.title,_that.start,_that.end,_that.place,_that.notes);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@RfControl(validators: [RequiredValidator()])  String title, @RfControl(validators: [TimeValidator()])  String start, @RfControl(validators: [TimeValidator()])  String end, @RfControl<String>()  String place, @RfControl<String>()  String notes)?  $default,) {final _that = this;
switch (_that) {
case _EventForm() when $default != null:
return $default(_that.title,_that.start,_that.end,_that.place,_that.notes);case _:
  return null;

}
}

}

/// @nodoc


class _EventForm implements EventForm {
  const _EventForm({@RfControl(validators: [RequiredValidator()]) this.title = "", @RfControl(validators: [TimeValidator()]) this.start = "", @RfControl(validators: [TimeValidator()]) this.end = "", @RfControl<String>() this.place = "", @RfControl<String>() this.notes = ""});
  

@override@JsonKey()@RfControl(validators: [RequiredValidator()]) final  String title;
@override@JsonKey()@RfControl(validators: [TimeValidator()]) final  String start;
@override@JsonKey()@RfControl(validators: [TimeValidator()]) final  String end;
@override@JsonKey()@RfControl<String>() final  String place;
@override@JsonKey()@RfControl<String>() final  String notes;

/// Create a copy of EventForm
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EventFormCopyWith<_EventForm> get copyWith => __$EventFormCopyWithImpl<_EventForm>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _EventForm&&(identical(other.title, title) || other.title == title)&&(identical(other.start, start) || other.start == start)&&(identical(other.end, end) || other.end == end)&&(identical(other.place, place) || other.place == place)&&(identical(other.notes, notes) || other.notes == notes));
}


@override
int get hashCode {
    return Object.hash(runtimeType,title,start,end,place,notes);
}

@override
String toString() {
    return 'EventForm(title: $title, start: $start, end: $end, place: $place, notes: $notes)';
}


}

/// @nodoc
abstract mixin class _$EventFormCopyWith<$Res> implements $EventFormCopyWith<$Res> {
  factory _$EventFormCopyWith(_EventForm value, $Res Function(_EventForm) _then) = __$EventFormCopyWithImpl;
@override @useResult
$Res call({
@RfControl(validators: [RequiredValidator()]) String title,@RfControl(validators: [TimeValidator()]) String start,@RfControl(validators: [TimeValidator()]) String end,@RfControl<String>() String place,@RfControl<String>() String notes
});




}
/// @nodoc
class __$EventFormCopyWithImpl<$Res>
    implements _$EventFormCopyWith<$Res> {
  __$EventFormCopyWithImpl(this._self, this._then);

  final _EventForm _self;
  final $Res Function(_EventForm) _then;

/// Create a copy of EventForm
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? title = null,Object? start = null,Object? end = null,Object? place = null,Object? notes = null,}) {
  return _then(_EventForm(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,start: null == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as String,end: null == end ? _self.end : end // ignore: cast_nullable_to_non_nullable
as String,place: null == place ? _self.place : place // ignore: cast_nullable_to_non_nullable
as String,notes: null == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
