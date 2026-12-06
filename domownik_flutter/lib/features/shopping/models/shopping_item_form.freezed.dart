// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'shopping_item_form.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ShoppingItemForm {

@RfControl(validators: [RequiredValidator()]) String get name;@RfControl(validators: [DecimalValidator()]) String get quantity;@RfControl<String>() String get unit;
/// Create a copy of ShoppingItemForm
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ShoppingItemFormCopyWith<ShoppingItemForm> get copyWith => _$ShoppingItemFormCopyWithImpl<ShoppingItemForm>(this as ShoppingItemForm, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ShoppingItemForm;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ShoppingItemForm&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.quantity, _this.quantity) || other.quantity == _this.quantity)&&(identical(other.unit, _this.unit) || other.unit == _this.unit));
}


@override
int get hashCode {
  final _this = this as ShoppingItemForm;
  return Object.hash(runtimeType,_this.name,_this.quantity,_this.unit);
}

@override
String toString() {
  final _this = this as ShoppingItemForm;
  return 'ShoppingItemForm(name: ${_this.name}, quantity: ${_this.quantity}, unit: ${_this.unit})';
}


}

/// @nodoc
abstract mixin class $ShoppingItemFormCopyWith<$Res>  {
  factory $ShoppingItemFormCopyWith(ShoppingItemForm value, $Res Function(ShoppingItemForm) _then) = _$ShoppingItemFormCopyWithImpl;
@useResult
$Res call({
@RfControl(validators: [RequiredValidator()]) String name,@RfControl(validators: [DecimalValidator()]) String quantity,@RfControl<String>() String unit
});




}
/// @nodoc
class _$ShoppingItemFormCopyWithImpl<$Res>
    implements $ShoppingItemFormCopyWith<$Res> {
  _$ShoppingItemFormCopyWithImpl(this._self, this._then);

  final ShoppingItemForm _self;
  final $Res Function(ShoppingItemForm) _then;

/// Create a copy of ShoppingItemForm
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? quantity = null,Object? unit = null,}) {
  return _then(ShoppingItemForm(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as String,unit: null == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [ShoppingItemForm].
extension ShoppingItemFormPatterns on ShoppingItemForm {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ShoppingItemForm value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ShoppingItemForm() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ShoppingItemForm value)  $default,){
final _that = this;
switch (_that) {
case _ShoppingItemForm():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ShoppingItemForm value)?  $default,){
final _that = this;
switch (_that) {
case _ShoppingItemForm() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@RfControl(validators: [RequiredValidator()])  String name, @RfControl(validators: [DecimalValidator()])  String quantity, @RfControl<String>()  String unit)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ShoppingItemForm() when $default != null:
return $default(_that.name,_that.quantity,_that.unit);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@RfControl(validators: [RequiredValidator()])  String name, @RfControl(validators: [DecimalValidator()])  String quantity, @RfControl<String>()  String unit)  $default,) {final _that = this;
switch (_that) {
case _ShoppingItemForm():
return $default(_that.name,_that.quantity,_that.unit);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@RfControl(validators: [RequiredValidator()])  String name, @RfControl(validators: [DecimalValidator()])  String quantity, @RfControl<String>()  String unit)?  $default,) {final _that = this;
switch (_that) {
case _ShoppingItemForm() when $default != null:
return $default(_that.name,_that.quantity,_that.unit);case _:
  return null;

}
}

}

/// @nodoc


class _ShoppingItemForm implements ShoppingItemForm {
  const _ShoppingItemForm({@RfControl(validators: [RequiredValidator()]) this.name = "", @RfControl(validators: [DecimalValidator()]) this.quantity = "", @RfControl<String>() this.unit = ""});
  

@override@JsonKey()@RfControl(validators: [RequiredValidator()]) final  String name;
@override@JsonKey()@RfControl(validators: [DecimalValidator()]) final  String quantity;
@override@JsonKey()@RfControl<String>() final  String unit;

/// Create a copy of ShoppingItemForm
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ShoppingItemFormCopyWith<_ShoppingItemForm> get copyWith => __$ShoppingItemFormCopyWithImpl<_ShoppingItemForm>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ShoppingItemForm&&(identical(other.name, name) || other.name == name)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.unit, unit) || other.unit == unit));
}


@override
int get hashCode {
    return Object.hash(runtimeType,name,quantity,unit);
}

@override
String toString() {
    return 'ShoppingItemForm(name: $name, quantity: $quantity, unit: $unit)';
}


}

/// @nodoc
abstract mixin class _$ShoppingItemFormCopyWith<$Res> implements $ShoppingItemFormCopyWith<$Res> {
  factory _$ShoppingItemFormCopyWith(_ShoppingItemForm value, $Res Function(_ShoppingItemForm) _then) = __$ShoppingItemFormCopyWithImpl;
@override @useResult
$Res call({
@RfControl(validators: [RequiredValidator()]) String name,@RfControl(validators: [DecimalValidator()]) String quantity,@RfControl<String>() String unit
});




}
/// @nodoc
class __$ShoppingItemFormCopyWithImpl<$Res>
    implements _$ShoppingItemFormCopyWith<$Res> {
  __$ShoppingItemFormCopyWithImpl(this._self, this._then);

  final _ShoppingItemForm _self;
  final $Res Function(_ShoppingItemForm) _then;

/// Create a copy of ShoppingItemForm
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? quantity = null,Object? unit = null,}) {
  return _then(_ShoppingItemForm(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as String,unit: null == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
