// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'agenda_entry.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AgendaEntry {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AgendaEntry);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'AgendaEntry()';
}


}

/// @nodoc
class $AgendaEntryCopyWith<$Res>  {
$AgendaEntryCopyWith(AgendaEntry _, $Res Function(AgendaEntry) __);
}


/// Adds pattern-matching-related methods to [AgendaEntry].
extension AgendaEntryPatterns on AgendaEntry {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( AgendaEvent value)?  event,TResult Function( AgendaDeadline value)?  deadline,TResult Function( AgendaMedicine value)?  medicine,TResult Function( AgendaTask value)?  task,required TResult orElse(),}){
final _that = this;
switch (_that) {
case AgendaEvent() when event != null:
return event(_that);case AgendaDeadline() when deadline != null:
return deadline(_that);case AgendaMedicine() when medicine != null:
return medicine(_that);case AgendaTask() when task != null:
return task(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( AgendaEvent value)  event,required TResult Function( AgendaDeadline value)  deadline,required TResult Function( AgendaMedicine value)  medicine,required TResult Function( AgendaTask value)  task,}){
final _that = this;
switch (_that) {
case AgendaEvent():
return event(_that);case AgendaDeadline():
return deadline(_that);case AgendaMedicine():
return medicine(_that);case AgendaTask():
return task(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( AgendaEvent value)?  event,TResult? Function( AgendaDeadline value)?  deadline,TResult? Function( AgendaMedicine value)?  medicine,TResult? Function( AgendaTask value)?  task,}){
final _that = this;
switch (_that) {
case AgendaEvent() when event != null:
return event(_that);case AgendaDeadline() when deadline != null:
return deadline(_that);case AgendaMedicine() when medicine != null:
return medicine(_that);case AgendaTask() when task != null:
return task(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( CalendarEvent event)?  event,TResult Function( Deadline deadline)?  deadline,TResult Function( Medicine medicine,  bool prescription)?  medicine,TResult Function( Task task)?  task,required TResult orElse(),}) {final _that = this;
switch (_that) {
case AgendaEvent() when event != null:
return event(_that.event);case AgendaDeadline() when deadline != null:
return deadline(_that.deadline);case AgendaMedicine() when medicine != null:
return medicine(_that.medicine,_that.prescription);case AgendaTask() when task != null:
return task(_that.task);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( CalendarEvent event)  event,required TResult Function( Deadline deadline)  deadline,required TResult Function( Medicine medicine,  bool prescription)  medicine,required TResult Function( Task task)  task,}) {final _that = this;
switch (_that) {
case AgendaEvent():
return event(_that.event);case AgendaDeadline():
return deadline(_that.deadline);case AgendaMedicine():
return medicine(_that.medicine,_that.prescription);case AgendaTask():
return task(_that.task);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( CalendarEvent event)?  event,TResult? Function( Deadline deadline)?  deadline,TResult? Function( Medicine medicine,  bool prescription)?  medicine,TResult? Function( Task task)?  task,}) {final _that = this;
switch (_that) {
case AgendaEvent() when event != null:
return event(_that.event);case AgendaDeadline() when deadline != null:
return deadline(_that.deadline);case AgendaMedicine() when medicine != null:
return medicine(_that.medicine,_that.prescription);case AgendaTask() when task != null:
return task(_that.task);case _:
  return null;

}
}

}

/// @nodoc


class AgendaEvent implements AgendaEntry {
  const AgendaEvent(this.event);
  

 final  CalendarEvent event;

/// Create a copy of AgendaEntry
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AgendaEventCopyWith<AgendaEvent> get copyWith => _$AgendaEventCopyWithImpl<AgendaEvent>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AgendaEvent&&(identical(other.event, event) || other.event == event));
}


@override
int get hashCode {
    return Object.hash(runtimeType,event);
}

@override
String toString() {
    return 'AgendaEntry.event(event: $event)';
}


}

/// @nodoc
abstract mixin class $AgendaEventCopyWith<$Res> implements $AgendaEntryCopyWith<$Res> {
  factory $AgendaEventCopyWith(AgendaEvent value, $Res Function(AgendaEvent) _then) = _$AgendaEventCopyWithImpl;
@useResult
$Res call({
 CalendarEvent event
});




}
/// @nodoc
class _$AgendaEventCopyWithImpl<$Res>
    implements $AgendaEventCopyWith<$Res> {
  _$AgendaEventCopyWithImpl(this._self, this._then);

  final AgendaEvent _self;
  final $Res Function(AgendaEvent) _then;

/// Create a copy of AgendaEntry
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? event = null,}) {
  return _then(AgendaEvent(
null == event ? _self.event : event // ignore: cast_nullable_to_non_nullable
as CalendarEvent,
  ));
}


}

/// @nodoc


class AgendaDeadline implements AgendaEntry {
  const AgendaDeadline(this.deadline);
  

 final  Deadline deadline;

/// Create a copy of AgendaEntry
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AgendaDeadlineCopyWith<AgendaDeadline> get copyWith => _$AgendaDeadlineCopyWithImpl<AgendaDeadline>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AgendaDeadline&&(identical(other.deadline, deadline) || other.deadline == deadline));
}


@override
int get hashCode {
    return Object.hash(runtimeType,deadline);
}

@override
String toString() {
    return 'AgendaEntry.deadline(deadline: $deadline)';
}


}

/// @nodoc
abstract mixin class $AgendaDeadlineCopyWith<$Res> implements $AgendaEntryCopyWith<$Res> {
  factory $AgendaDeadlineCopyWith(AgendaDeadline value, $Res Function(AgendaDeadline) _then) = _$AgendaDeadlineCopyWithImpl;
@useResult
$Res call({
 Deadline deadline
});




}
/// @nodoc
class _$AgendaDeadlineCopyWithImpl<$Res>
    implements $AgendaDeadlineCopyWith<$Res> {
  _$AgendaDeadlineCopyWithImpl(this._self, this._then);

  final AgendaDeadline _self;
  final $Res Function(AgendaDeadline) _then;

/// Create a copy of AgendaEntry
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? deadline = null,}) {
  return _then(AgendaDeadline(
null == deadline ? _self.deadline : deadline // ignore: cast_nullable_to_non_nullable
as Deadline,
  ));
}


}

/// @nodoc


class AgendaMedicine implements AgendaEntry {
  const AgendaMedicine(this.medicine, {required this.prescription});
  

 final  Medicine medicine;
 final  bool prescription;

/// Create a copy of AgendaEntry
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AgendaMedicineCopyWith<AgendaMedicine> get copyWith => _$AgendaMedicineCopyWithImpl<AgendaMedicine>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AgendaMedicine&&(identical(other.medicine, medicine) || other.medicine == medicine)&&(identical(other.prescription, prescription) || other.prescription == prescription));
}


@override
int get hashCode {
    return Object.hash(runtimeType,medicine,prescription);
}

@override
String toString() {
    return 'AgendaEntry.medicine(medicine: $medicine, prescription: $prescription)';
}


}

/// @nodoc
abstract mixin class $AgendaMedicineCopyWith<$Res> implements $AgendaEntryCopyWith<$Res> {
  factory $AgendaMedicineCopyWith(AgendaMedicine value, $Res Function(AgendaMedicine) _then) = _$AgendaMedicineCopyWithImpl;
@useResult
$Res call({
 Medicine medicine, bool prescription
});




}
/// @nodoc
class _$AgendaMedicineCopyWithImpl<$Res>
    implements $AgendaMedicineCopyWith<$Res> {
  _$AgendaMedicineCopyWithImpl(this._self, this._then);

  final AgendaMedicine _self;
  final $Res Function(AgendaMedicine) _then;

/// Create a copy of AgendaEntry
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? medicine = null,Object? prescription = null,}) {
  return _then(AgendaMedicine(
null == medicine ? _self.medicine : medicine // ignore: cast_nullable_to_non_nullable
as Medicine,prescription: null == prescription ? _self.prescription : prescription // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc


class AgendaTask implements AgendaEntry {
  const AgendaTask(this.task);
  

 final  Task task;

/// Create a copy of AgendaEntry
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AgendaTaskCopyWith<AgendaTask> get copyWith => _$AgendaTaskCopyWithImpl<AgendaTask>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AgendaTask&&(identical(other.task, task) || other.task == task));
}


@override
int get hashCode {
    return Object.hash(runtimeType,task);
}

@override
String toString() {
    return 'AgendaEntry.task(task: $task)';
}


}

/// @nodoc
abstract mixin class $AgendaTaskCopyWith<$Res> implements $AgendaEntryCopyWith<$Res> {
  factory $AgendaTaskCopyWith(AgendaTask value, $Res Function(AgendaTask) _then) = _$AgendaTaskCopyWithImpl;
@useResult
$Res call({
 Task task
});




}
/// @nodoc
class _$AgendaTaskCopyWithImpl<$Res>
    implements $AgendaTaskCopyWith<$Res> {
  _$AgendaTaskCopyWithImpl(this._self, this._then);

  final AgendaTask _self;
  final $Res Function(AgendaTask) _then;

/// Create a copy of AgendaEntry
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? task = null,}) {
  return _then(AgendaTask(
null == task ? _self.task : task // ignore: cast_nullable_to_non_nullable
as Task,
  ));
}


}

// dart format on
