// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'cancel_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CancelState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is CancelState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'CancelState()';
}


}

/// @nodoc
class $CancelStateCopyWith<$Res>  {
$CancelStateCopyWith(CancelState _, $Res Function(CancelState) __);
}


/// Adds pattern-matching-related methods to [CancelState].
extension CancelStatePatterns on CancelState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( CancelInitial value)?  initial,TResult Function( CancelLoading value)?  loading,TResult Function( CancelSuccess value)?  success,TResult Function( CancelDone value)?  done,TResult Function( CancelFailure value)?  failure,required TResult orElse(),}){
final _that = this;
switch (_that) {
case CancelInitial() when initial != null:
return initial(_that);case CancelLoading() when loading != null:
return loading(_that);case CancelSuccess() when success != null:
return success(_that);case CancelDone() when done != null:
return done(_that);case CancelFailure() when failure != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( CancelInitial value)  initial,required TResult Function( CancelLoading value)  loading,required TResult Function( CancelSuccess value)  success,required TResult Function( CancelDone value)  done,required TResult Function( CancelFailure value)  failure,}){
final _that = this;
switch (_that) {
case CancelInitial():
return initial(_that);case CancelLoading():
return loading(_that);case CancelSuccess():
return success(_that);case CancelDone():
return done(_that);case CancelFailure():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( CancelInitial value)?  initial,TResult? Function( CancelLoading value)?  loading,TResult? Function( CancelSuccess value)?  success,TResult? Function( CancelDone value)?  done,TResult? Function( CancelFailure value)?  failure,}){
final _that = this;
switch (_that) {
case CancelInitial() when initial != null:
return initial(_that);case CancelLoading() when loading != null:
return loading(_that);case CancelSuccess() when success != null:
return success(_that);case CancelDone() when done != null:
return done(_that);case CancelFailure() when failure != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function()?  loading,TResult Function( Appointment appointment,  bool late,  bool canReschedule,  CancelReason? reason,  bool submitting,  AppFailure? failure)?  success,TResult Function( Appointment appointment)?  done,TResult Function( AppFailure failure)?  failure,required TResult orElse(),}) {final _that = this;
switch (_that) {
case CancelInitial() when initial != null:
return initial();case CancelLoading() when loading != null:
return loading();case CancelSuccess() when success != null:
return success(_that.appointment,_that.late,_that.canReschedule,_that.reason,_that.submitting,_that.failure);case CancelDone() when done != null:
return done(_that.appointment);case CancelFailure() when failure != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function()  loading,required TResult Function( Appointment appointment,  bool late,  bool canReschedule,  CancelReason? reason,  bool submitting,  AppFailure? failure)  success,required TResult Function( Appointment appointment)  done,required TResult Function( AppFailure failure)  failure,}) {final _that = this;
switch (_that) {
case CancelInitial():
return initial();case CancelLoading():
return loading();case CancelSuccess():
return success(_that.appointment,_that.late,_that.canReschedule,_that.reason,_that.submitting,_that.failure);case CancelDone():
return done(_that.appointment);case CancelFailure():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function()?  loading,TResult? Function( Appointment appointment,  bool late,  bool canReschedule,  CancelReason? reason,  bool submitting,  AppFailure? failure)?  success,TResult? Function( Appointment appointment)?  done,TResult? Function( AppFailure failure)?  failure,}) {final _that = this;
switch (_that) {
case CancelInitial() when initial != null:
return initial();case CancelLoading() when loading != null:
return loading();case CancelSuccess() when success != null:
return success(_that.appointment,_that.late,_that.canReschedule,_that.reason,_that.submitting,_that.failure);case CancelDone() when done != null:
return done(_that.appointment);case CancelFailure() when failure != null:
return failure(_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class CancelInitial implements CancelState {
  const CancelInitial();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is CancelInitial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'CancelState.initial()';
}


}




/// @nodoc


class CancelLoading implements CancelState {
  const CancelLoading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is CancelLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'CancelState.loading()';
}


}




/// @nodoc


class CancelSuccess implements CancelState {
  const CancelSuccess({required this.appointment, required this.late, this.canReschedule = true, this.reason, this.submitting = false, this.failure});
  

 final  Appointment appointment;
/// The notice the place asks for is over (CLI-42, "fora do prazo").
 final  bool late;
/// Whether "Remarcar" is still offered: after the notice, only while she
/// has not moved it once already (decision of 23/11/2026).
@JsonKey() final  bool canReschedule;
/// Why she cancels, when she says.
 final  CancelReason? reason;
/// Cancelling.
@JsonKey() final  bool submitting;
/// Why cancelling did not work.
 final  AppFailure? failure;

/// Create a copy of CancelState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CancelSuccessCopyWith<CancelSuccess> get copyWith => _$CancelSuccessCopyWithImpl<CancelSuccess>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is CancelSuccess&&(identical(other.appointment, appointment) || other.appointment == appointment)&&(identical(other.late, late) || other.late == late)&&(identical(other.canReschedule, canReschedule) || other.canReschedule == canReschedule)&&(identical(other.reason, reason) || other.reason == reason)&&(identical(other.submitting, submitting) || other.submitting == submitting)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,appointment,late,canReschedule,reason,submitting,failure);
}

@override
String toString() {
    return 'CancelState.success(appointment: $appointment, late: $late, canReschedule: $canReschedule, reason: $reason, submitting: $submitting, failure: $failure)';
}


}

/// @nodoc
abstract mixin class $CancelSuccessCopyWith<$Res> implements $CancelStateCopyWith<$Res> {
  factory $CancelSuccessCopyWith(CancelSuccess value, $Res Function(CancelSuccess) _then) = _$CancelSuccessCopyWithImpl;
@useResult
$Res call({
 Appointment appointment, bool late, bool canReschedule, CancelReason? reason, bool submitting, AppFailure? failure
});


$AppointmentCopyWith<$Res> get appointment;

}
/// @nodoc
class _$CancelSuccessCopyWithImpl<$Res>
    implements $CancelSuccessCopyWith<$Res> {
  _$CancelSuccessCopyWithImpl(this._self, this._then);

  final CancelSuccess _self;
  final $Res Function(CancelSuccess) _then;

/// Create a copy of CancelState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? appointment = null,Object? late = null,Object? canReschedule = null,Object? reason = freezed,Object? submitting = null,Object? failure = freezed,}) {
  return _then(CancelSuccess(
appointment: null == appointment ? _self.appointment : appointment // ignore: cast_nullable_to_non_nullable
as Appointment,late: null == late ? _self.late : late // ignore: cast_nullable_to_non_nullable
as bool,canReschedule: null == canReschedule ? _self.canReschedule : canReschedule // ignore: cast_nullable_to_non_nullable
as bool,reason: freezed == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as CancelReason?,submitting: null == submitting ? _self.submitting : submitting // ignore: cast_nullable_to_non_nullable
as bool,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure?,
  ));
}

/// Create a copy of CancelState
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


class CancelDone implements CancelState {
  const CancelDone({required this.appointment});
  

 final  Appointment appointment;

/// Create a copy of CancelState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CancelDoneCopyWith<CancelDone> get copyWith => _$CancelDoneCopyWithImpl<CancelDone>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is CancelDone&&(identical(other.appointment, appointment) || other.appointment == appointment));
}


@override
int get hashCode {
    return Object.hash(runtimeType,appointment);
}

@override
String toString() {
    return 'CancelState.done(appointment: $appointment)';
}


}

/// @nodoc
abstract mixin class $CancelDoneCopyWith<$Res> implements $CancelStateCopyWith<$Res> {
  factory $CancelDoneCopyWith(CancelDone value, $Res Function(CancelDone) _then) = _$CancelDoneCopyWithImpl;
@useResult
$Res call({
 Appointment appointment
});


$AppointmentCopyWith<$Res> get appointment;

}
/// @nodoc
class _$CancelDoneCopyWithImpl<$Res>
    implements $CancelDoneCopyWith<$Res> {
  _$CancelDoneCopyWithImpl(this._self, this._then);

  final CancelDone _self;
  final $Res Function(CancelDone) _then;

/// Create a copy of CancelState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? appointment = null,}) {
  return _then(CancelDone(
appointment: null == appointment ? _self.appointment : appointment // ignore: cast_nullable_to_non_nullable
as Appointment,
  ));
}

/// Create a copy of CancelState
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


class CancelFailure implements CancelState {
  const CancelFailure(this.failure);
  

 final  AppFailure failure;

/// Create a copy of CancelState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CancelFailureCopyWith<CancelFailure> get copyWith => _$CancelFailureCopyWithImpl<CancelFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is CancelFailure&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failure);
}

@override
String toString() {
    return 'CancelState.failure(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $CancelFailureCopyWith<$Res> implements $CancelStateCopyWith<$Res> {
  factory $CancelFailureCopyWith(CancelFailure value, $Res Function(CancelFailure) _then) = _$CancelFailureCopyWithImpl;
@useResult
$Res call({
 AppFailure failure
});




}
/// @nodoc
class _$CancelFailureCopyWithImpl<$Res>
    implements $CancelFailureCopyWith<$Res> {
  _$CancelFailureCopyWithImpl(this._self, this._then);

  final CancelFailure _self;
  final $Res Function(CancelFailure) _then;

/// Create a copy of CancelState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(CancelFailure(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure,
  ));
}


}

// dart format on
