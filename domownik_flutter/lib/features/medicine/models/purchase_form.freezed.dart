// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'purchase_form.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PurchaseForm {

@RfControl<String>() String get quantity;@RfControl(validators: [CountValidator()]) String get units;
/// Create a copy of PurchaseForm
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PurchaseFormCopyWith<PurchaseForm> get copyWith => _$PurchaseFormCopyWithImpl<PurchaseForm>(this as PurchaseForm, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PurchaseForm;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PurchaseForm&&(identical(other.quantity, _this.quantity) || other.quantity == _this.quantity)&&(identical(other.units, _this.units) || other.units == _this.units));
}


@override
int get hashCode {
  final _this = this as PurchaseForm;
  return Object.hash(runtimeType,_this.quantity,_this.units);
}

@override
String toString() {
  final _this = this as PurchaseForm;
  return 'PurchaseForm(quantity: ${_this.quantity}, units: ${_this.units})';
}


}

/// @nodoc
abstract mixin class $PurchaseFormCopyWith<$Res>  {
  factory $PurchaseFormCopyWith(PurchaseForm value, $Res Function(PurchaseForm) _then) = _$PurchaseFormCopyWithImpl;
@useResult
$Res call({
@RfControl<String>() String quantity,@RfControl(validators: [CountValidator()]) String units
});




}
/// @nodoc
class _$PurchaseFormCopyWithImpl<$Res>
    implements $PurchaseFormCopyWith<$Res> {
  _$PurchaseFormCopyWithImpl(this._self, this._then);

  final PurchaseForm _self;
  final $Res Function(PurchaseForm) _then;

/// Create a copy of PurchaseForm
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? quantity = null,Object? units = null,}) {
  return _then(PurchaseForm(
quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as String,units: null == units ? _self.units : units // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [PurchaseForm].
extension PurchaseFormPatterns on PurchaseForm {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PurchaseForm value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PurchaseForm() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PurchaseForm value)  $default,){
final _that = this;
switch (_that) {
case _PurchaseForm():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PurchaseForm value)?  $default,){
final _that = this;
switch (_that) {
case _PurchaseForm() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@RfControl<String>()  String quantity, @RfControl(validators: [CountValidator()])  String units)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PurchaseForm() when $default != null:
return $default(_that.quantity,_that.units);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@RfControl<String>()  String quantity, @RfControl(validators: [CountValidator()])  String units)  $default,) {final _that = this;
switch (_that) {
case _PurchaseForm():
return $default(_that.quantity,_that.units);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@RfControl<String>()  String quantity, @RfControl(validators: [CountValidator()])  String units)?  $default,) {final _that = this;
switch (_that) {
case _PurchaseForm() when $default != null:
return $default(_that.quantity,_that.units);case _:
  return null;

}
}

}

/// @nodoc


class _PurchaseForm implements PurchaseForm {
  const _PurchaseForm({@RfControl<String>() this.quantity = "", @RfControl(validators: [CountValidator()]) this.units = ""});
  

@override@JsonKey()@RfControl<String>() final  String quantity;
@override@JsonKey()@RfControl(validators: [CountValidator()]) final  String units;

/// Create a copy of PurchaseForm
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PurchaseFormCopyWith<_PurchaseForm> get copyWith => __$PurchaseFormCopyWithImpl<_PurchaseForm>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PurchaseForm&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.units, units) || other.units == units));
}


@override
int get hashCode {
    return Object.hash(runtimeType,quantity,units);
}

@override
String toString() {
    return 'PurchaseForm(quantity: $quantity, units: $units)';
}


}

/// @nodoc
abstract mixin class _$PurchaseFormCopyWith<$Res> implements $PurchaseFormCopyWith<$Res> {
  factory _$PurchaseFormCopyWith(_PurchaseForm value, $Res Function(_PurchaseForm) _then) = __$PurchaseFormCopyWithImpl;
@override @useResult
$Res call({
@RfControl<String>() String quantity,@RfControl(validators: [CountValidator()]) String units
});




}
/// @nodoc
class __$PurchaseFormCopyWithImpl<$Res>
    implements _$PurchaseFormCopyWith<$Res> {
  __$PurchaseFormCopyWithImpl(this._self, this._then);

  final _PurchaseForm _self;
  final $Res Function(_PurchaseForm) _then;

/// Create a copy of PurchaseForm
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? quantity = null,Object? units = null,}) {
  return _then(_PurchaseForm(
quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as String,units: null == units ? _self.units : units // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
