// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'expense_form.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ExpenseForm {

@RfControl(validators: [RequiredValidator(), AmountValidator()]) String get amount;@RfControl<String>() String get title;@RfControl<String>() String get store;@RfControl<String>() String get notes;
/// Create a copy of ExpenseForm
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ExpenseFormCopyWith<ExpenseForm> get copyWith => _$ExpenseFormCopyWithImpl<ExpenseForm>(this as ExpenseForm, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ExpenseForm;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ExpenseForm&&(identical(other.amount, _this.amount) || other.amount == _this.amount)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.store, _this.store) || other.store == _this.store)&&(identical(other.notes, _this.notes) || other.notes == _this.notes));
}


@override
int get hashCode {
  final _this = this as ExpenseForm;
  return Object.hash(runtimeType,_this.amount,_this.title,_this.store,_this.notes);
}

@override
String toString() {
  final _this = this as ExpenseForm;
  return 'ExpenseForm(amount: ${_this.amount}, title: ${_this.title}, store: ${_this.store}, notes: ${_this.notes})';
}


}

/// @nodoc
abstract mixin class $ExpenseFormCopyWith<$Res>  {
  factory $ExpenseFormCopyWith(ExpenseForm value, $Res Function(ExpenseForm) _then) = _$ExpenseFormCopyWithImpl;
@useResult
$Res call({
@RfControl(validators: [RequiredValidator(), AmountValidator()]) String amount,@RfControl<String>() String title,@RfControl<String>() String store,@RfControl<String>() String notes
});




}
/// @nodoc
class _$ExpenseFormCopyWithImpl<$Res>
    implements $ExpenseFormCopyWith<$Res> {
  _$ExpenseFormCopyWithImpl(this._self, this._then);

  final ExpenseForm _self;
  final $Res Function(ExpenseForm) _then;

/// Create a copy of ExpenseForm
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? amount = null,Object? title = null,Object? store = null,Object? notes = null,}) {
  return _then(ExpenseForm(
amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,store: null == store ? _self.store : store // ignore: cast_nullable_to_non_nullable
as String,notes: null == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [ExpenseForm].
extension ExpenseFormPatterns on ExpenseForm {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ExpenseForm value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ExpenseForm() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ExpenseForm value)  $default,){
final _that = this;
switch (_that) {
case _ExpenseForm():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ExpenseForm value)?  $default,){
final _that = this;
switch (_that) {
case _ExpenseForm() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@RfControl(validators: [RequiredValidator(), AmountValidator()])  String amount, @RfControl<String>()  String title, @RfControl<String>()  String store, @RfControl<String>()  String notes)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ExpenseForm() when $default != null:
return $default(_that.amount,_that.title,_that.store,_that.notes);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@RfControl(validators: [RequiredValidator(), AmountValidator()])  String amount, @RfControl<String>()  String title, @RfControl<String>()  String store, @RfControl<String>()  String notes)  $default,) {final _that = this;
switch (_that) {
case _ExpenseForm():
return $default(_that.amount,_that.title,_that.store,_that.notes);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@RfControl(validators: [RequiredValidator(), AmountValidator()])  String amount, @RfControl<String>()  String title, @RfControl<String>()  String store, @RfControl<String>()  String notes)?  $default,) {final _that = this;
switch (_that) {
case _ExpenseForm() when $default != null:
return $default(_that.amount,_that.title,_that.store,_that.notes);case _:
  return null;

}
}

}

/// @nodoc


class _ExpenseForm implements ExpenseForm {
  const _ExpenseForm({@RfControl(validators: [RequiredValidator(), AmountValidator()]) this.amount = "", @RfControl<String>() this.title = "", @RfControl<String>() this.store = "", @RfControl<String>() this.notes = ""});
  

@override@JsonKey()@RfControl(validators: [RequiredValidator(), AmountValidator()]) final  String amount;
@override@JsonKey()@RfControl<String>() final  String title;
@override@JsonKey()@RfControl<String>() final  String store;
@override@JsonKey()@RfControl<String>() final  String notes;

/// Create a copy of ExpenseForm
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ExpenseFormCopyWith<_ExpenseForm> get copyWith => __$ExpenseFormCopyWithImpl<_ExpenseForm>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ExpenseForm&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.title, title) || other.title == title)&&(identical(other.store, store) || other.store == store)&&(identical(other.notes, notes) || other.notes == notes));
}


@override
int get hashCode {
    return Object.hash(runtimeType,amount,title,store,notes);
}

@override
String toString() {
    return 'ExpenseForm(amount: $amount, title: $title, store: $store, notes: $notes)';
}


}

/// @nodoc
abstract mixin class _$ExpenseFormCopyWith<$Res> implements $ExpenseFormCopyWith<$Res> {
  factory _$ExpenseFormCopyWith(_ExpenseForm value, $Res Function(_ExpenseForm) _then) = __$ExpenseFormCopyWithImpl;
@override @useResult
$Res call({
@RfControl(validators: [RequiredValidator(), AmountValidator()]) String amount,@RfControl<String>() String title,@RfControl<String>() String store,@RfControl<String>() String notes
});




}
/// @nodoc
class __$ExpenseFormCopyWithImpl<$Res>
    implements _$ExpenseFormCopyWith<$Res> {
  __$ExpenseFormCopyWithImpl(this._self, this._then);

  final _ExpenseForm _self;
  final $Res Function(_ExpenseForm) _then;

/// Create a copy of ExpenseForm
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? amount = null,Object? title = null,Object? store = null,Object? notes = null,}) {
  return _then(_ExpenseForm(
amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,store: null == store ? _self.store : store // ignore: cast_nullable_to_non_nullable
as String,notes: null == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
