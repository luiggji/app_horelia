// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'reminder_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ReminderState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ReminderState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ReminderState()';
}


}

/// @nodoc
class $ReminderStateCopyWith<$Res>  {
$ReminderStateCopyWith(ReminderState _, $Res Function(ReminderState) __);
}


/// Adds pattern-matching-related methods to [ReminderState].
extension ReminderStatePatterns on ReminderState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( ReminderInitial value)?  initial,TResult Function( ReminderLoading value)?  loading,TResult Function( ReminderSuccess value)?  success,TResult Function( ReminderDone value)?  done,TResult Function( ReminderFailure value)?  failure,required TResult orElse(),}){
final _that = this;
switch (_that) {
case ReminderInitial() when initial != null:
return initial(_that);case ReminderLoading() when loading != null:
return loading(_that);case ReminderSuccess() when success != null:
return success(_that);case ReminderDone() when done != null:
return done(_that);case ReminderFailure() when failure != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( ReminderInitial value)  initial,required TResult Function( ReminderLoading value)  loading,required TResult Function( ReminderSuccess value)  success,required TResult Function( ReminderDone value)  done,required TResult Function( ReminderFailure value)  failure,}){
final _that = this;
switch (_that) {
case ReminderInitial():
return initial(_that);case ReminderLoading():
return loading(_that);case ReminderSuccess():
return success(_that);case ReminderDone():
return done(_that);case ReminderFailure():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( ReminderInitial value)?  initial,TResult? Function( ReminderLoading value)?  loading,TResult? Function( ReminderSuccess value)?  success,TResult? Function( ReminderDone value)?  done,TResult? Function( ReminderFailure value)?  failure,}){
final _that = this;
switch (_that) {
case ReminderInitial() when initial != null:
return initial(_that);case ReminderLoading() when loading != null:
return loading(_that);case ReminderSuccess() when success != null:
return success(_that);case ReminderDone() when done != null:
return done(_that);case ReminderFailure() when failure != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function()?  loading,TResult Function( Appointment appointment,  ReminderLead lead,  bool submitting,  AppFailure? failure,  NotificationChannels? channels)?  success,TResult Function( Appointment appointment)?  done,TResult Function( AppFailure failure)?  failure,required TResult orElse(),}) {final _that = this;
switch (_that) {
case ReminderInitial() when initial != null:
return initial();case ReminderLoading() when loading != null:
return loading();case ReminderSuccess() when success != null:
return success(_that.appointment,_that.lead,_that.submitting,_that.failure,_that.channels);case ReminderDone() when done != null:
return done(_that.appointment);case ReminderFailure() when failure != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function()  loading,required TResult Function( Appointment appointment,  ReminderLead lead,  bool submitting,  AppFailure? failure,  NotificationChannels? channels)  success,required TResult Function( Appointment appointment)  done,required TResult Function( AppFailure failure)  failure,}) {final _that = this;
switch (_that) {
case ReminderInitial():
return initial();case ReminderLoading():
return loading();case ReminderSuccess():
return success(_that.appointment,_that.lead,_that.submitting,_that.failure,_that.channels);case ReminderDone():
return done(_that.appointment);case ReminderFailure():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function()?  loading,TResult? Function( Appointment appointment,  ReminderLead lead,  bool submitting,  AppFailure? failure,  NotificationChannels? channels)?  success,TResult? Function( Appointment appointment)?  done,TResult? Function( AppFailure failure)?  failure,}) {final _that = this;
switch (_that) {
case ReminderInitial() when initial != null:
return initial();case ReminderLoading() when loading != null:
return loading();case ReminderSuccess() when success != null:
return success(_that.appointment,_that.lead,_that.submitting,_that.failure,_that.channels);case ReminderDone() when done != null:
return done(_that.appointment);case ReminderFailure() when failure != null:
return failure(_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class ReminderInitial implements ReminderState {
  const ReminderInitial();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ReminderInitial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ReminderState.initial()';
}


}




/// @nodoc


class ReminderLoading implements ReminderState {
  const ReminderLoading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ReminderLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ReminderState.loading()';
}


}




/// @nodoc


class ReminderSuccess implements ReminderState {
  const ReminderSuccess({required this.appointment, required this.lead, this.submitting = false, this.failure, this.channels});
  

 final  Appointment appointment;
/// The choice on the screen, not saved yet.
 final  ReminderLead lead;
/// Saving.
@JsonKey() final  bool submitting;
/// Why saving did not work.
 final  AppFailure? failure;
/// The channels the reminder goes by (spec 005, R18); null when nobody
/// asked, and the sheet keeps the words of spec 002.
 final  NotificationChannels? channels;

/// Create a copy of ReminderState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReminderSuccessCopyWith<ReminderSuccess> get copyWith => _$ReminderSuccessCopyWithImpl<ReminderSuccess>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ReminderSuccess&&(identical(other.appointment, appointment) || other.appointment == appointment)&&(identical(other.lead, lead) || other.lead == lead)&&(identical(other.submitting, submitting) || other.submitting == submitting)&&(identical(other.failure, failure) || other.failure == failure)&&(identical(other.channels, channels) || other.channels == channels));
}


@override
int get hashCode {
    return Object.hash(runtimeType,appointment,lead,submitting,failure,channels);
}

@override
String toString() {
    return 'ReminderState.success(appointment: $appointment, lead: $lead, submitting: $submitting, failure: $failure, channels: $channels)';
}


}

/// @nodoc
abstract mixin class $ReminderSuccessCopyWith<$Res> implements $ReminderStateCopyWith<$Res> {
  factory $ReminderSuccessCopyWith(ReminderSuccess value, $Res Function(ReminderSuccess) _then) = _$ReminderSuccessCopyWithImpl;
@useResult
$Res call({
 Appointment appointment, ReminderLead lead, bool submitting, AppFailure? failure, NotificationChannels? channels
});


$AppointmentCopyWith<$Res> get appointment;$NotificationChannelsCopyWith<$Res>? get channels;

}
/// @nodoc
class _$ReminderSuccessCopyWithImpl<$Res>
    implements $ReminderSuccessCopyWith<$Res> {
  _$ReminderSuccessCopyWithImpl(this._self, this._then);

  final ReminderSuccess _self;
  final $Res Function(ReminderSuccess) _then;

/// Create a copy of ReminderState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? appointment = null,Object? lead = null,Object? submitting = null,Object? failure = freezed,Object? channels = freezed,}) {
  return _then(ReminderSuccess(
appointment: null == appointment ? _self.appointment : appointment // ignore: cast_nullable_to_non_nullable
as Appointment,lead: null == lead ? _self.lead : lead // ignore: cast_nullable_to_non_nullable
as ReminderLead,submitting: null == submitting ? _self.submitting : submitting // ignore: cast_nullable_to_non_nullable
as bool,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure?,channels: freezed == channels ? _self.channels : channels // ignore: cast_nullable_to_non_nullable
as NotificationChannels?,
  ));
}

/// Create a copy of ReminderState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AppointmentCopyWith<$Res> get appointment {
  
  return $AppointmentCopyWith<$Res>(_self.appointment, (value) {
    return _then(_self.copyWith(appointment: value));
  });
}/// Create a copy of ReminderState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NotificationChannelsCopyWith<$Res>? get channels {
    if (_self.channels == null) {
    return null;
  }

  return $NotificationChannelsCopyWith<$Res>(_self.channels!, (value) {
    return _then(_self.copyWith(channels: value));
  });
}
}

/// @nodoc


class ReminderDone implements ReminderState {
  const ReminderDone({required this.appointment});
  

 final  Appointment appointment;

/// Create a copy of ReminderState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReminderDoneCopyWith<ReminderDone> get copyWith => _$ReminderDoneCopyWithImpl<ReminderDone>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ReminderDone&&(identical(other.appointment, appointment) || other.appointment == appointment));
}


@override
int get hashCode {
    return Object.hash(runtimeType,appointment);
}

@override
String toString() {
    return 'ReminderState.done(appointment: $appointment)';
}


}

/// @nodoc
abstract mixin class $ReminderDoneCopyWith<$Res> implements $ReminderStateCopyWith<$Res> {
  factory $ReminderDoneCopyWith(ReminderDone value, $Res Function(ReminderDone) _then) = _$ReminderDoneCopyWithImpl;
@useResult
$Res call({
 Appointment appointment
});


$AppointmentCopyWith<$Res> get appointment;

}
/// @nodoc
class _$ReminderDoneCopyWithImpl<$Res>
    implements $ReminderDoneCopyWith<$Res> {
  _$ReminderDoneCopyWithImpl(this._self, this._then);

  final ReminderDone _self;
  final $Res Function(ReminderDone) _then;

/// Create a copy of ReminderState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? appointment = null,}) {
  return _then(ReminderDone(
appointment: null == appointment ? _self.appointment : appointment // ignore: cast_nullable_to_non_nullable
as Appointment,
  ));
}

/// Create a copy of ReminderState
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


class ReminderFailure implements ReminderState {
  const ReminderFailure(this.failure);
  

 final  AppFailure failure;

/// Create a copy of ReminderState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReminderFailureCopyWith<ReminderFailure> get copyWith => _$ReminderFailureCopyWithImpl<ReminderFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ReminderFailure&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failure);
}

@override
String toString() {
    return 'ReminderState.failure(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $ReminderFailureCopyWith<$Res> implements $ReminderStateCopyWith<$Res> {
  factory $ReminderFailureCopyWith(ReminderFailure value, $Res Function(ReminderFailure) _then) = _$ReminderFailureCopyWithImpl;
@useResult
$Res call({
 AppFailure failure
});




}
/// @nodoc
class _$ReminderFailureCopyWithImpl<$Res>
    implements $ReminderFailureCopyWith<$Res> {
  _$ReminderFailureCopyWithImpl(this._self, this._then);

  final ReminderFailure _self;
  final $Res Function(ReminderFailure) _then;

/// Create a copy of ReminderState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(ReminderFailure(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure,
  ));
}


}

// dart format on
