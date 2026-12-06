// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'payout_form.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PayoutForm {

 String get account; String get name; String get blik;
/// Create a copy of PayoutForm
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PayoutFormCopyWith<PayoutForm> get copyWith => _$PayoutFormCopyWithImpl<PayoutForm>(this as PayoutForm, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PayoutForm;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PayoutForm&&(identical(other.account, _this.account) || other.account == _this.account)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.blik, _this.blik) || other.blik == _this.blik));
}


@override
int get hashCode {
  final _this = this as PayoutForm;
  return Object.hash(runtimeType,_this.account,_this.name,_this.blik);
}

@override
String toString() {
  final _this = this as PayoutForm;
  return 'PayoutForm(account: ${_this.account}, name: ${_this.name}, blik: ${_this.blik})';
}


}

/// @nodoc
abstract mixin class $PayoutFormCopyWith<$Res>  {
  factory $PayoutFormCopyWith(PayoutForm value, $Res Function(PayoutForm) _then) = _$PayoutFormCopyWithImpl;
@useResult
$Res call({
 String account, String name, String blik
});




}
/// @nodoc
class _$PayoutFormCopyWithImpl<$Res>
    implements $PayoutFormCopyWith<$Res> {
  _$PayoutFormCopyWithImpl(this._self, this._then);

  final PayoutForm _self;
  final $Res Function(PayoutForm) _then;

/// Create a copy of PayoutForm
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? account = null,Object? name = null,Object? blik = null,}) {
  return _then(PayoutForm(
account: null == account ? _self.account : account // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,blik: null == blik ? _self.blik : blik // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [PayoutForm].
extension PayoutFormPatterns on PayoutForm {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PayoutForm value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PayoutForm() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PayoutForm value)  $default,){
final _that = this;
switch (_that) {
case _PayoutForm():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PayoutForm value)?  $default,){
final _that = this;
switch (_that) {
case _PayoutForm() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String account,  String name,  String blik)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PayoutForm() when $default != null:
return $default(_that.account,_that.name,_that.blik);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String account,  String name,  String blik)  $default,) {final _that = this;
switch (_that) {
case _PayoutForm():
return $default(_that.account,_that.name,_that.blik);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String account,  String name,  String blik)?  $default,) {final _that = this;
switch (_that) {
case _PayoutForm() when $default != null:
return $default(_that.account,_that.name,_that.blik);case _:
  return null;

}
}

}

/// @nodoc


class _PayoutForm implements PayoutForm {
  const _PayoutForm({this.account = "", this.name = "", this.blik = ""});
  

@override@JsonKey() final  String account;
@override@JsonKey() final  String name;
@override@JsonKey() final  String blik;

/// Create a copy of PayoutForm
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PayoutFormCopyWith<_PayoutForm> get copyWith => __$PayoutFormCopyWithImpl<_PayoutForm>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PayoutForm&&(identical(other.account, account) || other.account == account)&&(identical(other.name, name) || other.name == name)&&(identical(other.blik, blik) || other.blik == blik));
}


@override
int get hashCode {
    return Object.hash(runtimeType,account,name,blik);
}

@override
String toString() {
    return 'PayoutForm(account: $account, name: $name, blik: $blik)';
}


}

/// @nodoc
abstract mixin class _$PayoutFormCopyWith<$Res> implements $PayoutFormCopyWith<$Res> {
  factory _$PayoutFormCopyWith(_PayoutForm value, $Res Function(_PayoutForm) _then) = __$PayoutFormCopyWithImpl;
@override @useResult
$Res call({
 String account, String name, String blik
});




}
/// @nodoc
class __$PayoutFormCopyWithImpl<$Res>
    implements _$PayoutFormCopyWith<$Res> {
  __$PayoutFormCopyWithImpl(this._self, this._then);

  final _PayoutForm _self;
  final $Res Function(_PayoutForm) _then;

/// Create a copy of PayoutForm
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? account = null,Object? name = null,Object? blik = null,}) {
  return _then(_PayoutForm(
account: null == account ? _self.account : account // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,blik: null == blik ? _self.blik : blik // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
