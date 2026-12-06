// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'sender_form.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SenderForm {

@RfControl(validators: [RequiredValidator(), SenderValidator()]) String get sender;
/// Create a copy of SenderForm
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SenderFormCopyWith<SenderForm> get copyWith => _$SenderFormCopyWithImpl<SenderForm>(this as SenderForm, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SenderForm;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SenderForm&&(identical(other.sender, _this.sender) || other.sender == _this.sender));
}


@override
int get hashCode {
  final _this = this as SenderForm;
  return Object.hash(runtimeType,_this.sender);
}

@override
String toString() {
  final _this = this as SenderForm;
  return 'SenderForm(sender: ${_this.sender})';
}


}

/// @nodoc
abstract mixin class $SenderFormCopyWith<$Res>  {
  factory $SenderFormCopyWith(SenderForm value, $Res Function(SenderForm) _then) = _$SenderFormCopyWithImpl;
@useResult
$Res call({
@RfControl(validators: [RequiredValidator(), SenderValidator()]) String sender
});




}
/// @nodoc
class _$SenderFormCopyWithImpl<$Res>
    implements $SenderFormCopyWith<$Res> {
  _$SenderFormCopyWithImpl(this._self, this._then);

  final SenderForm _self;
  final $Res Function(SenderForm) _then;

/// Create a copy of SenderForm
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? sender = null,}) {
  return _then(SenderForm(
sender: null == sender ? _self.sender : sender // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [SenderForm].
extension SenderFormPatterns on SenderForm {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SenderForm value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SenderForm() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SenderForm value)  $default,){
final _that = this;
switch (_that) {
case _SenderForm():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SenderForm value)?  $default,){
final _that = this;
switch (_that) {
case _SenderForm() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@RfControl(validators: [RequiredValidator(), SenderValidator()])  String sender)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SenderForm() when $default != null:
return $default(_that.sender);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@RfControl(validators: [RequiredValidator(), SenderValidator()])  String sender)  $default,) {final _that = this;
switch (_that) {
case _SenderForm():
return $default(_that.sender);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@RfControl(validators: [RequiredValidator(), SenderValidator()])  String sender)?  $default,) {final _that = this;
switch (_that) {
case _SenderForm() when $default != null:
return $default(_that.sender);case _:
  return null;

}
}

}

/// @nodoc


class _SenderForm implements SenderForm {
  const _SenderForm({@RfControl(validators: [RequiredValidator(), SenderValidator()]) this.sender = ""});
  

@override@JsonKey()@RfControl(validators: [RequiredValidator(), SenderValidator()]) final  String sender;

/// Create a copy of SenderForm
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SenderFormCopyWith<_SenderForm> get copyWith => __$SenderFormCopyWithImpl<_SenderForm>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SenderForm&&(identical(other.sender, sender) || other.sender == sender));
}


@override
int get hashCode {
    return Object.hash(runtimeType,sender);
}

@override
String toString() {
    return 'SenderForm(sender: $sender)';
}


}

/// @nodoc
abstract mixin class _$SenderFormCopyWith<$Res> implements $SenderFormCopyWith<$Res> {
  factory _$SenderFormCopyWith(_SenderForm value, $Res Function(_SenderForm) _then) = __$SenderFormCopyWithImpl;
@override @useResult
$Res call({
@RfControl(validators: [RequiredValidator(), SenderValidator()]) String sender
});




}
/// @nodoc
class __$SenderFormCopyWithImpl<$Res>
    implements _$SenderFormCopyWith<$Res> {
  __$SenderFormCopyWithImpl(this._self, this._then);

  final _SenderForm _self;
  final $Res Function(_SenderForm) _then;

/// Create a copy of SenderForm
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? sender = null,}) {
  return _then(_SenderForm(
sender: null == sender ? _self.sender : sender // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
