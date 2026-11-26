// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'salon_appointment_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SalonAppointmentState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SalonAppointmentState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SalonAppointmentState()';
}


}

/// @nodoc
class $SalonAppointmentStateCopyWith<$Res>  {
$SalonAppointmentStateCopyWith(SalonAppointmentState _, $Res Function(SalonAppointmentState) __);
}


/// Adds pattern-matching-related methods to [SalonAppointmentState].
extension SalonAppointmentStatePatterns on SalonAppointmentState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( SalonAppointmentLoading value)?  loading,TResult Function( SalonAppointmentNotFound value)?  notFound,TResult Function( SalonAppointmentFailure value)?  failure,TResult Function( SalonAppointmentSuccess value)?  success,required TResult orElse(),}){
final _that = this;
switch (_that) {
case SalonAppointmentLoading() when loading != null:
return loading(_that);case SalonAppointmentNotFound() when notFound != null:
return notFound(_that);case SalonAppointmentFailure() when failure != null:
return failure(_that);case SalonAppointmentSuccess() when success != null:
return success(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( SalonAppointmentLoading value)  loading,required TResult Function( SalonAppointmentNotFound value)  notFound,required TResult Function( SalonAppointmentFailure value)  failure,required TResult Function( SalonAppointmentSuccess value)  success,}){
final _that = this;
switch (_that) {
case SalonAppointmentLoading():
return loading(_that);case SalonAppointmentNotFound():
return notFound(_that);case SalonAppointmentFailure():
return failure(_that);case SalonAppointmentSuccess():
return success(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( SalonAppointmentLoading value)?  loading,TResult? Function( SalonAppointmentNotFound value)?  notFound,TResult? Function( SalonAppointmentFailure value)?  failure,TResult? Function( SalonAppointmentSuccess value)?  success,}){
final _that = this;
switch (_that) {
case SalonAppointmentLoading() when loading != null:
return loading(_that);case SalonAppointmentNotFound() when notFound != null:
return notFound(_that);case SalonAppointmentFailure() when failure != null:
return failure(_that);case SalonAppointmentSuccess() when success != null:
return success(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  loading,TResult Function()?  notFound,TResult Function( AppFailure failure)?  failure,TResult Function( SalonAppointment appointment,  CloseOutcome? closing,  AppFailure? closeFailure)?  success,required TResult orElse(),}) {final _that = this;
switch (_that) {
case SalonAppointmentLoading() when loading != null:
return loading();case SalonAppointmentNotFound() when notFound != null:
return notFound();case SalonAppointmentFailure() when failure != null:
return failure(_that.failure);case SalonAppointmentSuccess() when success != null:
return success(_that.appointment,_that.closing,_that.closeFailure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  loading,required TResult Function()  notFound,required TResult Function( AppFailure failure)  failure,required TResult Function( SalonAppointment appointment,  CloseOutcome? closing,  AppFailure? closeFailure)  success,}) {final _that = this;
switch (_that) {
case SalonAppointmentLoading():
return loading();case SalonAppointmentNotFound():
return notFound();case SalonAppointmentFailure():
return failure(_that.failure);case SalonAppointmentSuccess():
return success(_that.appointment,_that.closing,_that.closeFailure);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  loading,TResult? Function()?  notFound,TResult? Function( AppFailure failure)?  failure,TResult? Function( SalonAppointment appointment,  CloseOutcome? closing,  AppFailure? closeFailure)?  success,}) {final _that = this;
switch (_that) {
case SalonAppointmentLoading() when loading != null:
return loading();case SalonAppointmentNotFound() when notFound != null:
return notFound();case SalonAppointmentFailure() when failure != null:
return failure(_that.failure);case SalonAppointmentSuccess() when success != null:
return success(_that.appointment,_that.closing,_that.closeFailure);case _:
  return null;

}
}

}

/// @nodoc


class SalonAppointmentLoading implements SalonAppointmentState {
  const SalonAppointmentLoading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SalonAppointmentLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SalonAppointmentState.loading()';
}


}




/// @nodoc


class SalonAppointmentNotFound implements SalonAppointmentState {
  const SalonAppointmentNotFound();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SalonAppointmentNotFound);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SalonAppointmentState.notFound()';
}


}




/// @nodoc


class SalonAppointmentFailure implements SalonAppointmentState {
  const SalonAppointmentFailure(this.failure);
  

 final  AppFailure failure;

/// Create a copy of SalonAppointmentState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SalonAppointmentFailureCopyWith<SalonAppointmentFailure> get copyWith => _$SalonAppointmentFailureCopyWithImpl<SalonAppointmentFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SalonAppointmentFailure&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failure);
}

@override
String toString() {
    return 'SalonAppointmentState.failure(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $SalonAppointmentFailureCopyWith<$Res> implements $SalonAppointmentStateCopyWith<$Res> {
  factory $SalonAppointmentFailureCopyWith(SalonAppointmentFailure value, $Res Function(SalonAppointmentFailure) _then) = _$SalonAppointmentFailureCopyWithImpl;
@useResult
$Res call({
 AppFailure failure
});




}
/// @nodoc
class _$SalonAppointmentFailureCopyWithImpl<$Res>
    implements $SalonAppointmentFailureCopyWith<$Res> {
  _$SalonAppointmentFailureCopyWithImpl(this._self, this._then);

  final SalonAppointmentFailure _self;
  final $Res Function(SalonAppointmentFailure) _then;

/// Create a copy of SalonAppointmentState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(SalonAppointmentFailure(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure,
  ));
}


}

/// @nodoc


class SalonAppointmentSuccess implements SalonAppointmentState {
  const SalonAppointmentSuccess({required this.appointment, this.closing, this.closeFailure});
  

 final  SalonAppointment appointment;
 final  CloseOutcome? closing;
 final  AppFailure? closeFailure;

/// Create a copy of SalonAppointmentState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SalonAppointmentSuccessCopyWith<SalonAppointmentSuccess> get copyWith => _$SalonAppointmentSuccessCopyWithImpl<SalonAppointmentSuccess>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SalonAppointmentSuccess&&(identical(other.appointment, appointment) || other.appointment == appointment)&&(identical(other.closing, closing) || other.closing == closing)&&(identical(other.closeFailure, closeFailure) || other.closeFailure == closeFailure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,appointment,closing,closeFailure);
}

@override
String toString() {
    return 'SalonAppointmentState.success(appointment: $appointment, closing: $closing, closeFailure: $closeFailure)';
}


}

/// @nodoc
abstract mixin class $SalonAppointmentSuccessCopyWith<$Res> implements $SalonAppointmentStateCopyWith<$Res> {
  factory $SalonAppointmentSuccessCopyWith(SalonAppointmentSuccess value, $Res Function(SalonAppointmentSuccess) _then) = _$SalonAppointmentSuccessCopyWithImpl;
@useResult
$Res call({
 SalonAppointment appointment, CloseOutcome? closing, AppFailure? closeFailure
});




}
/// @nodoc
class _$SalonAppointmentSuccessCopyWithImpl<$Res>
    implements $SalonAppointmentSuccessCopyWith<$Res> {
  _$SalonAppointmentSuccessCopyWithImpl(this._self, this._then);

  final SalonAppointmentSuccess _self;
  final $Res Function(SalonAppointmentSuccess) _then;

/// Create a copy of SalonAppointmentState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? appointment = null,Object? closing = freezed,Object? closeFailure = freezed,}) {
  return _then(SalonAppointmentSuccess(
appointment: null == appointment ? _self.appointment : appointment // ignore: cast_nullable_to_non_nullable
as SalonAppointment,closing: freezed == closing ? _self.closing : closing // ignore: cast_nullable_to_non_nullable
as CloseOutcome?,closeFailure: freezed == closeFailure ? _self.closeFailure : closeFailure // ignore: cast_nullable_to_non_nullable
as AppFailure?,
  ));
}


}

// dart format on
