// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'reschedule_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RescheduleState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RescheduleState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'RescheduleState()';
}


}

/// @nodoc
class $RescheduleStateCopyWith<$Res>  {
$RescheduleStateCopyWith(RescheduleState _, $Res Function(RescheduleState) __);
}


/// Adds pattern-matching-related methods to [RescheduleState].
extension RescheduleStatePatterns on RescheduleState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( RescheduleInitial value)?  initial,TResult Function( RescheduleLoading value)?  loading,TResult Function( RescheduleSuccess value)?  success,TResult Function( RescheduleDone value)?  done,TResult Function( RescheduleFailure value)?  failure,required TResult orElse(),}){
final _that = this;
switch (_that) {
case RescheduleInitial() when initial != null:
return initial(_that);case RescheduleLoading() when loading != null:
return loading(_that);case RescheduleSuccess() when success != null:
return success(_that);case RescheduleDone() when done != null:
return done(_that);case RescheduleFailure() when failure != null:
return failure(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( RescheduleInitial value)  initial,required TResult Function( RescheduleLoading value)  loading,required TResult Function( RescheduleSuccess value)  success,required TResult Function( RescheduleDone value)  done,required TResult Function( RescheduleFailure value)  failure,}){
final _that = this;
switch (_that) {
case RescheduleInitial():
return initial(_that);case RescheduleLoading():
return loading(_that);case RescheduleSuccess():
return success(_that);case RescheduleDone():
return done(_that);case RescheduleFailure():
return failure(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( RescheduleInitial value)?  initial,TResult? Function( RescheduleLoading value)?  loading,TResult? Function( RescheduleSuccess value)?  success,TResult? Function( RescheduleDone value)?  done,TResult? Function( RescheduleFailure value)?  failure,}){
final _that = this;
switch (_that) {
case RescheduleInitial() when initial != null:
return initial(_that);case RescheduleLoading() when loading != null:
return loading(_that);case RescheduleSuccess() when success != null:
return success(_that);case RescheduleDone() when done != null:
return done(_that);case RescheduleFailure() when failure != null:
return failure(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function()?  loading,TResult Function( Appointment appointment,  MonthAvailability month,  bool late,  bool monthLoading,  ZonedDateTime? day,  List<ZonedDateTime>? slots,  AppFailure? slotsFailure,  ZonedDateTime? slot,  bool submitting,  AppFailure? failure)?  success,TResult Function( Appointment appointment)?  done,TResult Function( AppFailure failure)?  failure,required TResult orElse(),}) {final _that = this;
switch (_that) {
case RescheduleInitial() when initial != null:
return initial();case RescheduleLoading() when loading != null:
return loading();case RescheduleSuccess() when success != null:
return success(_that.appointment,_that.month,_that.late,_that.monthLoading,_that.day,_that.slots,_that.slotsFailure,_that.slot,_that.submitting,_that.failure);case RescheduleDone() when done != null:
return done(_that.appointment);case RescheduleFailure() when failure != null:
return failure(_that.failure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function()  loading,required TResult Function( Appointment appointment,  MonthAvailability month,  bool late,  bool monthLoading,  ZonedDateTime? day,  List<ZonedDateTime>? slots,  AppFailure? slotsFailure,  ZonedDateTime? slot,  bool submitting,  AppFailure? failure)  success,required TResult Function( Appointment appointment)  done,required TResult Function( AppFailure failure)  failure,}) {final _that = this;
switch (_that) {
case RescheduleInitial():
return initial();case RescheduleLoading():
return loading();case RescheduleSuccess():
return success(_that.appointment,_that.month,_that.late,_that.monthLoading,_that.day,_that.slots,_that.slotsFailure,_that.slot,_that.submitting,_that.failure);case RescheduleDone():
return done(_that.appointment);case RescheduleFailure():
return failure(_that.failure);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function()?  loading,TResult? Function( Appointment appointment,  MonthAvailability month,  bool late,  bool monthLoading,  ZonedDateTime? day,  List<ZonedDateTime>? slots,  AppFailure? slotsFailure,  ZonedDateTime? slot,  bool submitting,  AppFailure? failure)?  success,TResult? Function( Appointment appointment)?  done,TResult? Function( AppFailure failure)?  failure,}) {final _that = this;
switch (_that) {
case RescheduleInitial() when initial != null:
return initial();case RescheduleLoading() when loading != null:
return loading();case RescheduleSuccess() when success != null:
return success(_that.appointment,_that.month,_that.late,_that.monthLoading,_that.day,_that.slots,_that.slotsFailure,_that.slot,_that.submitting,_that.failure);case RescheduleDone() when done != null:
return done(_that.appointment);case RescheduleFailure() when failure != null:
return failure(_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class RescheduleInitial implements RescheduleState {
  const RescheduleInitial();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RescheduleInitial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'RescheduleState.initial()';
}


}




/// @nodoc


class RescheduleLoading implements RescheduleState {
  const RescheduleLoading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RescheduleLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'RescheduleState.loading()';
}


}




/// @nodoc


class RescheduleSuccess implements RescheduleState {
  const RescheduleSuccess({required this.appointment, required this.month, this.late = false, this.monthLoading = false, this.day,  List<ZonedDateTime>? slots, this.slotsFailure, this.slot, this.submitting = false, this.failure}): _slots = slots;
  

 final  Appointment appointment;
/// The month on the calendar.
 final  MonthAvailability month;
/// The notice is over: this is the one time she can move it after it,
/// and the place is told at once (decision of 23/11/2026).
@JsonKey() final  bool late;
/// Changing month.
@JsonKey() final  bool monthLoading;
/// The chosen day.
 final  ZonedDateTime? day;
/// The free times of the chosen day; null while they load. Empty on a
/// full day.
 final  List<ZonedDateTime>? _slots;
/// The free times of the chosen day; null while they load. Empty on a
/// full day.
 List<ZonedDateTime>? get slots {
  final value = _slots;
  if (value == null) return null;
  if (_slots is EqualUnmodifiableListView) return _slots;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

/// Why the free times of the chosen day did not load.
 final  AppFailure? slotsFailure;
/// The chosen time.
 final  ZonedDateTime? slot;
/// Moving the appointment.
@JsonKey() final  bool submitting;
/// Why moving the appointment did not work.
 final  AppFailure? failure;

/// Create a copy of RescheduleState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RescheduleSuccessCopyWith<RescheduleSuccess> get copyWith => _$RescheduleSuccessCopyWithImpl<RescheduleSuccess>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RescheduleSuccess&&(identical(other.appointment, appointment) || other.appointment == appointment)&&(identical(other.month, month) || other.month == month)&&(identical(other.late, late) || other.late == late)&&(identical(other.monthLoading, monthLoading) || other.monthLoading == monthLoading)&&(identical(other.day, day) || other.day == day)&&const DeepCollectionEquality().equals(other.slots, _slots)&&(identical(other.slotsFailure, slotsFailure) || other.slotsFailure == slotsFailure)&&(identical(other.slot, slot) || other.slot == slot)&&(identical(other.submitting, submitting) || other.submitting == submitting)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,appointment,month,late,monthLoading,day,const DeepCollectionEquality().hash(_slots),slotsFailure,slot,submitting,failure);
}

@override
String toString() {
    return 'RescheduleState.success(appointment: $appointment, month: $month, late: $late, monthLoading: $monthLoading, day: $day, slots: $slots, slotsFailure: $slotsFailure, slot: $slot, submitting: $submitting, failure: $failure)';
}


}

/// @nodoc
abstract mixin class $RescheduleSuccessCopyWith<$Res> implements $RescheduleStateCopyWith<$Res> {
  factory $RescheduleSuccessCopyWith(RescheduleSuccess value, $Res Function(RescheduleSuccess) _then) = _$RescheduleSuccessCopyWithImpl;
@useResult
$Res call({
 Appointment appointment, MonthAvailability month, bool late, bool monthLoading, ZonedDateTime? day, List<ZonedDateTime>? slots, AppFailure? slotsFailure, ZonedDateTime? slot, bool submitting, AppFailure? failure
});


$AppointmentCopyWith<$Res> get appointment;$MonthAvailabilityCopyWith<$Res> get month;

}
/// @nodoc
class _$RescheduleSuccessCopyWithImpl<$Res>
    implements $RescheduleSuccessCopyWith<$Res> {
  _$RescheduleSuccessCopyWithImpl(this._self, this._then);

  final RescheduleSuccess _self;
  final $Res Function(RescheduleSuccess) _then;

/// Create a copy of RescheduleState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? appointment = null,Object? month = null,Object? late = null,Object? monthLoading = null,Object? day = freezed,Object? slots = freezed,Object? slotsFailure = freezed,Object? slot = freezed,Object? submitting = null,Object? failure = freezed,}) {
  return _then(RescheduleSuccess(
appointment: null == appointment ? _self.appointment : appointment // ignore: cast_nullable_to_non_nullable
as Appointment,month: null == month ? _self.month : month // ignore: cast_nullable_to_non_nullable
as MonthAvailability,late: null == late ? _self.late : late // ignore: cast_nullable_to_non_nullable
as bool,monthLoading: null == monthLoading ? _self.monthLoading : monthLoading // ignore: cast_nullable_to_non_nullable
as bool,day: freezed == day ? _self.day : day // ignore: cast_nullable_to_non_nullable
as ZonedDateTime?,slots: freezed == slots ? _self._slots : slots // ignore: cast_nullable_to_non_nullable
as List<ZonedDateTime>?,slotsFailure: freezed == slotsFailure ? _self.slotsFailure : slotsFailure // ignore: cast_nullable_to_non_nullable
as AppFailure?,slot: freezed == slot ? _self.slot : slot // ignore: cast_nullable_to_non_nullable
as ZonedDateTime?,submitting: null == submitting ? _self.submitting : submitting // ignore: cast_nullable_to_non_nullable
as bool,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure?,
  ));
}

/// Create a copy of RescheduleState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AppointmentCopyWith<$Res> get appointment {
  
  return $AppointmentCopyWith<$Res>(_self.appointment, (value) {
    return _then(_self.copyWith(appointment: value));
  });
}/// Create a copy of RescheduleState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MonthAvailabilityCopyWith<$Res> get month {
  
  return $MonthAvailabilityCopyWith<$Res>(_self.month, (value) {
    return _then(_self.copyWith(month: value));
  });
}
}

/// @nodoc


class RescheduleDone implements RescheduleState {
  const RescheduleDone({required this.appointment});
  

 final  Appointment appointment;

/// Create a copy of RescheduleState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RescheduleDoneCopyWith<RescheduleDone> get copyWith => _$RescheduleDoneCopyWithImpl<RescheduleDone>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RescheduleDone&&(identical(other.appointment, appointment) || other.appointment == appointment));
}


@override
int get hashCode {
    return Object.hash(runtimeType,appointment);
}

@override
String toString() {
    return 'RescheduleState.done(appointment: $appointment)';
}


}

/// @nodoc
abstract mixin class $RescheduleDoneCopyWith<$Res> implements $RescheduleStateCopyWith<$Res> {
  factory $RescheduleDoneCopyWith(RescheduleDone value, $Res Function(RescheduleDone) _then) = _$RescheduleDoneCopyWithImpl;
@useResult
$Res call({
 Appointment appointment
});


$AppointmentCopyWith<$Res> get appointment;

}
/// @nodoc
class _$RescheduleDoneCopyWithImpl<$Res>
    implements $RescheduleDoneCopyWith<$Res> {
  _$RescheduleDoneCopyWithImpl(this._self, this._then);

  final RescheduleDone _self;
  final $Res Function(RescheduleDone) _then;

/// Create a copy of RescheduleState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? appointment = null,}) {
  return _then(RescheduleDone(
appointment: null == appointment ? _self.appointment : appointment // ignore: cast_nullable_to_non_nullable
as Appointment,
  ));
}

/// Create a copy of RescheduleState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AppointmentCopyWith<$Res> get appointment {
  
  return $AppointmentCopyWith<$Res>(_self.appointment, (value) {
    return _then(_self.copyWith(appointment: value));
  });
}
}

/// @nodoc


class RescheduleFailure implements RescheduleState {
  const RescheduleFailure(this.failure);
  

 final  AppFailure failure;

/// Create a copy of RescheduleState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RescheduleFailureCopyWith<RescheduleFailure> get copyWith => _$RescheduleFailureCopyWithImpl<RescheduleFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RescheduleFailure&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failure);
}

@override
String toString() {
    return 'RescheduleState.failure(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $RescheduleFailureCopyWith<$Res> implements $RescheduleStateCopyWith<$Res> {
  factory $RescheduleFailureCopyWith(RescheduleFailure value, $Res Function(RescheduleFailure) _then) = _$RescheduleFailureCopyWithImpl;
@useResult
$Res call({
 AppFailure failure
});




}
/// @nodoc
class _$RescheduleFailureCopyWithImpl<$Res>
    implements $RescheduleFailureCopyWith<$Res> {
  _$RescheduleFailureCopyWithImpl(this._self, this._then);

  final RescheduleFailure _self;
  final $Res Function(RescheduleFailure) _then;

/// Create a copy of RescheduleState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(RescheduleFailure(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure,
  ));
}


}

// dart format on
