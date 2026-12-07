// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'push_message.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PushMessage {

/// The notice of the list of the app (`notifications.id`).
 String get notificationId; PushKind get kind;/// The device of the account it was sent to (research R5).
 String get deviceId; String get establishmentName;/// The zone of the place, where the day and the time are read.
 String get timezone;/// When the notification stops being useful: the start of the
/// appointment, or the end of the day of the open time (FR-004).
 DateTime get expiresAt;/// When the appointment starts (reminder and cancellation).
 DateTime? get startsAt; String? get appointmentId;/// The reminder asks "Você vem?" while the presence is not confirmed.
 bool get askAttendance;/// The day of the open time, in the zone of the place (waitlist).
 ({int day, int month, int year,})? get localDate;/// The part of the day of the open time, as the server wrote it ("de
/// manhã").
 String? get periodLabel;/// The request of a salon to join her history (spec 008).
 String? get mergeRequestId;
/// Create a copy of PushMessage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PushMessageCopyWith<PushMessage> get copyWith => _$PushMessageCopyWithImpl<PushMessage>(this as PushMessage, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PushMessage;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PushMessage&&(identical(other.notificationId, _this.notificationId) || other.notificationId == _this.notificationId)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.deviceId, _this.deviceId) || other.deviceId == _this.deviceId)&&(identical(other.establishmentName, _this.establishmentName) || other.establishmentName == _this.establishmentName)&&(identical(other.timezone, _this.timezone) || other.timezone == _this.timezone)&&(identical(other.expiresAt, _this.expiresAt) || other.expiresAt == _this.expiresAt)&&(identical(other.startsAt, _this.startsAt) || other.startsAt == _this.startsAt)&&(identical(other.appointmentId, _this.appointmentId) || other.appointmentId == _this.appointmentId)&&(identical(other.askAttendance, _this.askAttendance) || other.askAttendance == _this.askAttendance)&&(identical(other.localDate, _this.localDate) || other.localDate == _this.localDate)&&(identical(other.periodLabel, _this.periodLabel) || other.periodLabel == _this.periodLabel)&&(identical(other.mergeRequestId, _this.mergeRequestId) || other.mergeRequestId == _this.mergeRequestId));
}


@override
int get hashCode {
  final _this = this as PushMessage;
  return Object.hash(runtimeType,_this.notificationId,_this.kind,_this.deviceId,_this.establishmentName,_this.timezone,_this.expiresAt,_this.startsAt,_this.appointmentId,_this.askAttendance,_this.localDate,_this.periodLabel,_this.mergeRequestId);
}

@override
String toString() {
  final _this = this as PushMessage;
  return 'PushMessage(notificationId: ${_this.notificationId}, kind: ${_this.kind}, deviceId: ${_this.deviceId}, establishmentName: ${_this.establishmentName}, timezone: ${_this.timezone}, expiresAt: ${_this.expiresAt}, startsAt: ${_this.startsAt}, appointmentId: ${_this.appointmentId}, askAttendance: ${_this.askAttendance}, localDate: ${_this.localDate}, periodLabel: ${_this.periodLabel}, mergeRequestId: ${_this.mergeRequestId})';
}


}

/// @nodoc
abstract mixin class $PushMessageCopyWith<$Res>  {
  factory $PushMessageCopyWith(PushMessage value, $Res Function(PushMessage) _then) = _$PushMessageCopyWithImpl;
@useResult
$Res call({
 String notificationId, PushKind kind, String deviceId, String establishmentName, String timezone, DateTime expiresAt, DateTime? startsAt, String? appointmentId, bool askAttendance, ({int day, int month, int year,})? localDate, String? periodLabel, String? mergeRequestId
});




}
/// @nodoc
class _$PushMessageCopyWithImpl<$Res>
    implements $PushMessageCopyWith<$Res> {
  _$PushMessageCopyWithImpl(this._self, this._then);

  final PushMessage _self;
  final $Res Function(PushMessage) _then;

/// Create a copy of PushMessage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? notificationId = null,Object? kind = null,Object? deviceId = null,Object? establishmentName = null,Object? timezone = null,Object? expiresAt = null,Object? startsAt = freezed,Object? appointmentId = freezed,Object? askAttendance = null,Object? localDate = freezed,Object? periodLabel = freezed,Object? mergeRequestId = freezed,}) {
  return _then(PushMessage(
notificationId: null == notificationId ? _self.notificationId : notificationId // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as PushKind,deviceId: null == deviceId ? _self.deviceId : deviceId // ignore: cast_nullable_to_non_nullable
as String,establishmentName: null == establishmentName ? _self.establishmentName : establishmentName // ignore: cast_nullable_to_non_nullable
as String,timezone: null == timezone ? _self.timezone : timezone // ignore: cast_nullable_to_non_nullable
as String,expiresAt: null == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime,startsAt: freezed == startsAt ? _self.startsAt : startsAt // ignore: cast_nullable_to_non_nullable
as DateTime?,appointmentId: freezed == appointmentId ? _self.appointmentId : appointmentId // ignore: cast_nullable_to_non_nullable
as String?,askAttendance: null == askAttendance ? _self.askAttendance : askAttendance // ignore: cast_nullable_to_non_nullable
as bool,localDate: freezed == localDate ? _self.localDate : localDate // ignore: cast_nullable_to_non_nullable
as ({int day, int month, int year,})?,periodLabel: freezed == periodLabel ? _self.periodLabel : periodLabel // ignore: cast_nullable_to_non_nullable
as String?,mergeRequestId: freezed == mergeRequestId ? _self.mergeRequestId : mergeRequestId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [PushMessage].
extension PushMessagePatterns on PushMessage {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PushMessage value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PushMessage() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PushMessage value)  $default,){
final _that = this;
switch (_that) {
case _PushMessage():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PushMessage value)?  $default,){
final _that = this;
switch (_that) {
case _PushMessage() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String notificationId,  PushKind kind,  String deviceId,  String establishmentName,  String timezone,  DateTime expiresAt,  DateTime? startsAt,  String? appointmentId,  bool askAttendance,  ({int day, int month, int year,})? localDate,  String? periodLabel,  String? mergeRequestId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PushMessage() when $default != null:
return $default(_that.notificationId,_that.kind,_that.deviceId,_that.establishmentName,_that.timezone,_that.expiresAt,_that.startsAt,_that.appointmentId,_that.askAttendance,_that.localDate,_that.periodLabel,_that.mergeRequestId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String notificationId,  PushKind kind,  String deviceId,  String establishmentName,  String timezone,  DateTime expiresAt,  DateTime? startsAt,  String? appointmentId,  bool askAttendance,  ({int day, int month, int year,})? localDate,  String? periodLabel,  String? mergeRequestId)  $default,) {final _that = this;
switch (_that) {
case _PushMessage():
return $default(_that.notificationId,_that.kind,_that.deviceId,_that.establishmentName,_that.timezone,_that.expiresAt,_that.startsAt,_that.appointmentId,_that.askAttendance,_that.localDate,_that.periodLabel,_that.mergeRequestId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String notificationId,  PushKind kind,  String deviceId,  String establishmentName,  String timezone,  DateTime expiresAt,  DateTime? startsAt,  String? appointmentId,  bool askAttendance,  ({int day, int month, int year,})? localDate,  String? periodLabel,  String? mergeRequestId)?  $default,) {final _that = this;
switch (_that) {
case _PushMessage() when $default != null:
return $default(_that.notificationId,_that.kind,_that.deviceId,_that.establishmentName,_that.timezone,_that.expiresAt,_that.startsAt,_that.appointmentId,_that.askAttendance,_that.localDate,_that.periodLabel,_that.mergeRequestId);case _:
  return null;

}
}

}

/// @nodoc


class _PushMessage implements PushMessage {
  const _PushMessage({required this.notificationId, required this.kind, required this.deviceId, required this.establishmentName, required this.timezone, required this.expiresAt, this.startsAt, this.appointmentId, this.askAttendance = false, this.localDate, this.periodLabel, this.mergeRequestId});
  

/// The notice of the list of the app (`notifications.id`).
@override final  String notificationId;
@override final  PushKind kind;
/// The device of the account it was sent to (research R5).
@override final  String deviceId;
@override final  String establishmentName;
/// The zone of the place, where the day and the time are read.
@override final  String timezone;
/// When the notification stops being useful: the start of the
/// appointment, or the end of the day of the open time (FR-004).
@override final  DateTime expiresAt;
/// When the appointment starts (reminder and cancellation).
@override final  DateTime? startsAt;
@override final  String? appointmentId;
/// The reminder asks "Você vem?" while the presence is not confirmed.
@override@JsonKey() final  bool askAttendance;
/// The day of the open time, in the zone of the place (waitlist).
@override final  ({int day, int month, int year,})? localDate;
/// The part of the day of the open time, as the server wrote it ("de
/// manhã").
@override final  String? periodLabel;
/// The request of a salon to join her history (spec 008).
@override final  String? mergeRequestId;

/// Create a copy of PushMessage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PushMessageCopyWith<_PushMessage> get copyWith => __$PushMessageCopyWithImpl<_PushMessage>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PushMessage&&(identical(other.notificationId, notificationId) || other.notificationId == notificationId)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.deviceId, deviceId) || other.deviceId == deviceId)&&(identical(other.establishmentName, establishmentName) || other.establishmentName == establishmentName)&&(identical(other.timezone, timezone) || other.timezone == timezone)&&(identical(other.expiresAt, expiresAt) || other.expiresAt == expiresAt)&&(identical(other.startsAt, startsAt) || other.startsAt == startsAt)&&(identical(other.appointmentId, appointmentId) || other.appointmentId == appointmentId)&&(identical(other.askAttendance, askAttendance) || other.askAttendance == askAttendance)&&(identical(other.localDate, localDate) || other.localDate == localDate)&&(identical(other.periodLabel, periodLabel) || other.periodLabel == periodLabel)&&(identical(other.mergeRequestId, mergeRequestId) || other.mergeRequestId == mergeRequestId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,notificationId,kind,deviceId,establishmentName,timezone,expiresAt,startsAt,appointmentId,askAttendance,localDate,periodLabel,mergeRequestId);
}

@override
String toString() {
    return 'PushMessage(notificationId: $notificationId, kind: $kind, deviceId: $deviceId, establishmentName: $establishmentName, timezone: $timezone, expiresAt: $expiresAt, startsAt: $startsAt, appointmentId: $appointmentId, askAttendance: $askAttendance, localDate: $localDate, periodLabel: $periodLabel, mergeRequestId: $mergeRequestId)';
}


}

/// @nodoc
abstract mixin class _$PushMessageCopyWith<$Res> implements $PushMessageCopyWith<$Res> {
  factory _$PushMessageCopyWith(_PushMessage value, $Res Function(_PushMessage) _then) = __$PushMessageCopyWithImpl;
@override @useResult
$Res call({
 String notificationId, PushKind kind, String deviceId, String establishmentName, String timezone, DateTime expiresAt, DateTime? startsAt, String? appointmentId, bool askAttendance, ({int day, int month, int year,})? localDate, String? periodLabel, String? mergeRequestId
});




}
/// @nodoc
class __$PushMessageCopyWithImpl<$Res>
    implements _$PushMessageCopyWith<$Res> {
  __$PushMessageCopyWithImpl(this._self, this._then);

  final _PushMessage _self;
  final $Res Function(_PushMessage) _then;

/// Create a copy of PushMessage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? notificationId = null,Object? kind = null,Object? deviceId = null,Object? establishmentName = null,Object? timezone = null,Object? expiresAt = null,Object? startsAt = freezed,Object? appointmentId = freezed,Object? askAttendance = null,Object? localDate = freezed,Object? periodLabel = freezed,Object? mergeRequestId = freezed,}) {
  return _then(_PushMessage(
notificationId: null == notificationId ? _self.notificationId : notificationId // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as PushKind,deviceId: null == deviceId ? _self.deviceId : deviceId // ignore: cast_nullable_to_non_nullable
as String,establishmentName: null == establishmentName ? _self.establishmentName : establishmentName // ignore: cast_nullable_to_non_nullable
as String,timezone: null == timezone ? _self.timezone : timezone // ignore: cast_nullable_to_non_nullable
as String,expiresAt: null == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime,startsAt: freezed == startsAt ? _self.startsAt : startsAt // ignore: cast_nullable_to_non_nullable
as DateTime?,appointmentId: freezed == appointmentId ? _self.appointmentId : appointmentId // ignore: cast_nullable_to_non_nullable
as String?,askAttendance: null == askAttendance ? _self.askAttendance : askAttendance // ignore: cast_nullable_to_non_nullable
as bool,localDate: freezed == localDate ? _self.localDate : localDate // ignore: cast_nullable_to_non_nullable
as ({int day, int month, int year,})?,periodLabel: freezed == periodLabel ? _self.periodLabel : periodLabel // ignore: cast_nullable_to_non_nullable
as String?,mergeRequestId: freezed == mergeRequestId ? _self.mergeRequestId : mergeRequestId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
