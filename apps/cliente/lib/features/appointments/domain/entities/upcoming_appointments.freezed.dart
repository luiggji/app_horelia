// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'upcoming_appointments.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$UpcomingAppointments {

 List<Appointment> get appointments; List<WaitlistItem> get waitlist;
/// Create a copy of UpcomingAppointments
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UpcomingAppointmentsCopyWith<UpcomingAppointments> get copyWith => _$UpcomingAppointmentsCopyWithImpl<UpcomingAppointments>(this as UpcomingAppointments, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as UpcomingAppointments;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UpcomingAppointments&&const DeepCollectionEquality().equals(other.appointments, _this.appointments)&&const DeepCollectionEquality().equals(other.waitlist, _this.waitlist));
}


@override
int get hashCode {
  final _this = this as UpcomingAppointments;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.appointments),const DeepCollectionEquality().hash(_this.waitlist));
}

@override
String toString() {
  final _this = this as UpcomingAppointments;
  return 'UpcomingAppointments(appointments: ${_this.appointments}, waitlist: ${_this.waitlist})';
}


}

/// @nodoc
abstract mixin class $UpcomingAppointmentsCopyWith<$Res>  {
  factory $UpcomingAppointmentsCopyWith(UpcomingAppointments value, $Res Function(UpcomingAppointments) _then) = _$UpcomingAppointmentsCopyWithImpl;
@useResult
$Res call({
 List<Appointment> appointments, List<WaitlistItem> waitlist
});




}
/// @nodoc
class _$UpcomingAppointmentsCopyWithImpl<$Res>
    implements $UpcomingAppointmentsCopyWith<$Res> {
  _$UpcomingAppointmentsCopyWithImpl(this._self, this._then);

  final UpcomingAppointments _self;
  final $Res Function(UpcomingAppointments) _then;

/// Create a copy of UpcomingAppointments
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? appointments = null,Object? waitlist = null,}) {
  return _then(UpcomingAppointments(
appointments: null == appointments ? _self.appointments : appointments // ignore: cast_nullable_to_non_nullable
as List<Appointment>,waitlist: null == waitlist ? _self.waitlist : waitlist // ignore: cast_nullable_to_non_nullable
as List<WaitlistItem>,
  ));
}

}


/// Adds pattern-matching-related methods to [UpcomingAppointments].
extension UpcomingAppointmentsPatterns on UpcomingAppointments {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UpcomingAppointments value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UpcomingAppointments() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UpcomingAppointments value)  $default,){
final _that = this;
switch (_that) {
case _UpcomingAppointments():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UpcomingAppointments value)?  $default,){
final _that = this;
switch (_that) {
case _UpcomingAppointments() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<Appointment> appointments,  List<WaitlistItem> waitlist)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UpcomingAppointments() when $default != null:
return $default(_that.appointments,_that.waitlist);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<Appointment> appointments,  List<WaitlistItem> waitlist)  $default,) {final _that = this;
switch (_that) {
case _UpcomingAppointments():
return $default(_that.appointments,_that.waitlist);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<Appointment> appointments,  List<WaitlistItem> waitlist)?  $default,) {final _that = this;
switch (_that) {
case _UpcomingAppointments() when $default != null:
return $default(_that.appointments,_that.waitlist);case _:
  return null;

}
}

}

/// @nodoc


class _UpcomingAppointments extends UpcomingAppointments {
  const _UpcomingAppointments({ List<Appointment> appointments = const <Appointment>[],  List<WaitlistItem> waitlist = const <WaitlistItem>[]}): _appointments = appointments,_waitlist = waitlist,super._();
  

 final  List<Appointment> _appointments;
@override@JsonKey() List<Appointment> get appointments {
  if (_appointments is EqualUnmodifiableListView) return _appointments;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_appointments);
}

 final  List<WaitlistItem> _waitlist;
@override@JsonKey() List<WaitlistItem> get waitlist {
  if (_waitlist is EqualUnmodifiableListView) return _waitlist;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_waitlist);
}


/// Create a copy of UpcomingAppointments
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UpcomingAppointmentsCopyWith<_UpcomingAppointments> get copyWith => __$UpcomingAppointmentsCopyWithImpl<_UpcomingAppointments>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _UpcomingAppointments&&const DeepCollectionEquality().equals(other.appointments, _appointments)&&const DeepCollectionEquality().equals(other.waitlist, _waitlist));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_appointments),const DeepCollectionEquality().hash(_waitlist));
}

@override
String toString() {
    return 'UpcomingAppointments(appointments: $appointments, waitlist: $waitlist)';
}


}

/// @nodoc
abstract mixin class _$UpcomingAppointmentsCopyWith<$Res> implements $UpcomingAppointmentsCopyWith<$Res> {
  factory _$UpcomingAppointmentsCopyWith(_UpcomingAppointments value, $Res Function(_UpcomingAppointments) _then) = __$UpcomingAppointmentsCopyWithImpl;
@override @useResult
$Res call({
 List<Appointment> appointments, List<WaitlistItem> waitlist
});




}
/// @nodoc
class __$UpcomingAppointmentsCopyWithImpl<$Res>
    implements _$UpcomingAppointmentsCopyWith<$Res> {
  __$UpcomingAppointmentsCopyWithImpl(this._self, this._then);

  final _UpcomingAppointments _self;
  final $Res Function(_UpcomingAppointments) _then;

/// Create a copy of UpcomingAppointments
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? appointments = null,Object? waitlist = null,}) {
  return _then(_UpcomingAppointments(
appointments: null == appointments ? _self._appointments : appointments // ignore: cast_nullable_to_non_nullable
as List<Appointment>,waitlist: null == waitlist ? _self._waitlist : waitlist // ignore: cast_nullable_to_non_nullable
as List<WaitlistItem>,
  ));
}


}

// dart format on
