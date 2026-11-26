// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'appointment_detail_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AppointmentDetailState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AppointmentDetailState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'AppointmentDetailState()';
}


}

/// @nodoc
class $AppointmentDetailStateCopyWith<$Res>  {
$AppointmentDetailStateCopyWith(AppointmentDetailState _, $Res Function(AppointmentDetailState) __);
}


/// Adds pattern-matching-related methods to [AppointmentDetailState].
extension AppointmentDetailStatePatterns on AppointmentDetailState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( AppointmentDetailInitial value)?  initial,TResult Function( AppointmentDetailLoading value)?  loading,TResult Function( AppointmentDetailSuccess value)?  success,TResult Function( AppointmentDetailFailure value)?  failure,required TResult orElse(),}){
final _that = this;
switch (_that) {
case AppointmentDetailInitial() when initial != null:
return initial(_that);case AppointmentDetailLoading() when loading != null:
return loading(_that);case AppointmentDetailSuccess() when success != null:
return success(_that);case AppointmentDetailFailure() when failure != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( AppointmentDetailInitial value)  initial,required TResult Function( AppointmentDetailLoading value)  loading,required TResult Function( AppointmentDetailSuccess value)  success,required TResult Function( AppointmentDetailFailure value)  failure,}){
final _that = this;
switch (_that) {
case AppointmentDetailInitial():
return initial(_that);case AppointmentDetailLoading():
return loading(_that);case AppointmentDetailSuccess():
return success(_that);case AppointmentDetailFailure():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( AppointmentDetailInitial value)?  initial,TResult? Function( AppointmentDetailLoading value)?  loading,TResult? Function( AppointmentDetailSuccess value)?  success,TResult? Function( AppointmentDetailFailure value)?  failure,}){
final _that = this;
switch (_that) {
case AppointmentDetailInitial() when initial != null:
return initial(_that);case AppointmentDetailLoading() when loading != null:
return loading(_that);case AppointmentDetailSuccess() when success != null:
return success(_that);case AppointmentDetailFailure() when failure != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function()?  loading,TResult Function( Appointment appointment,  bool withinNotice,  bool canReschedule,  bool canAddToCalendar,  bool confirming,  AppFailure? actionFailure)?  success,TResult Function( AppFailure failure)?  failure,required TResult orElse(),}) {final _that = this;
switch (_that) {
case AppointmentDetailInitial() when initial != null:
return initial();case AppointmentDetailLoading() when loading != null:
return loading();case AppointmentDetailSuccess() when success != null:
return success(_that.appointment,_that.withinNotice,_that.canReschedule,_that.canAddToCalendar,_that.confirming,_that.actionFailure);case AppointmentDetailFailure() when failure != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function()  loading,required TResult Function( Appointment appointment,  bool withinNotice,  bool canReschedule,  bool canAddToCalendar,  bool confirming,  AppFailure? actionFailure)  success,required TResult Function( AppFailure failure)  failure,}) {final _that = this;
switch (_that) {
case AppointmentDetailInitial():
return initial();case AppointmentDetailLoading():
return loading();case AppointmentDetailSuccess():
return success(_that.appointment,_that.withinNotice,_that.canReschedule,_that.canAddToCalendar,_that.confirming,_that.actionFailure);case AppointmentDetailFailure():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function()?  loading,TResult? Function( Appointment appointment,  bool withinNotice,  bool canReschedule,  bool canAddToCalendar,  bool confirming,  AppFailure? actionFailure)?  success,TResult? Function( AppFailure failure)?  failure,}) {final _that = this;
switch (_that) {
case AppointmentDetailInitial() when initial != null:
return initial();case AppointmentDetailLoading() when loading != null:
return loading();case AppointmentDetailSuccess() when success != null:
return success(_that.appointment,_that.withinNotice,_that.canReschedule,_that.canAddToCalendar,_that.confirming,_that.actionFailure);case AppointmentDetailFailure() when failure != null:
return failure(_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class AppointmentDetailInitial implements AppointmentDetailState {
  const AppointmentDetailInitial();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AppointmentDetailInitial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'AppointmentDetailState.initial()';
}


}




/// @nodoc


class AppointmentDetailLoading implements AppointmentDetailState {
  const AppointmentDetailLoading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AppointmentDetailLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'AppointmentDetailState.loading()';
}


}




/// @nodoc


class AppointmentDetailSuccess implements AppointmentDetailState {
  const AppointmentDetailSuccess({required this.appointment, this.withinNotice = true, this.canReschedule = true, this.canAddToCalendar = true, this.confirming = false, this.actionFailure});
  

 final  Appointment appointment;
/// Whether she can still cancel or move it within the notice the place
/// asks for; after it, the screen says so and suggests rescheduling.
@JsonKey() final  bool withinNotice;
/// Whether "Remarcar" is still offered: always within the notice, and
/// once after it (decision of 23/11/2026).
@JsonKey() final  bool canReschedule;
/// Whether "Pôr no calendário do celular" is offered: only for one
/// still to come and not started (spec 005, FR-071).
@JsonKey() final  bool canAddToCalendar;
/// Telling the place she is coming.
@JsonKey() final  bool confirming;
/// Why confirming her presence did not work.
 final  AppFailure? actionFailure;

/// Create a copy of AppointmentDetailState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppointmentDetailSuccessCopyWith<AppointmentDetailSuccess> get copyWith => _$AppointmentDetailSuccessCopyWithImpl<AppointmentDetailSuccess>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AppointmentDetailSuccess&&(identical(other.appointment, appointment) || other.appointment == appointment)&&(identical(other.withinNotice, withinNotice) || other.withinNotice == withinNotice)&&(identical(other.canReschedule, canReschedule) || other.canReschedule == canReschedule)&&(identical(other.canAddToCalendar, canAddToCalendar) || other.canAddToCalendar == canAddToCalendar)&&(identical(other.confirming, confirming) || other.confirming == confirming)&&(identical(other.actionFailure, actionFailure) || other.actionFailure == actionFailure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,appointment,withinNotice,canReschedule,canAddToCalendar,confirming,actionFailure);
}

@override
String toString() {
    return 'AppointmentDetailState.success(appointment: $appointment, withinNotice: $withinNotice, canReschedule: $canReschedule, canAddToCalendar: $canAddToCalendar, confirming: $confirming, actionFailure: $actionFailure)';
}


}

/// @nodoc
abstract mixin class $AppointmentDetailSuccessCopyWith<$Res> implements $AppointmentDetailStateCopyWith<$Res> {
  factory $AppointmentDetailSuccessCopyWith(AppointmentDetailSuccess value, $Res Function(AppointmentDetailSuccess) _then) = _$AppointmentDetailSuccessCopyWithImpl;
@useResult
$Res call({
 Appointment appointment, bool withinNotice, bool canReschedule, bool canAddToCalendar, bool confirming, AppFailure? actionFailure
});


$AppointmentCopyWith<$Res> get appointment;

}
/// @nodoc
class _$AppointmentDetailSuccessCopyWithImpl<$Res>
    implements $AppointmentDetailSuccessCopyWith<$Res> {
  _$AppointmentDetailSuccessCopyWithImpl(this._self, this._then);

  final AppointmentDetailSuccess _self;
  final $Res Function(AppointmentDetailSuccess) _then;

/// Create a copy of AppointmentDetailState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? appointment = null,Object? withinNotice = null,Object? canReschedule = null,Object? canAddToCalendar = null,Object? confirming = null,Object? actionFailure = freezed,}) {
  return _then(AppointmentDetailSuccess(
appointment: null == appointment ? _self.appointment : appointment // ignore: cast_nullable_to_non_nullable
as Appointment,withinNotice: null == withinNotice ? _self.withinNotice : withinNotice // ignore: cast_nullable_to_non_nullable
as bool,canReschedule: null == canReschedule ? _self.canReschedule : canReschedule // ignore: cast_nullable_to_non_nullable
as bool,canAddToCalendar: null == canAddToCalendar ? _self.canAddToCalendar : canAddToCalendar // ignore: cast_nullable_to_non_nullable
as bool,confirming: null == confirming ? _self.confirming : confirming // ignore: cast_nullable_to_non_nullable
as bool,actionFailure: freezed == actionFailure ? _self.actionFailure : actionFailure // ignore: cast_nullable_to_non_nullable
as AppFailure?,
  ));
}

/// Create a copy of AppointmentDetailState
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


class AppointmentDetailFailure implements AppointmentDetailState {
  const AppointmentDetailFailure(this.failure);
  

 final  AppFailure failure;

/// Create a copy of AppointmentDetailState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppointmentDetailFailureCopyWith<AppointmentDetailFailure> get copyWith => _$AppointmentDetailFailureCopyWithImpl<AppointmentDetailFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AppointmentDetailFailure&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failure);
}

@override
String toString() {
    return 'AppointmentDetailState.failure(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $AppointmentDetailFailureCopyWith<$Res> implements $AppointmentDetailStateCopyWith<$Res> {
  factory $AppointmentDetailFailureCopyWith(AppointmentDetailFailure value, $Res Function(AppointmentDetailFailure) _then) = _$AppointmentDetailFailureCopyWithImpl;
@useResult
$Res call({
 AppFailure failure
});




}
/// @nodoc
class _$AppointmentDetailFailureCopyWithImpl<$Res>
    implements $AppointmentDetailFailureCopyWith<$Res> {
  _$AppointmentDetailFailureCopyWithImpl(this._self, this._then);

  final AppointmentDetailFailure _self;
  final $Res Function(AppointmentDetailFailure) _then;

/// Create a copy of AppointmentDetailState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(AppointmentDetailFailure(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure,
  ));
}


}

// dart format on
