// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'push_message_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PushMessageDto {

 String? get version; String? get notificationId; String? get kind; String? get deviceId; String? get establishmentName; String? get timezone; String? get startsAt; String? get appointmentId; String? get askAttendance; String? get localDate; String? get periodLabel; String? get expiresAt; String? get mergeRequestId;
/// Create a copy of PushMessageDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PushMessageDtoCopyWith<PushMessageDto> get copyWith => _$PushMessageDtoCopyWithImpl<PushMessageDto>(this as PushMessageDto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PushMessageDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PushMessageDto&&(identical(other.version, _this.version) || other.version == _this.version)&&(identical(other.notificationId, _this.notificationId) || other.notificationId == _this.notificationId)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.deviceId, _this.deviceId) || other.deviceId == _this.deviceId)&&(identical(other.establishmentName, _this.establishmentName) || other.establishmentName == _this.establishmentName)&&(identical(other.timezone, _this.timezone) || other.timezone == _this.timezone)&&(identical(other.startsAt, _this.startsAt) || other.startsAt == _this.startsAt)&&(identical(other.appointmentId, _this.appointmentId) || other.appointmentId == _this.appointmentId)&&(identical(other.askAttendance, _this.askAttendance) || other.askAttendance == _this.askAttendance)&&(identical(other.localDate, _this.localDate) || other.localDate == _this.localDate)&&(identical(other.periodLabel, _this.periodLabel) || other.periodLabel == _this.periodLabel)&&(identical(other.expiresAt, _this.expiresAt) || other.expiresAt == _this.expiresAt)&&(identical(other.mergeRequestId, _this.mergeRequestId) || other.mergeRequestId == _this.mergeRequestId));
}


@override
int get hashCode {
  final _this = this as PushMessageDto;
  return Object.hash(runtimeType,_this.version,_this.notificationId,_this.kind,_this.deviceId,_this.establishmentName,_this.timezone,_this.startsAt,_this.appointmentId,_this.askAttendance,_this.localDate,_this.periodLabel,_this.expiresAt,_this.mergeRequestId);
}

@override
String toString() {
  final _this = this as PushMessageDto;
  return 'PushMessageDto(version: ${_this.version}, notificationId: ${_this.notificationId}, kind: ${_this.kind}, deviceId: ${_this.deviceId}, establishmentName: ${_this.establishmentName}, timezone: ${_this.timezone}, startsAt: ${_this.startsAt}, appointmentId: ${_this.appointmentId}, askAttendance: ${_this.askAttendance}, localDate: ${_this.localDate}, periodLabel: ${_this.periodLabel}, expiresAt: ${_this.expiresAt}, mergeRequestId: ${_this.mergeRequestId})';
}


}

/// @nodoc
abstract mixin class $PushMessageDtoCopyWith<$Res>  {
  factory $PushMessageDtoCopyWith(PushMessageDto value, $Res Function(PushMessageDto) _then) = _$PushMessageDtoCopyWithImpl;
@useResult
$Res call({
 String? version, String? notificationId, String? kind, String? deviceId, String? establishmentName, String? timezone, String? startsAt, String? appointmentId, String? askAttendance, String? localDate, String? periodLabel, String? expiresAt, String? mergeRequestId
});




}
/// @nodoc
class _$PushMessageDtoCopyWithImpl<$Res>
    implements $PushMessageDtoCopyWith<$Res> {
  _$PushMessageDtoCopyWithImpl(this._self, this._then);

  final PushMessageDto _self;
  final $Res Function(PushMessageDto) _then;

/// Create a copy of PushMessageDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? version = freezed,Object? notificationId = freezed,Object? kind = freezed,Object? deviceId = freezed,Object? establishmentName = freezed,Object? timezone = freezed,Object? startsAt = freezed,Object? appointmentId = freezed,Object? askAttendance = freezed,Object? localDate = freezed,Object? periodLabel = freezed,Object? expiresAt = freezed,Object? mergeRequestId = freezed,}) {
  return _then(PushMessageDto(
version: freezed == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String?,notificationId: freezed == notificationId ? _self.notificationId : notificationId // ignore: cast_nullable_to_non_nullable
as String?,kind: freezed == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as String?,deviceId: freezed == deviceId ? _self.deviceId : deviceId // ignore: cast_nullable_to_non_nullable
as String?,establishmentName: freezed == establishmentName ? _self.establishmentName : establishmentName // ignore: cast_nullable_to_non_nullable
as String?,timezone: freezed == timezone ? _self.timezone : timezone // ignore: cast_nullable_to_non_nullable
as String?,startsAt: freezed == startsAt ? _self.startsAt : startsAt // ignore: cast_nullable_to_non_nullable
as String?,appointmentId: freezed == appointmentId ? _self.appointmentId : appointmentId // ignore: cast_nullable_to_non_nullable
as String?,askAttendance: freezed == askAttendance ? _self.askAttendance : askAttendance // ignore: cast_nullable_to_non_nullable
as String?,localDate: freezed == localDate ? _self.localDate : localDate // ignore: cast_nullable_to_non_nullable
as String?,periodLabel: freezed == periodLabel ? _self.periodLabel : periodLabel // ignore: cast_nullable_to_non_nullable
as String?,expiresAt: freezed == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as String?,mergeRequestId: freezed == mergeRequestId ? _self.mergeRequestId : mergeRequestId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [PushMessageDto].
extension PushMessageDtoPatterns on PushMessageDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PushMessageDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PushMessageDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PushMessageDto value)  $default,){
final _that = this;
switch (_that) {
case _PushMessageDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PushMessageDto value)?  $default,){
final _that = this;
switch (_that) {
case _PushMessageDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? version,  String? notificationId,  String? kind,  String? deviceId,  String? establishmentName,  String? timezone,  String? startsAt,  String? appointmentId,  String? askAttendance,  String? localDate,  String? periodLabel,  String? expiresAt,  String? mergeRequestId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PushMessageDto() when $default != null:
return $default(_that.version,_that.notificationId,_that.kind,_that.deviceId,_that.establishmentName,_that.timezone,_that.startsAt,_that.appointmentId,_that.askAttendance,_that.localDate,_that.periodLabel,_that.expiresAt,_that.mergeRequestId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? version,  String? notificationId,  String? kind,  String? deviceId,  String? establishmentName,  String? timezone,  String? startsAt,  String? appointmentId,  String? askAttendance,  String? localDate,  String? periodLabel,  String? expiresAt,  String? mergeRequestId)  $default,) {final _that = this;
switch (_that) {
case _PushMessageDto():
return $default(_that.version,_that.notificationId,_that.kind,_that.deviceId,_that.establishmentName,_that.timezone,_that.startsAt,_that.appointmentId,_that.askAttendance,_that.localDate,_that.periodLabel,_that.expiresAt,_that.mergeRequestId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? version,  String? notificationId,  String? kind,  String? deviceId,  String? establishmentName,  String? timezone,  String? startsAt,  String? appointmentId,  String? askAttendance,  String? localDate,  String? periodLabel,  String? expiresAt,  String? mergeRequestId)?  $default,) {final _that = this;
switch (_that) {
case _PushMessageDto() when $default != null:
return $default(_that.version,_that.notificationId,_that.kind,_that.deviceId,_that.establishmentName,_that.timezone,_that.startsAt,_that.appointmentId,_that.askAttendance,_that.localDate,_that.periodLabel,_that.expiresAt,_that.mergeRequestId);case _:
  return null;

}
}

}

/// @nodoc


class _PushMessageDto implements PushMessageDto {
  const _PushMessageDto({this.version, this.notificationId, this.kind, this.deviceId, this.establishmentName, this.timezone, this.startsAt, this.appointmentId, this.askAttendance, this.localDate, this.periodLabel, this.expiresAt, this.mergeRequestId});
  

@override final  String? version;
@override final  String? notificationId;
@override final  String? kind;
@override final  String? deviceId;
@override final  String? establishmentName;
@override final  String? timezone;
@override final  String? startsAt;
@override final  String? appointmentId;
@override final  String? askAttendance;
@override final  String? localDate;
@override final  String? periodLabel;
@override final  String? expiresAt;
@override final  String? mergeRequestId;

/// Create a copy of PushMessageDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PushMessageDtoCopyWith<_PushMessageDto> get copyWith => __$PushMessageDtoCopyWithImpl<_PushMessageDto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PushMessageDto&&(identical(other.version, version) || other.version == version)&&(identical(other.notificationId, notificationId) || other.notificationId == notificationId)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.deviceId, deviceId) || other.deviceId == deviceId)&&(identical(other.establishmentName, establishmentName) || other.establishmentName == establishmentName)&&(identical(other.timezone, timezone) || other.timezone == timezone)&&(identical(other.startsAt, startsAt) || other.startsAt == startsAt)&&(identical(other.appointmentId, appointmentId) || other.appointmentId == appointmentId)&&(identical(other.askAttendance, askAttendance) || other.askAttendance == askAttendance)&&(identical(other.localDate, localDate) || other.localDate == localDate)&&(identical(other.periodLabel, periodLabel) || other.periodLabel == periodLabel)&&(identical(other.expiresAt, expiresAt) || other.expiresAt == expiresAt)&&(identical(other.mergeRequestId, mergeRequestId) || other.mergeRequestId == mergeRequestId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,version,notificationId,kind,deviceId,establishmentName,timezone,startsAt,appointmentId,askAttendance,localDate,periodLabel,expiresAt,mergeRequestId);
}

@override
String toString() {
    return 'PushMessageDto(version: $version, notificationId: $notificationId, kind: $kind, deviceId: $deviceId, establishmentName: $establishmentName, timezone: $timezone, startsAt: $startsAt, appointmentId: $appointmentId, askAttendance: $askAttendance, localDate: $localDate, periodLabel: $periodLabel, expiresAt: $expiresAt, mergeRequestId: $mergeRequestId)';
}


}

/// @nodoc
abstract mixin class _$PushMessageDtoCopyWith<$Res> implements $PushMessageDtoCopyWith<$Res> {
  factory _$PushMessageDtoCopyWith(_PushMessageDto value, $Res Function(_PushMessageDto) _then) = __$PushMessageDtoCopyWithImpl;
@override @useResult
$Res call({
 String? version, String? notificationId, String? kind, String? deviceId, String? establishmentName, String? timezone, String? startsAt, String? appointmentId, String? askAttendance, String? localDate, String? periodLabel, String? expiresAt, String? mergeRequestId
});




}
/// @nodoc
class __$PushMessageDtoCopyWithImpl<$Res>
    implements _$PushMessageDtoCopyWith<$Res> {
  __$PushMessageDtoCopyWithImpl(this._self, this._then);

  final _PushMessageDto _self;
  final $Res Function(_PushMessageDto) _then;

/// Create a copy of PushMessageDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? version = freezed,Object? notificationId = freezed,Object? kind = freezed,Object? deviceId = freezed,Object? establishmentName = freezed,Object? timezone = freezed,Object? startsAt = freezed,Object? appointmentId = freezed,Object? askAttendance = freezed,Object? localDate = freezed,Object? periodLabel = freezed,Object? expiresAt = freezed,Object? mergeRequestId = freezed,}) {
  return _then(_PushMessageDto(
version: freezed == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String?,notificationId: freezed == notificationId ? _self.notificationId : notificationId // ignore: cast_nullable_to_non_nullable
as String?,kind: freezed == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as String?,deviceId: freezed == deviceId ? _self.deviceId : deviceId // ignore: cast_nullable_to_non_nullable
as String?,establishmentName: freezed == establishmentName ? _self.establishmentName : establishmentName // ignore: cast_nullable_to_non_nullable
as String?,timezone: freezed == timezone ? _self.timezone : timezone // ignore: cast_nullable_to_non_nullable
as String?,startsAt: freezed == startsAt ? _self.startsAt : startsAt // ignore: cast_nullable_to_non_nullable
as String?,appointmentId: freezed == appointmentId ? _self.appointmentId : appointmentId // ignore: cast_nullable_to_non_nullable
as String?,askAttendance: freezed == askAttendance ? _self.askAttendance : askAttendance // ignore: cast_nullable_to_non_nullable
as String?,localDate: freezed == localDate ? _self.localDate : localDate // ignore: cast_nullable_to_non_nullable
as String?,periodLabel: freezed == periodLabel ? _self.periodLabel : periodLabel // ignore: cast_nullable_to_non_nullable
as String?,expiresAt: freezed == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as String?,mergeRequestId: freezed == mergeRequestId ? _self.mergeRequestId : mergeRequestId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
