// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'household_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$HouseholdState {

 UuidValue get userId; Household? get household; IList<Member> get members;
/// Create a copy of HouseholdState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HouseholdStateCopyWith<HouseholdState> get copyWith => _$HouseholdStateCopyWithImpl<HouseholdState>(this as HouseholdState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as HouseholdState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HouseholdState&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.household, _this.household) || other.household == _this.household)&&const DeepCollectionEquality().equals(other.members, _this.members));
}


@override
int get hashCode {
  final _this = this as HouseholdState;
  return Object.hash(runtimeType,_this.userId,_this.household,const DeepCollectionEquality().hash(_this.members));
}

@override
String toString() {
  final _this = this as HouseholdState;
  return 'HouseholdState(userId: ${_this.userId}, household: ${_this.household}, members: ${_this.members})';
}


}

/// @nodoc
abstract mixin class $HouseholdStateCopyWith<$Res>  {
  factory $HouseholdStateCopyWith(HouseholdState value, $Res Function(HouseholdState) _then) = _$HouseholdStateCopyWithImpl;
@useResult
$Res call({
 UuidValue userId, Household? household, IList<Member> members
});




}
/// @nodoc
class _$HouseholdStateCopyWithImpl<$Res>
    implements $HouseholdStateCopyWith<$Res> {
  _$HouseholdStateCopyWithImpl(this._self, this._then);

  final HouseholdState _self;
  final $Res Function(HouseholdState) _then;

/// Create a copy of HouseholdState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? userId = null,Object? household = freezed,Object? members = null,}) {
  return _then(HouseholdState(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as UuidValue,household: freezed == household ? _self.household : household // ignore: cast_nullable_to_non_nullable
as Household?,members: null == members ? _self.members : members // ignore: cast_nullable_to_non_nullable
as IList<Member>,
  ));
}

}


/// Adds pattern-matching-related methods to [HouseholdState].
extension HouseholdStatePatterns on HouseholdState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HouseholdState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HouseholdState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HouseholdState value)  $default,){
final _that = this;
switch (_that) {
case _HouseholdState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HouseholdState value)?  $default,){
final _that = this;
switch (_that) {
case _HouseholdState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( UuidValue userId,  Household? household,  IList<Member> members)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HouseholdState() when $default != null:
return $default(_that.userId,_that.household,_that.members);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( UuidValue userId,  Household? household,  IList<Member> members)  $default,) {final _that = this;
switch (_that) {
case _HouseholdState():
return $default(_that.userId,_that.household,_that.members);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( UuidValue userId,  Household? household,  IList<Member> members)?  $default,) {final _that = this;
switch (_that) {
case _HouseholdState() when $default != null:
return $default(_that.userId,_that.household,_that.members);case _:
  return null;

}
}

}

/// @nodoc


class _HouseholdState extends HouseholdState {
  const _HouseholdState({required this.userId, this.household, this.members = const IListConst([])}): super._();
  

@override final  UuidValue userId;
@override final  Household? household;
@override@JsonKey() final  IList<Member> members;

/// Create a copy of HouseholdState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HouseholdStateCopyWith<_HouseholdState> get copyWith => __$HouseholdStateCopyWithImpl<_HouseholdState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _HouseholdState&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.household, household) || other.household == household)&&const DeepCollectionEquality().equals(other.members, members));
}


@override
int get hashCode {
    return Object.hash(runtimeType,userId,household,const DeepCollectionEquality().hash(members));
}

@override
String toString() {
    return 'HouseholdState(userId: $userId, household: $household, members: $members)';
}


}

/// @nodoc
abstract mixin class _$HouseholdStateCopyWith<$Res> implements $HouseholdStateCopyWith<$Res> {
  factory _$HouseholdStateCopyWith(_HouseholdState value, $Res Function(_HouseholdState) _then) = __$HouseholdStateCopyWithImpl;
@override @useResult
$Res call({
 UuidValue userId, Household? household, IList<Member> members
});




}
/// @nodoc
class __$HouseholdStateCopyWithImpl<$Res>
    implements _$HouseholdStateCopyWith<$Res> {
  __$HouseholdStateCopyWithImpl(this._self, this._then);

  final _HouseholdState _self;
  final $Res Function(_HouseholdState) _then;

/// Create a copy of HouseholdState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? userId = null,Object? household = freezed,Object? members = null,}) {
  return _then(_HouseholdState(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as UuidValue,household: freezed == household ? _self.household : household // ignore: cast_nullable_to_non_nullable
as Household?,members: null == members ? _self.members : members // ignore: cast_nullable_to_non_nullable
as IList<Member>,
  ));
}


}

// dart format on
