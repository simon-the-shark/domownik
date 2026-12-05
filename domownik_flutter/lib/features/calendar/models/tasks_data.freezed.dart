// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'tasks_data.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$TasksData {

 IList<Task> get tasks; IList<TaskSuggestion> get openSuggestions;
/// Create a copy of TasksData
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TasksDataCopyWith<TasksData> get copyWith => _$TasksDataCopyWithImpl<TasksData>(this as TasksData, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as TasksData;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TasksData&&const DeepCollectionEquality().equals(other.tasks, _this.tasks)&&const DeepCollectionEquality().equals(other.openSuggestions, _this.openSuggestions));
}


@override
int get hashCode {
  final _this = this as TasksData;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.tasks),const DeepCollectionEquality().hash(_this.openSuggestions));
}

@override
String toString() {
  final _this = this as TasksData;
  return 'TasksData(tasks: ${_this.tasks}, openSuggestions: ${_this.openSuggestions})';
}


}

/// @nodoc
abstract mixin class $TasksDataCopyWith<$Res>  {
  factory $TasksDataCopyWith(TasksData value, $Res Function(TasksData) _then) = _$TasksDataCopyWithImpl;
@useResult
$Res call({
 IList<Task> tasks, IList<TaskSuggestion> openSuggestions
});




}
/// @nodoc
class _$TasksDataCopyWithImpl<$Res>
    implements $TasksDataCopyWith<$Res> {
  _$TasksDataCopyWithImpl(this._self, this._then);

  final TasksData _self;
  final $Res Function(TasksData) _then;

/// Create a copy of TasksData
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? tasks = null,Object? openSuggestions = null,}) {
  return _then(TasksData(
tasks: null == tasks ? _self.tasks : tasks // ignore: cast_nullable_to_non_nullable
as IList<Task>,openSuggestions: null == openSuggestions ? _self.openSuggestions : openSuggestions // ignore: cast_nullable_to_non_nullable
as IList<TaskSuggestion>,
  ));
}

}


/// Adds pattern-matching-related methods to [TasksData].
extension TasksDataPatterns on TasksData {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TasksData value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TasksData() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TasksData value)  $default,){
final _that = this;
switch (_that) {
case _TasksData():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TasksData value)?  $default,){
final _that = this;
switch (_that) {
case _TasksData() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( IList<Task> tasks,  IList<TaskSuggestion> openSuggestions)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TasksData() when $default != null:
return $default(_that.tasks,_that.openSuggestions);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( IList<Task> tasks,  IList<TaskSuggestion> openSuggestions)  $default,) {final _that = this;
switch (_that) {
case _TasksData():
return $default(_that.tasks,_that.openSuggestions);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( IList<Task> tasks,  IList<TaskSuggestion> openSuggestions)?  $default,) {final _that = this;
switch (_that) {
case _TasksData() when $default != null:
return $default(_that.tasks,_that.openSuggestions);case _:
  return null;

}
}

}

/// @nodoc


class _TasksData extends TasksData {
  const _TasksData({this.tasks = const IListConst([]), this.openSuggestions = const IListConst([])}): super._();
  

@override@JsonKey() final  IList<Task> tasks;
@override@JsonKey() final  IList<TaskSuggestion> openSuggestions;

/// Create a copy of TasksData
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TasksDataCopyWith<_TasksData> get copyWith => __$TasksDataCopyWithImpl<_TasksData>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TasksData&&const DeepCollectionEquality().equals(other.tasks, tasks)&&const DeepCollectionEquality().equals(other.openSuggestions, openSuggestions));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(tasks),const DeepCollectionEquality().hash(openSuggestions));
}

@override
String toString() {
    return 'TasksData(tasks: $tasks, openSuggestions: $openSuggestions)';
}


}

/// @nodoc
abstract mixin class _$TasksDataCopyWith<$Res> implements $TasksDataCopyWith<$Res> {
  factory _$TasksDataCopyWith(_TasksData value, $Res Function(_TasksData) _then) = __$TasksDataCopyWithImpl;
@override @useResult
$Res call({
 IList<Task> tasks, IList<TaskSuggestion> openSuggestions
});




}
/// @nodoc
class __$TasksDataCopyWithImpl<$Res>
    implements _$TasksDataCopyWith<$Res> {
  __$TasksDataCopyWithImpl(this._self, this._then);

  final _TasksData _self;
  final $Res Function(_TasksData) _then;

/// Create a copy of TasksData
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? tasks = null,Object? openSuggestions = null,}) {
  return _then(_TasksData(
tasks: null == tasks ? _self.tasks : tasks // ignore: cast_nullable_to_non_nullable
as IList<Task>,openSuggestions: null == openSuggestions ? _self.openSuggestions : openSuggestions // ignore: cast_nullable_to_non_nullable
as IList<TaskSuggestion>,
  ));
}


}

// dart format on
