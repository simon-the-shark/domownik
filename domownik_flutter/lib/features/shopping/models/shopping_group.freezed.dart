// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'shopping_group.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ShoppingGroup {

 String get name; ShopSection get section; IList<ShoppingItem> get items; double? get quantity; String? get unit;
/// Create a copy of ShoppingGroup
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ShoppingGroupCopyWith<ShoppingGroup> get copyWith => _$ShoppingGroupCopyWithImpl<ShoppingGroup>(this as ShoppingGroup, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ShoppingGroup;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ShoppingGroup&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.section, _this.section) || other.section == _this.section)&&const DeepCollectionEquality().equals(other.items, _this.items)&&(identical(other.quantity, _this.quantity) || other.quantity == _this.quantity)&&(identical(other.unit, _this.unit) || other.unit == _this.unit));
}


@override
int get hashCode {
  final _this = this as ShoppingGroup;
  return Object.hash(runtimeType,_this.name,_this.section,const DeepCollectionEquality().hash(_this.items),_this.quantity,_this.unit);
}

@override
String toString() {
  final _this = this as ShoppingGroup;
  return 'ShoppingGroup(name: ${_this.name}, section: ${_this.section}, items: ${_this.items}, quantity: ${_this.quantity}, unit: ${_this.unit})';
}


}

/// @nodoc
abstract mixin class $ShoppingGroupCopyWith<$Res>  {
  factory $ShoppingGroupCopyWith(ShoppingGroup value, $Res Function(ShoppingGroup) _then) = _$ShoppingGroupCopyWithImpl;
@useResult
$Res call({
 String name, ShopSection section, IList<ShoppingItem> items, double? quantity, String? unit
});




}
/// @nodoc
class _$ShoppingGroupCopyWithImpl<$Res>
    implements $ShoppingGroupCopyWith<$Res> {
  _$ShoppingGroupCopyWithImpl(this._self, this._then);

  final ShoppingGroup _self;
  final $Res Function(ShoppingGroup) _then;

/// Create a copy of ShoppingGroup
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? section = null,Object? items = null,Object? quantity = freezed,Object? unit = freezed,}) {
  return _then(ShoppingGroup(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,section: null == section ? _self.section : section // ignore: cast_nullable_to_non_nullable
as ShopSection,items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as IList<ShoppingItem>,quantity: freezed == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as double?,unit: freezed == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ShoppingGroup].
extension ShoppingGroupPatterns on ShoppingGroup {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ShoppingGroup value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ShoppingGroup() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ShoppingGroup value)  $default,){
final _that = this;
switch (_that) {
case _ShoppingGroup():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ShoppingGroup value)?  $default,){
final _that = this;
switch (_that) {
case _ShoppingGroup() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  ShopSection section,  IList<ShoppingItem> items,  double? quantity,  String? unit)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ShoppingGroup() when $default != null:
return $default(_that.name,_that.section,_that.items,_that.quantity,_that.unit);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  ShopSection section,  IList<ShoppingItem> items,  double? quantity,  String? unit)  $default,) {final _that = this;
switch (_that) {
case _ShoppingGroup():
return $default(_that.name,_that.section,_that.items,_that.quantity,_that.unit);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  ShopSection section,  IList<ShoppingItem> items,  double? quantity,  String? unit)?  $default,) {final _that = this;
switch (_that) {
case _ShoppingGroup() when $default != null:
return $default(_that.name,_that.section,_that.items,_that.quantity,_that.unit);case _:
  return null;

}
}

}

/// @nodoc


class _ShoppingGroup extends ShoppingGroup {
  const _ShoppingGroup({required this.name, required this.section, required this.items, this.quantity, this.unit}): super._();
  

@override final  String name;
@override final  ShopSection section;
@override final  IList<ShoppingItem> items;
@override final  double? quantity;
@override final  String? unit;

/// Create a copy of ShoppingGroup
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ShoppingGroupCopyWith<_ShoppingGroup> get copyWith => __$ShoppingGroupCopyWithImpl<_ShoppingGroup>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ShoppingGroup&&(identical(other.name, name) || other.name == name)&&(identical(other.section, section) || other.section == section)&&const DeepCollectionEquality().equals(other.items, items)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.unit, unit) || other.unit == unit));
}


@override
int get hashCode {
    return Object.hash(runtimeType,name,section,const DeepCollectionEquality().hash(items),quantity,unit);
}

@override
String toString() {
    return 'ShoppingGroup(name: $name, section: $section, items: $items, quantity: $quantity, unit: $unit)';
}


}

/// @nodoc
abstract mixin class _$ShoppingGroupCopyWith<$Res> implements $ShoppingGroupCopyWith<$Res> {
  factory _$ShoppingGroupCopyWith(_ShoppingGroup value, $Res Function(_ShoppingGroup) _then) = __$ShoppingGroupCopyWithImpl;
@override @useResult
$Res call({
 String name, ShopSection section, IList<ShoppingItem> items, double? quantity, String? unit
});




}
/// @nodoc
class __$ShoppingGroupCopyWithImpl<$Res>
    implements _$ShoppingGroupCopyWith<$Res> {
  __$ShoppingGroupCopyWithImpl(this._self, this._then);

  final _ShoppingGroup _self;
  final $Res Function(_ShoppingGroup) _then;

/// Create a copy of ShoppingGroup
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? section = null,Object? items = null,Object? quantity = freezed,Object? unit = freezed,}) {
  return _then(_ShoppingGroup(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,section: null == section ? _self.section : section // ignore: cast_nullable_to_non_nullable
as ShopSection,items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as IList<ShoppingItem>,quantity: freezed == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as double?,unit: freezed == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$ShoppingListView {

 IList<(ShopSection, IList<ShoppingGroup>,)> get sections; IList<ShoppingGroup> get checked;
/// Create a copy of ShoppingListView
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ShoppingListViewCopyWith<ShoppingListView> get copyWith => _$ShoppingListViewCopyWithImpl<ShoppingListView>(this as ShoppingListView, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ShoppingListView;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ShoppingListView&&const DeepCollectionEquality().equals(other.sections, _this.sections)&&const DeepCollectionEquality().equals(other.checked, _this.checked));
}


@override
int get hashCode {
  final _this = this as ShoppingListView;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.sections),const DeepCollectionEquality().hash(_this.checked));
}

@override
String toString() {
  final _this = this as ShoppingListView;
  return 'ShoppingListView(sections: ${_this.sections}, checked: ${_this.checked})';
}


}

/// @nodoc
abstract mixin class $ShoppingListViewCopyWith<$Res>  {
  factory $ShoppingListViewCopyWith(ShoppingListView value, $Res Function(ShoppingListView) _then) = _$ShoppingListViewCopyWithImpl;
@useResult
$Res call({
 IList<(ShopSection, IList<ShoppingGroup>,)> sections, IList<ShoppingGroup> checked
});




}
/// @nodoc
class _$ShoppingListViewCopyWithImpl<$Res>
    implements $ShoppingListViewCopyWith<$Res> {
  _$ShoppingListViewCopyWithImpl(this._self, this._then);

  final ShoppingListView _self;
  final $Res Function(ShoppingListView) _then;

/// Create a copy of ShoppingListView
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? sections = null,Object? checked = null,}) {
  return _then(ShoppingListView(
sections: null == sections ? _self.sections : sections // ignore: cast_nullable_to_non_nullable
as IList<(ShopSection, IList<ShoppingGroup>,)>,checked: null == checked ? _self.checked : checked // ignore: cast_nullable_to_non_nullable
as IList<ShoppingGroup>,
  ));
}

}


/// Adds pattern-matching-related methods to [ShoppingListView].
extension ShoppingListViewPatterns on ShoppingListView {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ShoppingListView value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ShoppingListView() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ShoppingListView value)  $default,){
final _that = this;
switch (_that) {
case _ShoppingListView():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ShoppingListView value)?  $default,){
final _that = this;
switch (_that) {
case _ShoppingListView() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( IList<(ShopSection, IList<ShoppingGroup>,)> sections,  IList<ShoppingGroup> checked)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ShoppingListView() when $default != null:
return $default(_that.sections,_that.checked);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( IList<(ShopSection, IList<ShoppingGroup>,)> sections,  IList<ShoppingGroup> checked)  $default,) {final _that = this;
switch (_that) {
case _ShoppingListView():
return $default(_that.sections,_that.checked);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( IList<(ShopSection, IList<ShoppingGroup>,)> sections,  IList<ShoppingGroup> checked)?  $default,) {final _that = this;
switch (_that) {
case _ShoppingListView() when $default != null:
return $default(_that.sections,_that.checked);case _:
  return null;

}
}

}

/// @nodoc


class _ShoppingListView extends ShoppingListView {
  const _ShoppingListView({this.sections = const IListConst([]), this.checked = const IListConst([])}): super._();
  

@override@JsonKey() final  IList<(ShopSection, IList<ShoppingGroup>,)> sections;
@override@JsonKey() final  IList<ShoppingGroup> checked;

/// Create a copy of ShoppingListView
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ShoppingListViewCopyWith<_ShoppingListView> get copyWith => __$ShoppingListViewCopyWithImpl<_ShoppingListView>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ShoppingListView&&const DeepCollectionEquality().equals(other.sections, sections)&&const DeepCollectionEquality().equals(other.checked, checked));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(sections),const DeepCollectionEquality().hash(checked));
}

@override
String toString() {
    return 'ShoppingListView(sections: $sections, checked: $checked)';
}


}

/// @nodoc
abstract mixin class _$ShoppingListViewCopyWith<$Res> implements $ShoppingListViewCopyWith<$Res> {
  factory _$ShoppingListViewCopyWith(_ShoppingListView value, $Res Function(_ShoppingListView) _then) = __$ShoppingListViewCopyWithImpl;
@override @useResult
$Res call({
 IList<(ShopSection, IList<ShoppingGroup>,)> sections, IList<ShoppingGroup> checked
});




}
/// @nodoc
class __$ShoppingListViewCopyWithImpl<$Res>
    implements _$ShoppingListViewCopyWith<$Res> {
  __$ShoppingListViewCopyWithImpl(this._self, this._then);

  final _ShoppingListView _self;
  final $Res Function(_ShoppingListView) _then;

/// Create a copy of ShoppingListView
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? sections = null,Object? checked = null,}) {
  return _then(_ShoppingListView(
sections: null == sections ? _self.sections : sections // ignore: cast_nullable_to_non_nullable
as IList<(ShopSection, IList<ShoppingGroup>,)>,checked: null == checked ? _self.checked : checked // ignore: cast_nullable_to_non_nullable
as IList<ShoppingGroup>,
  ));
}


}

// dart format on
