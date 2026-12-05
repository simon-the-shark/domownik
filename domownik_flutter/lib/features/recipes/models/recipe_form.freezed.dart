// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'recipe_form.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RecipeForm {

@RfControl(validators: [RequiredValidator()]) String get title;@RfControl(validators: [RequiredValidator(), PositiveIntValidator()]) String get servings;@RfControl(validators: [PositiveIntValidator()]) String get minutes;@RfControl<String>() String get source;@RfControl<String>() String get sourceUrl;@RfControl<String>() String get tags;@RfControl<String>() String get ingredients;@RfControl<String>() String get steps;@RfControl<String>() String get notes;
/// Create a copy of RecipeForm
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RecipeFormCopyWith<RecipeForm> get copyWith => _$RecipeFormCopyWithImpl<RecipeForm>(this as RecipeForm, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RecipeForm;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RecipeForm&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.servings, _this.servings) || other.servings == _this.servings)&&(identical(other.minutes, _this.minutes) || other.minutes == _this.minutes)&&(identical(other.source, _this.source) || other.source == _this.source)&&(identical(other.sourceUrl, _this.sourceUrl) || other.sourceUrl == _this.sourceUrl)&&(identical(other.tags, _this.tags) || other.tags == _this.tags)&&(identical(other.ingredients, _this.ingredients) || other.ingredients == _this.ingredients)&&(identical(other.steps, _this.steps) || other.steps == _this.steps)&&(identical(other.notes, _this.notes) || other.notes == _this.notes));
}


@override
int get hashCode {
  final _this = this as RecipeForm;
  return Object.hash(runtimeType,_this.title,_this.servings,_this.minutes,_this.source,_this.sourceUrl,_this.tags,_this.ingredients,_this.steps,_this.notes);
}

@override
String toString() {
  final _this = this as RecipeForm;
  return 'RecipeForm(title: ${_this.title}, servings: ${_this.servings}, minutes: ${_this.minutes}, source: ${_this.source}, sourceUrl: ${_this.sourceUrl}, tags: ${_this.tags}, ingredients: ${_this.ingredients}, steps: ${_this.steps}, notes: ${_this.notes})';
}


}

/// @nodoc
abstract mixin class $RecipeFormCopyWith<$Res>  {
  factory $RecipeFormCopyWith(RecipeForm value, $Res Function(RecipeForm) _then) = _$RecipeFormCopyWithImpl;
@useResult
$Res call({
@RfControl(validators: [RequiredValidator()]) String title,@RfControl(validators: [RequiredValidator(), PositiveIntValidator()]) String servings,@RfControl(validators: [PositiveIntValidator()]) String minutes,@RfControl<String>() String source,@RfControl<String>() String sourceUrl,@RfControl<String>() String tags,@RfControl<String>() String ingredients,@RfControl<String>() String steps,@RfControl<String>() String notes
});




}
/// @nodoc
class _$RecipeFormCopyWithImpl<$Res>
    implements $RecipeFormCopyWith<$Res> {
  _$RecipeFormCopyWithImpl(this._self, this._then);

  final RecipeForm _self;
  final $Res Function(RecipeForm) _then;

/// Create a copy of RecipeForm
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? title = null,Object? servings = null,Object? minutes = null,Object? source = null,Object? sourceUrl = null,Object? tags = null,Object? ingredients = null,Object? steps = null,Object? notes = null,}) {
  return _then(RecipeForm(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,servings: null == servings ? _self.servings : servings // ignore: cast_nullable_to_non_nullable
as String,minutes: null == minutes ? _self.minutes : minutes // ignore: cast_nullable_to_non_nullable
as String,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as String,sourceUrl: null == sourceUrl ? _self.sourceUrl : sourceUrl // ignore: cast_nullable_to_non_nullable
as String,tags: null == tags ? _self.tags : tags // ignore: cast_nullable_to_non_nullable
as String,ingredients: null == ingredients ? _self.ingredients : ingredients // ignore: cast_nullable_to_non_nullable
as String,steps: null == steps ? _self.steps : steps // ignore: cast_nullable_to_non_nullable
as String,notes: null == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [RecipeForm].
extension RecipeFormPatterns on RecipeForm {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RecipeForm value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RecipeForm() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RecipeForm value)  $default,){
final _that = this;
switch (_that) {
case _RecipeForm():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RecipeForm value)?  $default,){
final _that = this;
switch (_that) {
case _RecipeForm() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@RfControl(validators: [RequiredValidator()])  String title, @RfControl(validators: [RequiredValidator(), PositiveIntValidator()])  String servings, @RfControl(validators: [PositiveIntValidator()])  String minutes, @RfControl<String>()  String source, @RfControl<String>()  String sourceUrl, @RfControl<String>()  String tags, @RfControl<String>()  String ingredients, @RfControl<String>()  String steps, @RfControl<String>()  String notes)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RecipeForm() when $default != null:
return $default(_that.title,_that.servings,_that.minutes,_that.source,_that.sourceUrl,_that.tags,_that.ingredients,_that.steps,_that.notes);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@RfControl(validators: [RequiredValidator()])  String title, @RfControl(validators: [RequiredValidator(), PositiveIntValidator()])  String servings, @RfControl(validators: [PositiveIntValidator()])  String minutes, @RfControl<String>()  String source, @RfControl<String>()  String sourceUrl, @RfControl<String>()  String tags, @RfControl<String>()  String ingredients, @RfControl<String>()  String steps, @RfControl<String>()  String notes)  $default,) {final _that = this;
switch (_that) {
case _RecipeForm():
return $default(_that.title,_that.servings,_that.minutes,_that.source,_that.sourceUrl,_that.tags,_that.ingredients,_that.steps,_that.notes);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@RfControl(validators: [RequiredValidator()])  String title, @RfControl(validators: [RequiredValidator(), PositiveIntValidator()])  String servings, @RfControl(validators: [PositiveIntValidator()])  String minutes, @RfControl<String>()  String source, @RfControl<String>()  String sourceUrl, @RfControl<String>()  String tags, @RfControl<String>()  String ingredients, @RfControl<String>()  String steps, @RfControl<String>()  String notes)?  $default,) {final _that = this;
switch (_that) {
case _RecipeForm() when $default != null:
return $default(_that.title,_that.servings,_that.minutes,_that.source,_that.sourceUrl,_that.tags,_that.ingredients,_that.steps,_that.notes);case _:
  return null;

}
}

}

/// @nodoc


class _RecipeForm implements RecipeForm {
  const _RecipeForm({@RfControl(validators: [RequiredValidator()]) this.title = "", @RfControl(validators: [RequiredValidator(), PositiveIntValidator()]) this.servings = "4", @RfControl(validators: [PositiveIntValidator()]) this.minutes = "", @RfControl<String>() this.source = "", @RfControl<String>() this.sourceUrl = "", @RfControl<String>() this.tags = "", @RfControl<String>() this.ingredients = "", @RfControl<String>() this.steps = "", @RfControl<String>() this.notes = ""});
  

@override@JsonKey()@RfControl(validators: [RequiredValidator()]) final  String title;
@override@JsonKey()@RfControl(validators: [RequiredValidator(), PositiveIntValidator()]) final  String servings;
@override@JsonKey()@RfControl(validators: [PositiveIntValidator()]) final  String minutes;
@override@JsonKey()@RfControl<String>() final  String source;
@override@JsonKey()@RfControl<String>() final  String sourceUrl;
@override@JsonKey()@RfControl<String>() final  String tags;
@override@JsonKey()@RfControl<String>() final  String ingredients;
@override@JsonKey()@RfControl<String>() final  String steps;
@override@JsonKey()@RfControl<String>() final  String notes;

/// Create a copy of RecipeForm
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RecipeFormCopyWith<_RecipeForm> get copyWith => __$RecipeFormCopyWithImpl<_RecipeForm>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RecipeForm&&(identical(other.title, title) || other.title == title)&&(identical(other.servings, servings) || other.servings == servings)&&(identical(other.minutes, minutes) || other.minutes == minutes)&&(identical(other.source, source) || other.source == source)&&(identical(other.sourceUrl, sourceUrl) || other.sourceUrl == sourceUrl)&&(identical(other.tags, tags) || other.tags == tags)&&(identical(other.ingredients, ingredients) || other.ingredients == ingredients)&&(identical(other.steps, steps) || other.steps == steps)&&(identical(other.notes, notes) || other.notes == notes));
}


@override
int get hashCode {
    return Object.hash(runtimeType,title,servings,minutes,source,sourceUrl,tags,ingredients,steps,notes);
}

@override
String toString() {
    return 'RecipeForm(title: $title, servings: $servings, minutes: $minutes, source: $source, sourceUrl: $sourceUrl, tags: $tags, ingredients: $ingredients, steps: $steps, notes: $notes)';
}


}

/// @nodoc
abstract mixin class _$RecipeFormCopyWith<$Res> implements $RecipeFormCopyWith<$Res> {
  factory _$RecipeFormCopyWith(_RecipeForm value, $Res Function(_RecipeForm) _then) = __$RecipeFormCopyWithImpl;
@override @useResult
$Res call({
@RfControl(validators: [RequiredValidator()]) String title,@RfControl(validators: [RequiredValidator(), PositiveIntValidator()]) String servings,@RfControl(validators: [PositiveIntValidator()]) String minutes,@RfControl<String>() String source,@RfControl<String>() String sourceUrl,@RfControl<String>() String tags,@RfControl<String>() String ingredients,@RfControl<String>() String steps,@RfControl<String>() String notes
});




}
/// @nodoc
class __$RecipeFormCopyWithImpl<$Res>
    implements _$RecipeFormCopyWith<$Res> {
  __$RecipeFormCopyWithImpl(this._self, this._then);

  final _RecipeForm _self;
  final $Res Function(_RecipeForm) _then;

/// Create a copy of RecipeForm
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? title = null,Object? servings = null,Object? minutes = null,Object? source = null,Object? sourceUrl = null,Object? tags = null,Object? ingredients = null,Object? steps = null,Object? notes = null,}) {
  return _then(_RecipeForm(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,servings: null == servings ? _self.servings : servings // ignore: cast_nullable_to_non_nullable
as String,minutes: null == minutes ? _self.minutes : minutes // ignore: cast_nullable_to_non_nullable
as String,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as String,sourceUrl: null == sourceUrl ? _self.sourceUrl : sourceUrl // ignore: cast_nullable_to_non_nullable
as String,tags: null == tags ? _self.tags : tags // ignore: cast_nullable_to_non_nullable
as String,ingredients: null == ingredients ? _self.ingredients : ingredients // ignore: cast_nullable_to_non_nullable
as String,steps: null == steps ? _self.steps : steps // ignore: cast_nullable_to_non_nullable
as String,notes: null == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
