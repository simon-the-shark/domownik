// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'charge_form.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ChargeForm {

@RfControl(validators: [RequiredValidator()]) String get title;@RfControl(validators: [RequiredValidator(), AmountValidator()]) String get amount;@RfControl(validators: [RequiredValidator(), DayOfMonthValidator()]) String get day;
/// Create a copy of ChargeForm
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChargeFormCopyWith<ChargeForm> get copyWith => _$ChargeFormCopyWithImpl<ChargeForm>(this as ChargeForm, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ChargeForm;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChargeForm&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.amount, _this.amount) || other.amount == _this.amount)&&(identical(other.day, _this.day) || other.day == _this.day));
}


@override
int get hashCode {
  final _this = this as ChargeForm;
  return Object.hash(runtimeType,_this.title,_this.amount,_this.day);
}

@override
String toString() {
  final _this = this as ChargeForm;
  return 'ChargeForm(title: ${_this.title}, amount: ${_this.amount}, day: ${_this.day})';
}


}

/// @nodoc
abstract mixin class $ChargeFormCopyWith<$Res>  {
  factory $ChargeFormCopyWith(ChargeForm value, $Res Function(ChargeForm) _then) = _$ChargeFormCopyWithImpl;
@useResult
$Res call({
@RfControl(validators: [RequiredValidator()]) String title,@RfControl(validators: [RequiredValidator(), AmountValidator()]) String amount,@RfControl(validators: [RequiredValidator(), DayOfMonthValidator()]) String day
});




}
/// @nodoc
class _$ChargeFormCopyWithImpl<$Res>
    implements $ChargeFormCopyWith<$Res> {
  _$ChargeFormCopyWithImpl(this._self, this._then);

  final ChargeForm _self;
  final $Res Function(ChargeForm) _then;

/// Create a copy of ChargeForm
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? title = null,Object? amount = null,Object? day = null,}) {
  return _then(ChargeForm(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as String,day: null == day ? _self.day : day // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [ChargeForm].
extension ChargeFormPatterns on ChargeForm {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ChargeForm value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ChargeForm() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ChargeForm value)  $default,){
final _that = this;
switch (_that) {
case _ChargeForm():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ChargeForm value)?  $default,){
final _that = this;
switch (_that) {
case _ChargeForm() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@RfControl(validators: [RequiredValidator()])  String title, @RfControl(validators: [RequiredValidator(), AmountValidator()])  String amount, @RfControl(validators: [RequiredValidator(), DayOfMonthValidator()])  String day)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ChargeForm() when $default != null:
return $default(_that.title,_that.amount,_that.day);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@RfControl(validators: [RequiredValidator()])  String title, @RfControl(validators: [RequiredValidator(), AmountValidator()])  String amount, @RfControl(validators: [RequiredValidator(), DayOfMonthValidator()])  String day)  $default,) {final _that = this;
switch (_that) {
case _ChargeForm():
return $default(_that.title,_that.amount,_that.day);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@RfControl(validators: [RequiredValidator()])  String title, @RfControl(validators: [RequiredValidator(), AmountValidator()])  String amount, @RfControl(validators: [RequiredValidator(), DayOfMonthValidator()])  String day)?  $default,) {final _that = this;
switch (_that) {
case _ChargeForm() when $default != null:
return $default(_that.title,_that.amount,_that.day);case _:
  return null;

}
}

}

/// @nodoc


class _ChargeForm implements ChargeForm {
  const _ChargeForm({@RfControl(validators: [RequiredValidator()]) this.title = "", @RfControl(validators: [RequiredValidator(), AmountValidator()]) this.amount = "", @RfControl(validators: [RequiredValidator(), DayOfMonthValidator()]) this.day = "1"});
  

@override@JsonKey()@RfControl(validators: [RequiredValidator()]) final  String title;
@override@JsonKey()@RfControl(validators: [RequiredValidator(), AmountValidator()]) final  String amount;
@override@JsonKey()@RfControl(validators: [RequiredValidator(), DayOfMonthValidator()]) final  String day;

/// Create a copy of ChargeForm
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChargeFormCopyWith<_ChargeForm> get copyWith => __$ChargeFormCopyWithImpl<_ChargeForm>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ChargeForm&&(identical(other.title, title) || other.title == title)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.day, day) || other.day == day));
}


@override
int get hashCode {
    return Object.hash(runtimeType,title,amount,day);
}

@override
String toString() {
    return 'ChargeForm(title: $title, amount: $amount, day: $day)';
}


}

/// @nodoc
abstract mixin class _$ChargeFormCopyWith<$Res> implements $ChargeFormCopyWith<$Res> {
  factory _$ChargeFormCopyWith(_ChargeForm value, $Res Function(_ChargeForm) _then) = __$ChargeFormCopyWithImpl;
@override @useResult
$Res call({
@RfControl(validators: [RequiredValidator()]) String title,@RfControl(validators: [RequiredValidator(), AmountValidator()]) String amount,@RfControl(validators: [RequiredValidator(), DayOfMonthValidator()]) String day
});




}
/// @nodoc
class __$ChargeFormCopyWithImpl<$Res>
    implements _$ChargeFormCopyWith<$Res> {
  __$ChargeFormCopyWithImpl(this._self, this._then);

  final _ChargeForm _self;
  final $Res Function(_ChargeForm) _then;

/// Create a copy of ChargeForm
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? title = null,Object? amount = null,Object? day = null,}) {
  return _then(_ChargeForm(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as String,day: null == day ? _self.day : day // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
