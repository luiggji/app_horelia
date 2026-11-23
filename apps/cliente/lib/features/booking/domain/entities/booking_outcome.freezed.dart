// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'booking_outcome.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$BookingOutcome {

 BookingOutcomeKind get kind; Appointment get appointment;
/// Create a copy of BookingOutcome
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BookingOutcomeCopyWith<BookingOutcome> get copyWith => _$BookingOutcomeCopyWithImpl<BookingOutcome>(this as BookingOutcome, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as BookingOutcome;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BookingOutcome&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.appointment, _this.appointment) || other.appointment == _this.appointment));
}


@override
int get hashCode {
  final _this = this as BookingOutcome;
  return Object.hash(runtimeType,_this.kind,_this.appointment);
}

@override
String toString() {
  final _this = this as BookingOutcome;
  return 'BookingOutcome(kind: ${_this.kind}, appointment: ${_this.appointment})';
}


}

/// @nodoc
abstract mixin class $BookingOutcomeCopyWith<$Res>  {
  factory $BookingOutcomeCopyWith(BookingOutcome value, $Res Function(BookingOutcome) _then) = _$BookingOutcomeCopyWithImpl;
@useResult
$Res call({
 BookingOutcomeKind kind, Appointment appointment
});


$AppointmentCopyWith<$Res> get appointment;

}
/// @nodoc
class _$BookingOutcomeCopyWithImpl<$Res>
    implements $BookingOutcomeCopyWith<$Res> {
  _$BookingOutcomeCopyWithImpl(this._self, this._then);

  final BookingOutcome _self;
  final $Res Function(BookingOutcome) _then;

/// Create a copy of BookingOutcome
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? kind = null,Object? appointment = null,}) {
  return _then(BookingOutcome(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as BookingOutcomeKind,appointment: null == appointment ? _self.appointment : appointment // ignore: cast_nullable_to_non_nullable
as Appointment,
  ));
}
/// Create a copy of BookingOutcome
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AppointmentCopyWith<$Res> get appointment {
  
  return $AppointmentCopyWith<$Res>(_self.appointment, (value) {
    return _then(_self.copyWith(appointment: value));
  });
}
}


/// Adds pattern-matching-related methods to [BookingOutcome].
extension BookingOutcomePatterns on BookingOutcome {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BookingOutcome value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BookingOutcome() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BookingOutcome value)  $default,){
final _that = this;
switch (_that) {
case _BookingOutcome():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BookingOutcome value)?  $default,){
final _that = this;
switch (_that) {
case _BookingOutcome() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( BookingOutcomeKind kind,  Appointment appointment)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BookingOutcome() when $default != null:
return $default(_that.kind,_that.appointment);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( BookingOutcomeKind kind,  Appointment appointment)  $default,) {final _that = this;
switch (_that) {
case _BookingOutcome():
return $default(_that.kind,_that.appointment);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( BookingOutcomeKind kind,  Appointment appointment)?  $default,) {final _that = this;
switch (_that) {
case _BookingOutcome() when $default != null:
return $default(_that.kind,_that.appointment);case _:
  return null;

}
}

}

/// @nodoc


class _BookingOutcome implements BookingOutcome {
  const _BookingOutcome({required this.kind, required this.appointment});
  

@override final  BookingOutcomeKind kind;
@override final  Appointment appointment;

/// Create a copy of BookingOutcome
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BookingOutcomeCopyWith<_BookingOutcome> get copyWith => __$BookingOutcomeCopyWithImpl<_BookingOutcome>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BookingOutcome&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.appointment, appointment) || other.appointment == appointment));
}


@override
int get hashCode {
    return Object.hash(runtimeType,kind,appointment);
}

@override
String toString() {
    return 'BookingOutcome(kind: $kind, appointment: $appointment)';
}


}

/// @nodoc
abstract mixin class _$BookingOutcomeCopyWith<$Res> implements $BookingOutcomeCopyWith<$Res> {
  factory _$BookingOutcomeCopyWith(_BookingOutcome value, $Res Function(_BookingOutcome) _then) = __$BookingOutcomeCopyWithImpl;
@override @useResult
$Res call({
 BookingOutcomeKind kind, Appointment appointment
});


@override $AppointmentCopyWith<$Res> get appointment;

}
/// @nodoc
class __$BookingOutcomeCopyWithImpl<$Res>
    implements _$BookingOutcomeCopyWith<$Res> {
  __$BookingOutcomeCopyWithImpl(this._self, this._then);

  final _BookingOutcome _self;
  final $Res Function(_BookingOutcome) _then;

/// Create a copy of BookingOutcome
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? kind = null,Object? appointment = null,}) {
  return _then(_BookingOutcome(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as BookingOutcomeKind,appointment: null == appointment ? _self.appointment : appointment // ignore: cast_nullable_to_non_nullable
as Appointment,
  ));
}

/// Create a copy of BookingOutcome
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
mixin _$WaitlistRequest {

 BookingDraft get draft;/// The days she can come, each at its first instant in the time zone of
/// the place.
 List<ZonedDateTime> get days; List<DayPart> get periods;
/// Create a copy of WaitlistRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WaitlistRequestCopyWith<WaitlistRequest> get copyWith => _$WaitlistRequestCopyWithImpl<WaitlistRequest>(this as WaitlistRequest, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as WaitlistRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WaitlistRequest&&(identical(other.draft, _this.draft) || other.draft == _this.draft)&&const DeepCollectionEquality().equals(other.days, _this.days)&&const DeepCollectionEquality().equals(other.periods, _this.periods));
}


@override
int get hashCode {
  final _this = this as WaitlistRequest;
  return Object.hash(runtimeType,_this.draft,const DeepCollectionEquality().hash(_this.days),const DeepCollectionEquality().hash(_this.periods));
}

@override
String toString() {
  final _this = this as WaitlistRequest;
  return 'WaitlistRequest(draft: ${_this.draft}, days: ${_this.days}, periods: ${_this.periods})';
}


}

/// @nodoc
abstract mixin class $WaitlistRequestCopyWith<$Res>  {
  factory $WaitlistRequestCopyWith(WaitlistRequest value, $Res Function(WaitlistRequest) _then) = _$WaitlistRequestCopyWithImpl;
@useResult
$Res call({
 BookingDraft draft, List<ZonedDateTime> days, List<DayPart> periods
});


$BookingDraftCopyWith<$Res> get draft;

}
/// @nodoc
class _$WaitlistRequestCopyWithImpl<$Res>
    implements $WaitlistRequestCopyWith<$Res> {
  _$WaitlistRequestCopyWithImpl(this._self, this._then);

  final WaitlistRequest _self;
  final $Res Function(WaitlistRequest) _then;

/// Create a copy of WaitlistRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? draft = null,Object? days = null,Object? periods = null,}) {
  return _then(WaitlistRequest(
draft: null == draft ? _self.draft : draft // ignore: cast_nullable_to_non_nullable
as BookingDraft,days: null == days ? _self.days : days // ignore: cast_nullable_to_non_nullable
as List<ZonedDateTime>,periods: null == periods ? _self.periods : periods // ignore: cast_nullable_to_non_nullable
as List<DayPart>,
  ));
}
/// Create a copy of WaitlistRequest
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BookingDraftCopyWith<$Res> get draft {
  
  return $BookingDraftCopyWith<$Res>(_self.draft, (value) {
    return _then(_self.copyWith(draft: value));
  });
}
}


/// Adds pattern-matching-related methods to [WaitlistRequest].
extension WaitlistRequestPatterns on WaitlistRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WaitlistRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WaitlistRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WaitlistRequest value)  $default,){
final _that = this;
switch (_that) {
case _WaitlistRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WaitlistRequest value)?  $default,){
final _that = this;
switch (_that) {
case _WaitlistRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( BookingDraft draft,  List<ZonedDateTime> days,  List<DayPart> periods)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WaitlistRequest() when $default != null:
return $default(_that.draft,_that.days,_that.periods);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( BookingDraft draft,  List<ZonedDateTime> days,  List<DayPart> periods)  $default,) {final _that = this;
switch (_that) {
case _WaitlistRequest():
return $default(_that.draft,_that.days,_that.periods);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( BookingDraft draft,  List<ZonedDateTime> days,  List<DayPart> periods)?  $default,) {final _that = this;
switch (_that) {
case _WaitlistRequest() when $default != null:
return $default(_that.draft,_that.days,_that.periods);case _:
  return null;

}
}

}

/// @nodoc


class _WaitlistRequest implements WaitlistRequest {
  const _WaitlistRequest({required this.draft, required  List<ZonedDateTime> days, required  List<DayPart> periods}): _days = days,_periods = periods;
  

@override final  BookingDraft draft;
/// The days she can come, each at its first instant in the time zone of
/// the place.
 final  List<ZonedDateTime> _days;
/// The days she can come, each at its first instant in the time zone of
/// the place.
@override List<ZonedDateTime> get days {
  if (_days is EqualUnmodifiableListView) return _days;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_days);
}

 final  List<DayPart> _periods;
@override List<DayPart> get periods {
  if (_periods is EqualUnmodifiableListView) return _periods;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_periods);
}


/// Create a copy of WaitlistRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WaitlistRequestCopyWith<_WaitlistRequest> get copyWith => __$WaitlistRequestCopyWithImpl<_WaitlistRequest>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WaitlistRequest&&(identical(other.draft, draft) || other.draft == draft)&&const DeepCollectionEquality().equals(other.days, _days)&&const DeepCollectionEquality().equals(other.periods, _periods));
}


@override
int get hashCode {
    return Object.hash(runtimeType,draft,const DeepCollectionEquality().hash(_days),const DeepCollectionEquality().hash(_periods));
}

@override
String toString() {
    return 'WaitlistRequest(draft: $draft, days: $days, periods: $periods)';
}


}

/// @nodoc
abstract mixin class _$WaitlistRequestCopyWith<$Res> implements $WaitlistRequestCopyWith<$Res> {
  factory _$WaitlistRequestCopyWith(_WaitlistRequest value, $Res Function(_WaitlistRequest) _then) = __$WaitlistRequestCopyWithImpl;
@override @useResult
$Res call({
 BookingDraft draft, List<ZonedDateTime> days, List<DayPart> periods
});


@override $BookingDraftCopyWith<$Res> get draft;

}
/// @nodoc
class __$WaitlistRequestCopyWithImpl<$Res>
    implements _$WaitlistRequestCopyWith<$Res> {
  __$WaitlistRequestCopyWithImpl(this._self, this._then);

  final _WaitlistRequest _self;
  final $Res Function(_WaitlistRequest) _then;

/// Create a copy of WaitlistRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? draft = null,Object? days = null,Object? periods = null,}) {
  return _then(_WaitlistRequest(
draft: null == draft ? _self.draft : draft // ignore: cast_nullable_to_non_nullable
as BookingDraft,days: null == days ? _self._days : days // ignore: cast_nullable_to_non_nullable
as List<ZonedDateTime>,periods: null == periods ? _self._periods : periods // ignore: cast_nullable_to_non_nullable
as List<DayPart>,
  ));
}

/// Create a copy of WaitlistRequest
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BookingDraftCopyWith<$Res> get draft {
  
  return $BookingDraftCopyWith<$Res>(_self.draft, (value) {
    return _then(_self.copyWith(draft: value));
  });
}
}

// dart format on
