// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'review_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ReviewState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ReviewState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ReviewState()';
}


}

/// @nodoc
class $ReviewStateCopyWith<$Res>  {
$ReviewStateCopyWith(ReviewState _, $Res Function(ReviewState) __);
}


/// Adds pattern-matching-related methods to [ReviewState].
extension ReviewStatePatterns on ReviewState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( ReviewInitial value)?  initial,TResult Function( ReviewLoading value)?  loading,TResult Function( ReviewSuccess value)?  success,TResult Function( ReviewDone value)?  done,TResult Function( ReviewUnavailable value)?  unavailable,TResult Function( ReviewFailure value)?  failure,required TResult orElse(),}){
final _that = this;
switch (_that) {
case ReviewInitial() when initial != null:
return initial(_that);case ReviewLoading() when loading != null:
return loading(_that);case ReviewSuccess() when success != null:
return success(_that);case ReviewDone() when done != null:
return done(_that);case ReviewUnavailable() when unavailable != null:
return unavailable(_that);case ReviewFailure() when failure != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( ReviewInitial value)  initial,required TResult Function( ReviewLoading value)  loading,required TResult Function( ReviewSuccess value)  success,required TResult Function( ReviewDone value)  done,required TResult Function( ReviewUnavailable value)  unavailable,required TResult Function( ReviewFailure value)  failure,}){
final _that = this;
switch (_that) {
case ReviewInitial():
return initial(_that);case ReviewLoading():
return loading(_that);case ReviewSuccess():
return success(_that);case ReviewDone():
return done(_that);case ReviewUnavailable():
return unavailable(_that);case ReviewFailure():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( ReviewInitial value)?  initial,TResult? Function( ReviewLoading value)?  loading,TResult? Function( ReviewSuccess value)?  success,TResult? Function( ReviewDone value)?  done,TResult? Function( ReviewUnavailable value)?  unavailable,TResult? Function( ReviewFailure value)?  failure,}){
final _that = this;
switch (_that) {
case ReviewInitial() when initial != null:
return initial(_that);case ReviewLoading() when loading != null:
return loading(_that);case ReviewSuccess() when success != null:
return success(_that);case ReviewDone() when done != null:
return done(_that);case ReviewUnavailable() when unavailable != null:
return unavailable(_that);case ReviewFailure() when failure != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function()?  loading,TResult Function( Appointment appointment,  int rating,  Set<ReviewPraise> praises,  bool submitting,  AppFailure? failure)?  success,TResult Function( Appointment appointment)?  done,TResult Function( Appointment appointment)?  unavailable,TResult Function( AppFailure failure)?  failure,required TResult orElse(),}) {final _that = this;
switch (_that) {
case ReviewInitial() when initial != null:
return initial();case ReviewLoading() when loading != null:
return loading();case ReviewSuccess() when success != null:
return success(_that.appointment,_that.rating,_that.praises,_that.submitting,_that.failure);case ReviewDone() when done != null:
return done(_that.appointment);case ReviewUnavailable() when unavailable != null:
return unavailable(_that.appointment);case ReviewFailure() when failure != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function()  loading,required TResult Function( Appointment appointment,  int rating,  Set<ReviewPraise> praises,  bool submitting,  AppFailure? failure)  success,required TResult Function( Appointment appointment)  done,required TResult Function( Appointment appointment)  unavailable,required TResult Function( AppFailure failure)  failure,}) {final _that = this;
switch (_that) {
case ReviewInitial():
return initial();case ReviewLoading():
return loading();case ReviewSuccess():
return success(_that.appointment,_that.rating,_that.praises,_that.submitting,_that.failure);case ReviewDone():
return done(_that.appointment);case ReviewUnavailable():
return unavailable(_that.appointment);case ReviewFailure():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function()?  loading,TResult? Function( Appointment appointment,  int rating,  Set<ReviewPraise> praises,  bool submitting,  AppFailure? failure)?  success,TResult? Function( Appointment appointment)?  done,TResult? Function( Appointment appointment)?  unavailable,TResult? Function( AppFailure failure)?  failure,}) {final _that = this;
switch (_that) {
case ReviewInitial() when initial != null:
return initial();case ReviewLoading() when loading != null:
return loading();case ReviewSuccess() when success != null:
return success(_that.appointment,_that.rating,_that.praises,_that.submitting,_that.failure);case ReviewDone() when done != null:
return done(_that.appointment);case ReviewUnavailable() when unavailable != null:
return unavailable(_that.appointment);case ReviewFailure() when failure != null:
return failure(_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class ReviewInitial implements ReviewState {
  const ReviewInitial();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ReviewInitial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ReviewState.initial()';
}


}




/// @nodoc


class ReviewLoading implements ReviewState {
  const ReviewLoading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ReviewLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ReviewState.loading()';
}


}




/// @nodoc


class ReviewSuccess implements ReviewState {
  const ReviewSuccess({required this.appointment, this.rating = 0,  Set<ReviewPraise> praises = const <ReviewPraise>{}, this.submitting = false, this.failure}): _praises = praises;
  

 final  Appointment appointment;
/// From 1 to 5; 0 while she has not picked a star.
@JsonKey() final  int rating;
/// What she liked most.
 final  Set<ReviewPraise> _praises;
/// What she liked most.
@JsonKey() Set<ReviewPraise> get praises {
  if (_praises is EqualUnmodifiableSetView) return _praises;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_praises);
}

/// Sending.
@JsonKey() final  bool submitting;
/// Why sending did not work.
 final  AppFailure? failure;

/// Create a copy of ReviewState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReviewSuccessCopyWith<ReviewSuccess> get copyWith => _$ReviewSuccessCopyWithImpl<ReviewSuccess>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ReviewSuccess&&(identical(other.appointment, appointment) || other.appointment == appointment)&&(identical(other.rating, rating) || other.rating == rating)&&const DeepCollectionEquality().equals(other.praises, _praises)&&(identical(other.submitting, submitting) || other.submitting == submitting)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,appointment,rating,const DeepCollectionEquality().hash(_praises),submitting,failure);
}

@override
String toString() {
    return 'ReviewState.success(appointment: $appointment, rating: $rating, praises: $praises, submitting: $submitting, failure: $failure)';
}


}

/// @nodoc
abstract mixin class $ReviewSuccessCopyWith<$Res> implements $ReviewStateCopyWith<$Res> {
  factory $ReviewSuccessCopyWith(ReviewSuccess value, $Res Function(ReviewSuccess) _then) = _$ReviewSuccessCopyWithImpl;
@useResult
$Res call({
 Appointment appointment, int rating, Set<ReviewPraise> praises, bool submitting, AppFailure? failure
});


$AppointmentCopyWith<$Res> get appointment;

}
/// @nodoc
class _$ReviewSuccessCopyWithImpl<$Res>
    implements $ReviewSuccessCopyWith<$Res> {
  _$ReviewSuccessCopyWithImpl(this._self, this._then);

  final ReviewSuccess _self;
  final $Res Function(ReviewSuccess) _then;

/// Create a copy of ReviewState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? appointment = null,Object? rating = null,Object? praises = null,Object? submitting = null,Object? failure = freezed,}) {
  return _then(ReviewSuccess(
appointment: null == appointment ? _self.appointment : appointment // ignore: cast_nullable_to_non_nullable
as Appointment,rating: null == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as int,praises: null == praises ? _self._praises : praises // ignore: cast_nullable_to_non_nullable
as Set<ReviewPraise>,submitting: null == submitting ? _self.submitting : submitting // ignore: cast_nullable_to_non_nullable
as bool,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure?,
  ));
}

/// Create a copy of ReviewState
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


class ReviewDone implements ReviewState {
  const ReviewDone({required this.appointment});
  

 final  Appointment appointment;

/// Create a copy of ReviewState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReviewDoneCopyWith<ReviewDone> get copyWith => _$ReviewDoneCopyWithImpl<ReviewDone>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ReviewDone&&(identical(other.appointment, appointment) || other.appointment == appointment));
}


@override
int get hashCode {
    return Object.hash(runtimeType,appointment);
}

@override
String toString() {
    return 'ReviewState.done(appointment: $appointment)';
}


}

/// @nodoc
abstract mixin class $ReviewDoneCopyWith<$Res> implements $ReviewStateCopyWith<$Res> {
  factory $ReviewDoneCopyWith(ReviewDone value, $Res Function(ReviewDone) _then) = _$ReviewDoneCopyWithImpl;
@useResult
$Res call({
 Appointment appointment
});


$AppointmentCopyWith<$Res> get appointment;

}
/// @nodoc
class _$ReviewDoneCopyWithImpl<$Res>
    implements $ReviewDoneCopyWith<$Res> {
  _$ReviewDoneCopyWithImpl(this._self, this._then);

  final ReviewDone _self;
  final $Res Function(ReviewDone) _then;

/// Create a copy of ReviewState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? appointment = null,}) {
  return _then(ReviewDone(
appointment: null == appointment ? _self.appointment : appointment // ignore: cast_nullable_to_non_nullable
as Appointment,
  ));
}

/// Create a copy of ReviewState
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


class ReviewUnavailable implements ReviewState {
  const ReviewUnavailable({required this.appointment});
  

 final  Appointment appointment;

/// Create a copy of ReviewState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReviewUnavailableCopyWith<ReviewUnavailable> get copyWith => _$ReviewUnavailableCopyWithImpl<ReviewUnavailable>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ReviewUnavailable&&(identical(other.appointment, appointment) || other.appointment == appointment));
}


@override
int get hashCode {
    return Object.hash(runtimeType,appointment);
}

@override
String toString() {
    return 'ReviewState.unavailable(appointment: $appointment)';
}


}

/// @nodoc
abstract mixin class $ReviewUnavailableCopyWith<$Res> implements $ReviewStateCopyWith<$Res> {
  factory $ReviewUnavailableCopyWith(ReviewUnavailable value, $Res Function(ReviewUnavailable) _then) = _$ReviewUnavailableCopyWithImpl;
@useResult
$Res call({
 Appointment appointment
});


$AppointmentCopyWith<$Res> get appointment;

}
/// @nodoc
class _$ReviewUnavailableCopyWithImpl<$Res>
    implements $ReviewUnavailableCopyWith<$Res> {
  _$ReviewUnavailableCopyWithImpl(this._self, this._then);

  final ReviewUnavailable _self;
  final $Res Function(ReviewUnavailable) _then;

/// Create a copy of ReviewState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? appointment = null,}) {
  return _then(ReviewUnavailable(
appointment: null == appointment ? _self.appointment : appointment // ignore: cast_nullable_to_non_nullable
as Appointment,
  ));
}

/// Create a copy of ReviewState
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


class ReviewFailure implements ReviewState {
  const ReviewFailure(this.failure);
  

 final  AppFailure failure;

/// Create a copy of ReviewState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReviewFailureCopyWith<ReviewFailure> get copyWith => _$ReviewFailureCopyWithImpl<ReviewFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ReviewFailure&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failure);
}

@override
String toString() {
    return 'ReviewState.failure(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $ReviewFailureCopyWith<$Res> implements $ReviewStateCopyWith<$Res> {
  factory $ReviewFailureCopyWith(ReviewFailure value, $Res Function(ReviewFailure) _then) = _$ReviewFailureCopyWithImpl;
@useResult
$Res call({
 AppFailure failure
});




}
/// @nodoc
class _$ReviewFailureCopyWithImpl<$Res>
    implements $ReviewFailureCopyWith<$Res> {
  _$ReviewFailureCopyWithImpl(this._self, this._then);

  final ReviewFailure _self;
  final $Res Function(ReviewFailure) _then;

/// Create a copy of ReviewState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(ReviewFailure(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure,
  ));
}


}

// dart format on
