// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'line_form.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$LineForm {

@RfControl(validators: [RequiredValidator()]) String get name;@RfControl(validators: [RequiredValidator(), AmountValidator()]) String get price;@RfControl(validators: [AmountValidator()]) String get discount;
/// Create a copy of LineForm
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LineFormCopyWith<LineForm> get copyWith => _$LineFormCopyWithImpl<LineForm>(this as LineForm, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as LineForm;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LineForm&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.price, _this.price) || other.price == _this.price)&&(identical(other.discount, _this.discount) || other.discount == _this.discount));
}


@override
int get hashCode {
  final _this = this as LineForm;
  return Object.hash(runtimeType,_this.name,_this.price,_this.discount);
}

@override
String toString() {
  final _this = this as LineForm;
  return 'LineForm(name: ${_this.name}, price: ${_this.price}, discount: ${_this.discount})';
}


}

/// @nodoc
abstract mixin class $LineFormCopyWith<$Res>  {
  factory $LineFormCopyWith(LineForm value, $Res Function(LineForm) _then) = _$LineFormCopyWithImpl;
@useResult
$Res call({
@RfControl(validators: [RequiredValidator()]) String name,@RfControl(validators: [RequiredValidator(), AmountValidator()]) String price,@RfControl(validators: [AmountValidator()]) String discount
});




}
/// @nodoc
class _$LineFormCopyWithImpl<$Res>
    implements $LineFormCopyWith<$Res> {
  _$LineFormCopyWithImpl(this._self, this._then);

  final LineForm _self;
  final $Res Function(LineForm) _then;

/// Create a copy of LineForm
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? price = null,Object? discount = null,}) {
  return _then(LineForm(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as String,discount: null == discount ? _self.discount : discount // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [LineForm].
extension LineFormPatterns on LineForm {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LineForm value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LineForm() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LineForm value)  $default,){
final _that = this;
switch (_that) {
case _LineForm():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LineForm value)?  $default,){
final _that = this;
switch (_that) {
case _LineForm() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@RfControl(validators: [RequiredValidator()])  String name, @RfControl(validators: [RequiredValidator(), AmountValidator()])  String price, @RfControl(validators: [AmountValidator()])  String discount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LineForm() when $default != null:
return $default(_that.name,_that.price,_that.discount);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@RfControl(validators: [RequiredValidator()])  String name, @RfControl(validators: [RequiredValidator(), AmountValidator()])  String price, @RfControl(validators: [AmountValidator()])  String discount)  $default,) {final _that = this;
switch (_that) {
case _LineForm():
return $default(_that.name,_that.price,_that.discount);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@RfControl(validators: [RequiredValidator()])  String name, @RfControl(validators: [RequiredValidator(), AmountValidator()])  String price, @RfControl(validators: [AmountValidator()])  String discount)?  $default,) {final _that = this;
switch (_that) {
case _LineForm() when $default != null:
return $default(_that.name,_that.price,_that.discount);case _:
  return null;

}
}

}

/// @nodoc


class _LineForm implements LineForm {
  const _LineForm({@RfControl(validators: [RequiredValidator()]) this.name = "", @RfControl(validators: [RequiredValidator(), AmountValidator()]) this.price = "", @RfControl(validators: [AmountValidator()]) this.discount = ""});
  

@override@JsonKey()@RfControl(validators: [RequiredValidator()]) final  String name;
@override@JsonKey()@RfControl(validators: [RequiredValidator(), AmountValidator()]) final  String price;
@override@JsonKey()@RfControl(validators: [AmountValidator()]) final  String discount;

/// Create a copy of LineForm
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LineFormCopyWith<_LineForm> get copyWith => __$LineFormCopyWithImpl<_LineForm>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LineForm&&(identical(other.name, name) || other.name == name)&&(identical(other.price, price) || other.price == price)&&(identical(other.discount, discount) || other.discount == discount));
}


@override
int get hashCode {
    return Object.hash(runtimeType,name,price,discount);
}

@override
String toString() {
    return 'LineForm(name: $name, price: $price, discount: $discount)';
}


}

/// @nodoc
abstract mixin class _$LineFormCopyWith<$Res> implements $LineFormCopyWith<$Res> {
  factory _$LineFormCopyWith(_LineForm value, $Res Function(_LineForm) _then) = __$LineFormCopyWithImpl;
@override @useResult
$Res call({
@RfControl(validators: [RequiredValidator()]) String name,@RfControl(validators: [RequiredValidator(), AmountValidator()]) String price,@RfControl(validators: [AmountValidator()]) String discount
});




}
/// @nodoc
class __$LineFormCopyWithImpl<$Res>
    implements _$LineFormCopyWith<$Res> {
  __$LineFormCopyWithImpl(this._self, this._then);

  final _LineForm _self;
  final $Res Function(_LineForm) _then;

/// Create a copy of LineForm
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? price = null,Object? discount = null,}) {
  return _then(_LineForm(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as String,discount: null == discount ? _self.discount : discount // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
