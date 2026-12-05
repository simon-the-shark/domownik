// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'medicine_form.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$MedicineForm {

@RfControl(validators: [RequiredValidator()]) String get name;@RfControl<String>() String get substance;@RfControl<String>() String get strength;@RfControl<String>() String get quantity;@RfControl<String>() String get location;@RfControl<String>() String get notes;@RfControl(validators: [CountValidator()]) String get stock;@RfControl(validators: [CountValidator()]) String get wearDays;
/// Create a copy of MedicineForm
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MedicineFormCopyWith<MedicineForm> get copyWith => _$MedicineFormCopyWithImpl<MedicineForm>(this as MedicineForm, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as MedicineForm;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MedicineForm&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.substance, _this.substance) || other.substance == _this.substance)&&(identical(other.strength, _this.strength) || other.strength == _this.strength)&&(identical(other.quantity, _this.quantity) || other.quantity == _this.quantity)&&(identical(other.location, _this.location) || other.location == _this.location)&&(identical(other.notes, _this.notes) || other.notes == _this.notes)&&(identical(other.stock, _this.stock) || other.stock == _this.stock)&&(identical(other.wearDays, _this.wearDays) || other.wearDays == _this.wearDays));
}


@override
int get hashCode {
  final _this = this as MedicineForm;
  return Object.hash(runtimeType,_this.name,_this.substance,_this.strength,_this.quantity,_this.location,_this.notes,_this.stock,_this.wearDays);
}

@override
String toString() {
  final _this = this as MedicineForm;
  return 'MedicineForm(name: ${_this.name}, substance: ${_this.substance}, strength: ${_this.strength}, quantity: ${_this.quantity}, location: ${_this.location}, notes: ${_this.notes}, stock: ${_this.stock}, wearDays: ${_this.wearDays})';
}


}

/// @nodoc
abstract mixin class $MedicineFormCopyWith<$Res>  {
  factory $MedicineFormCopyWith(MedicineForm value, $Res Function(MedicineForm) _then) = _$MedicineFormCopyWithImpl;
@useResult
$Res call({
@RfControl(validators: [RequiredValidator()]) String name,@RfControl<String>() String substance,@RfControl<String>() String strength,@RfControl<String>() String quantity,@RfControl<String>() String location,@RfControl<String>() String notes,@RfControl(validators: [CountValidator()]) String stock,@RfControl(validators: [CountValidator()]) String wearDays
});




}
/// @nodoc
class _$MedicineFormCopyWithImpl<$Res>
    implements $MedicineFormCopyWith<$Res> {
  _$MedicineFormCopyWithImpl(this._self, this._then);

  final MedicineForm _self;
  final $Res Function(MedicineForm) _then;

/// Create a copy of MedicineForm
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? substance = null,Object? strength = null,Object? quantity = null,Object? location = null,Object? notes = null,Object? stock = null,Object? wearDays = null,}) {
  return _then(MedicineForm(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,substance: null == substance ? _self.substance : substance // ignore: cast_nullable_to_non_nullable
as String,strength: null == strength ? _self.strength : strength // ignore: cast_nullable_to_non_nullable
as String,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as String,location: null == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as String,notes: null == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String,stock: null == stock ? _self.stock : stock // ignore: cast_nullable_to_non_nullable
as String,wearDays: null == wearDays ? _self.wearDays : wearDays // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [MedicineForm].
extension MedicineFormPatterns on MedicineForm {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MedicineForm value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MedicineForm() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MedicineForm value)  $default,){
final _that = this;
switch (_that) {
case _MedicineForm():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MedicineForm value)?  $default,){
final _that = this;
switch (_that) {
case _MedicineForm() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@RfControl(validators: [RequiredValidator()])  String name, @RfControl<String>()  String substance, @RfControl<String>()  String strength, @RfControl<String>()  String quantity, @RfControl<String>()  String location, @RfControl<String>()  String notes, @RfControl(validators: [CountValidator()])  String stock, @RfControl(validators: [CountValidator()])  String wearDays)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MedicineForm() when $default != null:
return $default(_that.name,_that.substance,_that.strength,_that.quantity,_that.location,_that.notes,_that.stock,_that.wearDays);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@RfControl(validators: [RequiredValidator()])  String name, @RfControl<String>()  String substance, @RfControl<String>()  String strength, @RfControl<String>()  String quantity, @RfControl<String>()  String location, @RfControl<String>()  String notes, @RfControl(validators: [CountValidator()])  String stock, @RfControl(validators: [CountValidator()])  String wearDays)  $default,) {final _that = this;
switch (_that) {
case _MedicineForm():
return $default(_that.name,_that.substance,_that.strength,_that.quantity,_that.location,_that.notes,_that.stock,_that.wearDays);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@RfControl(validators: [RequiredValidator()])  String name, @RfControl<String>()  String substance, @RfControl<String>()  String strength, @RfControl<String>()  String quantity, @RfControl<String>()  String location, @RfControl<String>()  String notes, @RfControl(validators: [CountValidator()])  String stock, @RfControl(validators: [CountValidator()])  String wearDays)?  $default,) {final _that = this;
switch (_that) {
case _MedicineForm() when $default != null:
return $default(_that.name,_that.substance,_that.strength,_that.quantity,_that.location,_that.notes,_that.stock,_that.wearDays);case _:
  return null;

}
}

}

/// @nodoc


class _MedicineForm implements MedicineForm {
  const _MedicineForm({@RfControl(validators: [RequiredValidator()]) this.name = "", @RfControl<String>() this.substance = "", @RfControl<String>() this.strength = "", @RfControl<String>() this.quantity = "", @RfControl<String>() this.location = "", @RfControl<String>() this.notes = "", @RfControl(validators: [CountValidator()]) this.stock = "", @RfControl(validators: [CountValidator()]) this.wearDays = ""});
  

@override@JsonKey()@RfControl(validators: [RequiredValidator()]) final  String name;
@override@JsonKey()@RfControl<String>() final  String substance;
@override@JsonKey()@RfControl<String>() final  String strength;
@override@JsonKey()@RfControl<String>() final  String quantity;
@override@JsonKey()@RfControl<String>() final  String location;
@override@JsonKey()@RfControl<String>() final  String notes;
@override@JsonKey()@RfControl(validators: [CountValidator()]) final  String stock;
@override@JsonKey()@RfControl(validators: [CountValidator()]) final  String wearDays;

/// Create a copy of MedicineForm
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MedicineFormCopyWith<_MedicineForm> get copyWith => __$MedicineFormCopyWithImpl<_MedicineForm>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MedicineForm&&(identical(other.name, name) || other.name == name)&&(identical(other.substance, substance) || other.substance == substance)&&(identical(other.strength, strength) || other.strength == strength)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.location, location) || other.location == location)&&(identical(other.notes, notes) || other.notes == notes)&&(identical(other.stock, stock) || other.stock == stock)&&(identical(other.wearDays, wearDays) || other.wearDays == wearDays));
}


@override
int get hashCode {
    return Object.hash(runtimeType,name,substance,strength,quantity,location,notes,stock,wearDays);
}

@override
String toString() {
    return 'MedicineForm(name: $name, substance: $substance, strength: $strength, quantity: $quantity, location: $location, notes: $notes, stock: $stock, wearDays: $wearDays)';
}


}

/// @nodoc
abstract mixin class _$MedicineFormCopyWith<$Res> implements $MedicineFormCopyWith<$Res> {
  factory _$MedicineFormCopyWith(_MedicineForm value, $Res Function(_MedicineForm) _then) = __$MedicineFormCopyWithImpl;
@override @useResult
$Res call({
@RfControl(validators: [RequiredValidator()]) String name,@RfControl<String>() String substance,@RfControl<String>() String strength,@RfControl<String>() String quantity,@RfControl<String>() String location,@RfControl<String>() String notes,@RfControl(validators: [CountValidator()]) String stock,@RfControl(validators: [CountValidator()]) String wearDays
});




}
/// @nodoc
class __$MedicineFormCopyWithImpl<$Res>
    implements _$MedicineFormCopyWith<$Res> {
  __$MedicineFormCopyWithImpl(this._self, this._then);

  final _MedicineForm _self;
  final $Res Function(_MedicineForm) _then;

/// Create a copy of MedicineForm
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? substance = null,Object? strength = null,Object? quantity = null,Object? location = null,Object? notes = null,Object? stock = null,Object? wearDays = null,}) {
  return _then(_MedicineForm(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,substance: null == substance ? _self.substance : substance // ignore: cast_nullable_to_non_nullable
as String,strength: null == strength ? _self.strength : strength // ignore: cast_nullable_to_non_nullable
as String,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as String,location: null == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as String,notes: null == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String,stock: null == stock ? _self.stock : stock // ignore: cast_nullable_to_non_nullable
as String,wearDays: null == wearDays ? _self.wearDays : wearDays // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
