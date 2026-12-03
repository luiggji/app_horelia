// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'change_preview_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$HourRangeDto {

 int? get weekday; String? get startsAt; String? get endsAt;
/// Create a copy of HourRangeDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HourRangeDtoCopyWith<HourRangeDto> get copyWith => _$HourRangeDtoCopyWithImpl<HourRangeDto>(this as HourRangeDto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as HourRangeDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HourRangeDto&&(identical(other.weekday, _this.weekday) || other.weekday == _this.weekday)&&(identical(other.startsAt, _this.startsAt) || other.startsAt == _this.startsAt)&&(identical(other.endsAt, _this.endsAt) || other.endsAt == _this.endsAt));
}


@override
int get hashCode {
  final _this = this as HourRangeDto;
  return Object.hash(runtimeType,_this.weekday,_this.startsAt,_this.endsAt);
}

@override
String toString() {
  final _this = this as HourRangeDto;
  return 'HourRangeDto(weekday: ${_this.weekday}, startsAt: ${_this.startsAt}, endsAt: ${_this.endsAt})';
}


}

/// @nodoc
abstract mixin class $HourRangeDtoCopyWith<$Res>  {
  factory $HourRangeDtoCopyWith(HourRangeDto value, $Res Function(HourRangeDto) _then) = _$HourRangeDtoCopyWithImpl;
@useResult
$Res call({
 int? weekday, String? startsAt, String? endsAt
});




}
/// @nodoc
class _$HourRangeDtoCopyWithImpl<$Res>
    implements $HourRangeDtoCopyWith<$Res> {
  _$HourRangeDtoCopyWithImpl(this._self, this._then);

  final HourRangeDto _self;
  final $Res Function(HourRangeDto) _then;

/// Create a copy of HourRangeDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? weekday = freezed,Object? startsAt = freezed,Object? endsAt = freezed,}) {
  return _then(HourRangeDto(
weekday: freezed == weekday ? _self.weekday : weekday // ignore: cast_nullable_to_non_nullable
as int?,startsAt: freezed == startsAt ? _self.startsAt : startsAt // ignore: cast_nullable_to_non_nullable
as String?,endsAt: freezed == endsAt ? _self.endsAt : endsAt // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [HourRangeDto].
extension HourRangeDtoPatterns on HourRangeDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HourRangeDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HourRangeDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HourRangeDto value)  $default,){
final _that = this;
switch (_that) {
case _HourRangeDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HourRangeDto value)?  $default,){
final _that = this;
switch (_that) {
case _HourRangeDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? weekday,  String? startsAt,  String? endsAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HourRangeDto() when $default != null:
return $default(_that.weekday,_that.startsAt,_that.endsAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? weekday,  String? startsAt,  String? endsAt)  $default,) {final _that = this;
switch (_that) {
case _HourRangeDto():
return $default(_that.weekday,_that.startsAt,_that.endsAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? weekday,  String? startsAt,  String? endsAt)?  $default,) {final _that = this;
switch (_that) {
case _HourRangeDto() when $default != null:
return $default(_that.weekday,_that.startsAt,_that.endsAt);case _:
  return null;

}
}

}

/// @nodoc


class _HourRangeDto implements HourRangeDto {
  const _HourRangeDto({this.weekday, this.startsAt, this.endsAt});
  

@override final  int? weekday;
@override final  String? startsAt;
@override final  String? endsAt;

/// Create a copy of HourRangeDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HourRangeDtoCopyWith<_HourRangeDto> get copyWith => __$HourRangeDtoCopyWithImpl<_HourRangeDto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _HourRangeDto&&(identical(other.weekday, weekday) || other.weekday == weekday)&&(identical(other.startsAt, startsAt) || other.startsAt == startsAt)&&(identical(other.endsAt, endsAt) || other.endsAt == endsAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,weekday,startsAt,endsAt);
}

@override
String toString() {
    return 'HourRangeDto(weekday: $weekday, startsAt: $startsAt, endsAt: $endsAt)';
}


}

/// @nodoc
abstract mixin class _$HourRangeDtoCopyWith<$Res> implements $HourRangeDtoCopyWith<$Res> {
  factory _$HourRangeDtoCopyWith(_HourRangeDto value, $Res Function(_HourRangeDto) _then) = __$HourRangeDtoCopyWithImpl;
@override @useResult
$Res call({
 int? weekday, String? startsAt, String? endsAt
});




}
/// @nodoc
class __$HourRangeDtoCopyWithImpl<$Res>
    implements _$HourRangeDtoCopyWith<$Res> {
  __$HourRangeDtoCopyWithImpl(this._self, this._then);

  final _HourRangeDto _self;
  final $Res Function(_HourRangeDto) _then;

/// Create a copy of HourRangeDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? weekday = freezed,Object? startsAt = freezed,Object? endsAt = freezed,}) {
  return _then(_HourRangeDto(
weekday: freezed == weekday ? _self.weekday : weekday // ignore: cast_nullable_to_non_nullable
as int?,startsAt: freezed == startsAt ? _self.startsAt : startsAt // ignore: cast_nullable_to_non_nullable
as String?,endsAt: freezed == endsAt ? _self.endsAt : endsAt // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$AffectedAppointmentDto {

 String? get appointmentId; DateTime? get startsAt; DateTime? get endsAt; String? get clientLabel; String? get staffMemberId; String? get staffDisplayName; List<String> get services;
/// Create a copy of AffectedAppointmentDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AffectedAppointmentDtoCopyWith<AffectedAppointmentDto> get copyWith => _$AffectedAppointmentDtoCopyWithImpl<AffectedAppointmentDto>(this as AffectedAppointmentDto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AffectedAppointmentDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AffectedAppointmentDto&&(identical(other.appointmentId, _this.appointmentId) || other.appointmentId == _this.appointmentId)&&(identical(other.startsAt, _this.startsAt) || other.startsAt == _this.startsAt)&&(identical(other.endsAt, _this.endsAt) || other.endsAt == _this.endsAt)&&(identical(other.clientLabel, _this.clientLabel) || other.clientLabel == _this.clientLabel)&&(identical(other.staffMemberId, _this.staffMemberId) || other.staffMemberId == _this.staffMemberId)&&(identical(other.staffDisplayName, _this.staffDisplayName) || other.staffDisplayName == _this.staffDisplayName)&&const DeepCollectionEquality().equals(other.services, _this.services));
}


@override
int get hashCode {
  final _this = this as AffectedAppointmentDto;
  return Object.hash(runtimeType,_this.appointmentId,_this.startsAt,_this.endsAt,_this.clientLabel,_this.staffMemberId,_this.staffDisplayName,const DeepCollectionEquality().hash(_this.services));
}

@override
String toString() {
  final _this = this as AffectedAppointmentDto;
  return 'AffectedAppointmentDto(appointmentId: ${_this.appointmentId}, startsAt: ${_this.startsAt}, endsAt: ${_this.endsAt}, clientLabel: ${_this.clientLabel}, staffMemberId: ${_this.staffMemberId}, staffDisplayName: ${_this.staffDisplayName}, services: ${_this.services})';
}


}

/// @nodoc
abstract mixin class $AffectedAppointmentDtoCopyWith<$Res>  {
  factory $AffectedAppointmentDtoCopyWith(AffectedAppointmentDto value, $Res Function(AffectedAppointmentDto) _then) = _$AffectedAppointmentDtoCopyWithImpl;
@useResult
$Res call({
 String? appointmentId, DateTime? startsAt, DateTime? endsAt, String? clientLabel, String? staffMemberId, String? staffDisplayName, List<String> services
});




}
/// @nodoc
class _$AffectedAppointmentDtoCopyWithImpl<$Res>
    implements $AffectedAppointmentDtoCopyWith<$Res> {
  _$AffectedAppointmentDtoCopyWithImpl(this._self, this._then);

  final AffectedAppointmentDto _self;
  final $Res Function(AffectedAppointmentDto) _then;

/// Create a copy of AffectedAppointmentDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? appointmentId = freezed,Object? startsAt = freezed,Object? endsAt = freezed,Object? clientLabel = freezed,Object? staffMemberId = freezed,Object? staffDisplayName = freezed,Object? services = null,}) {
  return _then(AffectedAppointmentDto(
appointmentId: freezed == appointmentId ? _self.appointmentId : appointmentId // ignore: cast_nullable_to_non_nullable
as String?,startsAt: freezed == startsAt ? _self.startsAt : startsAt // ignore: cast_nullable_to_non_nullable
as DateTime?,endsAt: freezed == endsAt ? _self.endsAt : endsAt // ignore: cast_nullable_to_non_nullable
as DateTime?,clientLabel: freezed == clientLabel ? _self.clientLabel : clientLabel // ignore: cast_nullable_to_non_nullable
as String?,staffMemberId: freezed == staffMemberId ? _self.staffMemberId : staffMemberId // ignore: cast_nullable_to_non_nullable
as String?,staffDisplayName: freezed == staffDisplayName ? _self.staffDisplayName : staffDisplayName // ignore: cast_nullable_to_non_nullable
as String?,services: null == services ? _self.services : services // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [AffectedAppointmentDto].
extension AffectedAppointmentDtoPatterns on AffectedAppointmentDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AffectedAppointmentDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AffectedAppointmentDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AffectedAppointmentDto value)  $default,){
final _that = this;
switch (_that) {
case _AffectedAppointmentDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AffectedAppointmentDto value)?  $default,){
final _that = this;
switch (_that) {
case _AffectedAppointmentDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? appointmentId,  DateTime? startsAt,  DateTime? endsAt,  String? clientLabel,  String? staffMemberId,  String? staffDisplayName,  List<String> services)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AffectedAppointmentDto() when $default != null:
return $default(_that.appointmentId,_that.startsAt,_that.endsAt,_that.clientLabel,_that.staffMemberId,_that.staffDisplayName,_that.services);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? appointmentId,  DateTime? startsAt,  DateTime? endsAt,  String? clientLabel,  String? staffMemberId,  String? staffDisplayName,  List<String> services)  $default,) {final _that = this;
switch (_that) {
case _AffectedAppointmentDto():
return $default(_that.appointmentId,_that.startsAt,_that.endsAt,_that.clientLabel,_that.staffMemberId,_that.staffDisplayName,_that.services);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? appointmentId,  DateTime? startsAt,  DateTime? endsAt,  String? clientLabel,  String? staffMemberId,  String? staffDisplayName,  List<String> services)?  $default,) {final _that = this;
switch (_that) {
case _AffectedAppointmentDto() when $default != null:
return $default(_that.appointmentId,_that.startsAt,_that.endsAt,_that.clientLabel,_that.staffMemberId,_that.staffDisplayName,_that.services);case _:
  return null;

}
}

}

/// @nodoc


class _AffectedAppointmentDto implements AffectedAppointmentDto {
  const _AffectedAppointmentDto({this.appointmentId, this.startsAt, this.endsAt, this.clientLabel, this.staffMemberId, this.staffDisplayName,  List<String> services = const []}): _services = services;
  

@override final  String? appointmentId;
@override final  DateTime? startsAt;
@override final  DateTime? endsAt;
@override final  String? clientLabel;
@override final  String? staffMemberId;
@override final  String? staffDisplayName;
 final  List<String> _services;
@override@JsonKey() List<String> get services {
  if (_services is EqualUnmodifiableListView) return _services;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_services);
}


/// Create a copy of AffectedAppointmentDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AffectedAppointmentDtoCopyWith<_AffectedAppointmentDto> get copyWith => __$AffectedAppointmentDtoCopyWithImpl<_AffectedAppointmentDto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AffectedAppointmentDto&&(identical(other.appointmentId, appointmentId) || other.appointmentId == appointmentId)&&(identical(other.startsAt, startsAt) || other.startsAt == startsAt)&&(identical(other.endsAt, endsAt) || other.endsAt == endsAt)&&(identical(other.clientLabel, clientLabel) || other.clientLabel == clientLabel)&&(identical(other.staffMemberId, staffMemberId) || other.staffMemberId == staffMemberId)&&(identical(other.staffDisplayName, staffDisplayName) || other.staffDisplayName == staffDisplayName)&&const DeepCollectionEquality().equals(other.services, _services));
}


@override
int get hashCode {
    return Object.hash(runtimeType,appointmentId,startsAt,endsAt,clientLabel,staffMemberId,staffDisplayName,const DeepCollectionEquality().hash(_services));
}

@override
String toString() {
    return 'AffectedAppointmentDto(appointmentId: $appointmentId, startsAt: $startsAt, endsAt: $endsAt, clientLabel: $clientLabel, staffMemberId: $staffMemberId, staffDisplayName: $staffDisplayName, services: $services)';
}


}

/// @nodoc
abstract mixin class _$AffectedAppointmentDtoCopyWith<$Res> implements $AffectedAppointmentDtoCopyWith<$Res> {
  factory _$AffectedAppointmentDtoCopyWith(_AffectedAppointmentDto value, $Res Function(_AffectedAppointmentDto) _then) = __$AffectedAppointmentDtoCopyWithImpl;
@override @useResult
$Res call({
 String? appointmentId, DateTime? startsAt, DateTime? endsAt, String? clientLabel, String? staffMemberId, String? staffDisplayName, List<String> services
});




}
/// @nodoc
class __$AffectedAppointmentDtoCopyWithImpl<$Res>
    implements _$AffectedAppointmentDtoCopyWith<$Res> {
  __$AffectedAppointmentDtoCopyWithImpl(this._self, this._then);

  final _AffectedAppointmentDto _self;
  final $Res Function(_AffectedAppointmentDto) _then;

/// Create a copy of AffectedAppointmentDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? appointmentId = freezed,Object? startsAt = freezed,Object? endsAt = freezed,Object? clientLabel = freezed,Object? staffMemberId = freezed,Object? staffDisplayName = freezed,Object? services = null,}) {
  return _then(_AffectedAppointmentDto(
appointmentId: freezed == appointmentId ? _self.appointmentId : appointmentId // ignore: cast_nullable_to_non_nullable
as String?,startsAt: freezed == startsAt ? _self.startsAt : startsAt // ignore: cast_nullable_to_non_nullable
as DateTime?,endsAt: freezed == endsAt ? _self.endsAt : endsAt // ignore: cast_nullable_to_non_nullable
as DateTime?,clientLabel: freezed == clientLabel ? _self.clientLabel : clientLabel // ignore: cast_nullable_to_non_nullable
as String?,staffMemberId: freezed == staffMemberId ? _self.staffMemberId : staffMemberId // ignore: cast_nullable_to_non_nullable
as String?,staffDisplayName: freezed == staffDisplayName ? _self.staffDisplayName : staffDisplayName // ignore: cast_nullable_to_non_nullable
as String?,services: null == services ? _self._services : services // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}

/// @nodoc
mixin _$ReleasedItemDto {

 String? get kind; DateTime? get startsAt; DateTime? get endsAt;
/// Create a copy of ReleasedItemDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReleasedItemDtoCopyWith<ReleasedItemDto> get copyWith => _$ReleasedItemDtoCopyWithImpl<ReleasedItemDto>(this as ReleasedItemDto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ReleasedItemDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReleasedItemDto&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.startsAt, _this.startsAt) || other.startsAt == _this.startsAt)&&(identical(other.endsAt, _this.endsAt) || other.endsAt == _this.endsAt));
}


@override
int get hashCode {
  final _this = this as ReleasedItemDto;
  return Object.hash(runtimeType,_this.kind,_this.startsAt,_this.endsAt);
}

@override
String toString() {
  final _this = this as ReleasedItemDto;
  return 'ReleasedItemDto(kind: ${_this.kind}, startsAt: ${_this.startsAt}, endsAt: ${_this.endsAt})';
}


}

/// @nodoc
abstract mixin class $ReleasedItemDtoCopyWith<$Res>  {
  factory $ReleasedItemDtoCopyWith(ReleasedItemDto value, $Res Function(ReleasedItemDto) _then) = _$ReleasedItemDtoCopyWithImpl;
@useResult
$Res call({
 String? kind, DateTime? startsAt, DateTime? endsAt
});




}
/// @nodoc
class _$ReleasedItemDtoCopyWithImpl<$Res>
    implements $ReleasedItemDtoCopyWith<$Res> {
  _$ReleasedItemDtoCopyWithImpl(this._self, this._then);

  final ReleasedItemDto _self;
  final $Res Function(ReleasedItemDto) _then;

/// Create a copy of ReleasedItemDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? kind = freezed,Object? startsAt = freezed,Object? endsAt = freezed,}) {
  return _then(ReleasedItemDto(
kind: freezed == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as String?,startsAt: freezed == startsAt ? _self.startsAt : startsAt // ignore: cast_nullable_to_non_nullable
as DateTime?,endsAt: freezed == endsAt ? _self.endsAt : endsAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [ReleasedItemDto].
extension ReleasedItemDtoPatterns on ReleasedItemDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ReleasedItemDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReleasedItemDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ReleasedItemDto value)  $default,){
final _that = this;
switch (_that) {
case _ReleasedItemDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ReleasedItemDto value)?  $default,){
final _that = this;
switch (_that) {
case _ReleasedItemDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? kind,  DateTime? startsAt,  DateTime? endsAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ReleasedItemDto() when $default != null:
return $default(_that.kind,_that.startsAt,_that.endsAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? kind,  DateTime? startsAt,  DateTime? endsAt)  $default,) {final _that = this;
switch (_that) {
case _ReleasedItemDto():
return $default(_that.kind,_that.startsAt,_that.endsAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? kind,  DateTime? startsAt,  DateTime? endsAt)?  $default,) {final _that = this;
switch (_that) {
case _ReleasedItemDto() when $default != null:
return $default(_that.kind,_that.startsAt,_that.endsAt);case _:
  return null;

}
}

}

/// @nodoc


class _ReleasedItemDto implements ReleasedItemDto {
  const _ReleasedItemDto({this.kind, this.startsAt, this.endsAt});
  

@override final  String? kind;
@override final  DateTime? startsAt;
@override final  DateTime? endsAt;

/// Create a copy of ReleasedItemDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReleasedItemDtoCopyWith<_ReleasedItemDto> get copyWith => __$ReleasedItemDtoCopyWithImpl<_ReleasedItemDto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReleasedItemDto&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.startsAt, startsAt) || other.startsAt == startsAt)&&(identical(other.endsAt, endsAt) || other.endsAt == endsAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,kind,startsAt,endsAt);
}

@override
String toString() {
    return 'ReleasedItemDto(kind: $kind, startsAt: $startsAt, endsAt: $endsAt)';
}


}

/// @nodoc
abstract mixin class _$ReleasedItemDtoCopyWith<$Res> implements $ReleasedItemDtoCopyWith<$Res> {
  factory _$ReleasedItemDtoCopyWith(_ReleasedItemDto value, $Res Function(_ReleasedItemDto) _then) = __$ReleasedItemDtoCopyWithImpl;
@override @useResult
$Res call({
 String? kind, DateTime? startsAt, DateTime? endsAt
});




}
/// @nodoc
class __$ReleasedItemDtoCopyWithImpl<$Res>
    implements _$ReleasedItemDtoCopyWith<$Res> {
  __$ReleasedItemDtoCopyWithImpl(this._self, this._then);

  final _ReleasedItemDto _self;
  final $Res Function(_ReleasedItemDto) _then;

/// Create a copy of ReleasedItemDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? kind = freezed,Object? startsAt = freezed,Object? endsAt = freezed,}) {
  return _then(_ReleasedItemDto(
kind: freezed == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as String?,startsAt: freezed == startsAt ? _self.startsAt : startsAt // ignore: cast_nullable_to_non_nullable
as DateTime?,endsAt: freezed == endsAt ? _self.endsAt : endsAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

/// @nodoc
mixin _$ScheduleDiffDto {

 String? get staffMemberId; String? get displayName; List<HourRangeDto> get before; List<HourRangeDto> get after;
/// Create a copy of ScheduleDiffDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ScheduleDiffDtoCopyWith<ScheduleDiffDto> get copyWith => _$ScheduleDiffDtoCopyWithImpl<ScheduleDiffDto>(this as ScheduleDiffDto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ScheduleDiffDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ScheduleDiffDto&&(identical(other.staffMemberId, _this.staffMemberId) || other.staffMemberId == _this.staffMemberId)&&(identical(other.displayName, _this.displayName) || other.displayName == _this.displayName)&&const DeepCollectionEquality().equals(other.before, _this.before)&&const DeepCollectionEquality().equals(other.after, _this.after));
}


@override
int get hashCode {
  final _this = this as ScheduleDiffDto;
  return Object.hash(runtimeType,_this.staffMemberId,_this.displayName,const DeepCollectionEquality().hash(_this.before),const DeepCollectionEquality().hash(_this.after));
}

@override
String toString() {
  final _this = this as ScheduleDiffDto;
  return 'ScheduleDiffDto(staffMemberId: ${_this.staffMemberId}, displayName: ${_this.displayName}, before: ${_this.before}, after: ${_this.after})';
}


}

/// @nodoc
abstract mixin class $ScheduleDiffDtoCopyWith<$Res>  {
  factory $ScheduleDiffDtoCopyWith(ScheduleDiffDto value, $Res Function(ScheduleDiffDto) _then) = _$ScheduleDiffDtoCopyWithImpl;
@useResult
$Res call({
 String? staffMemberId, String? displayName, List<HourRangeDto> before, List<HourRangeDto> after
});




}
/// @nodoc
class _$ScheduleDiffDtoCopyWithImpl<$Res>
    implements $ScheduleDiffDtoCopyWith<$Res> {
  _$ScheduleDiffDtoCopyWithImpl(this._self, this._then);

  final ScheduleDiffDto _self;
  final $Res Function(ScheduleDiffDto) _then;

/// Create a copy of ScheduleDiffDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? staffMemberId = freezed,Object? displayName = freezed,Object? before = null,Object? after = null,}) {
  return _then(ScheduleDiffDto(
staffMemberId: freezed == staffMemberId ? _self.staffMemberId : staffMemberId // ignore: cast_nullable_to_non_nullable
as String?,displayName: freezed == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String?,before: null == before ? _self.before : before // ignore: cast_nullable_to_non_nullable
as List<HourRangeDto>,after: null == after ? _self.after : after // ignore: cast_nullable_to_non_nullable
as List<HourRangeDto>,
  ));
}

}


/// Adds pattern-matching-related methods to [ScheduleDiffDto].
extension ScheduleDiffDtoPatterns on ScheduleDiffDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ScheduleDiffDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ScheduleDiffDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ScheduleDiffDto value)  $default,){
final _that = this;
switch (_that) {
case _ScheduleDiffDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ScheduleDiffDto value)?  $default,){
final _that = this;
switch (_that) {
case _ScheduleDiffDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? staffMemberId,  String? displayName,  List<HourRangeDto> before,  List<HourRangeDto> after)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ScheduleDiffDto() when $default != null:
return $default(_that.staffMemberId,_that.displayName,_that.before,_that.after);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? staffMemberId,  String? displayName,  List<HourRangeDto> before,  List<HourRangeDto> after)  $default,) {final _that = this;
switch (_that) {
case _ScheduleDiffDto():
return $default(_that.staffMemberId,_that.displayName,_that.before,_that.after);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? staffMemberId,  String? displayName,  List<HourRangeDto> before,  List<HourRangeDto> after)?  $default,) {final _that = this;
switch (_that) {
case _ScheduleDiffDto() when $default != null:
return $default(_that.staffMemberId,_that.displayName,_that.before,_that.after);case _:
  return null;

}
}

}

/// @nodoc


class _ScheduleDiffDto implements ScheduleDiffDto {
  const _ScheduleDiffDto({this.staffMemberId, this.displayName,  List<HourRangeDto> before = const [],  List<HourRangeDto> after = const []}): _before = before,_after = after;
  

@override final  String? staffMemberId;
@override final  String? displayName;
 final  List<HourRangeDto> _before;
@override@JsonKey() List<HourRangeDto> get before {
  if (_before is EqualUnmodifiableListView) return _before;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_before);
}

 final  List<HourRangeDto> _after;
@override@JsonKey() List<HourRangeDto> get after {
  if (_after is EqualUnmodifiableListView) return _after;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_after);
}


/// Create a copy of ScheduleDiffDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ScheduleDiffDtoCopyWith<_ScheduleDiffDto> get copyWith => __$ScheduleDiffDtoCopyWithImpl<_ScheduleDiffDto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ScheduleDiffDto&&(identical(other.staffMemberId, staffMemberId) || other.staffMemberId == staffMemberId)&&(identical(other.displayName, displayName) || other.displayName == displayName)&&const DeepCollectionEquality().equals(other.before, _before)&&const DeepCollectionEquality().equals(other.after, _after));
}


@override
int get hashCode {
    return Object.hash(runtimeType,staffMemberId,displayName,const DeepCollectionEquality().hash(_before),const DeepCollectionEquality().hash(_after));
}

@override
String toString() {
    return 'ScheduleDiffDto(staffMemberId: $staffMemberId, displayName: $displayName, before: $before, after: $after)';
}


}

/// @nodoc
abstract mixin class _$ScheduleDiffDtoCopyWith<$Res> implements $ScheduleDiffDtoCopyWith<$Res> {
  factory _$ScheduleDiffDtoCopyWith(_ScheduleDiffDto value, $Res Function(_ScheduleDiffDto) _then) = __$ScheduleDiffDtoCopyWithImpl;
@override @useResult
$Res call({
 String? staffMemberId, String? displayName, List<HourRangeDto> before, List<HourRangeDto> after
});




}
/// @nodoc
class __$ScheduleDiffDtoCopyWithImpl<$Res>
    implements _$ScheduleDiffDtoCopyWith<$Res> {
  __$ScheduleDiffDtoCopyWithImpl(this._self, this._then);

  final _ScheduleDiffDto _self;
  final $Res Function(_ScheduleDiffDto) _then;

/// Create a copy of ScheduleDiffDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? staffMemberId = freezed,Object? displayName = freezed,Object? before = null,Object? after = null,}) {
  return _then(_ScheduleDiffDto(
staffMemberId: freezed == staffMemberId ? _self.staffMemberId : staffMemberId // ignore: cast_nullable_to_non_nullable
as String?,displayName: freezed == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String?,before: null == before ? _self._before : before // ignore: cast_nullable_to_non_nullable
as List<HourRangeDto>,after: null == after ? _self._after : after // ignore: cast_nullable_to_non_nullable
as List<HourRangeDto>,
  ));
}


}

/// @nodoc
mixin _$ChangePreviewDto {

 String? get kind; bool get blocking; String? get refusal; int get appointmentsCount; List<AffectedAppointmentDto> get appointments; int get releasedTimeOff; int get releasedBlocks; List<ReleasedItemDto> get releasedItems; List<ScheduleDiffDto> get schedules; List<({String? id, String? name,})> get servicesWithoutStaff;
/// Create a copy of ChangePreviewDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChangePreviewDtoCopyWith<ChangePreviewDto> get copyWith => _$ChangePreviewDtoCopyWithImpl<ChangePreviewDto>(this as ChangePreviewDto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ChangePreviewDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChangePreviewDto&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.blocking, _this.blocking) || other.blocking == _this.blocking)&&(identical(other.refusal, _this.refusal) || other.refusal == _this.refusal)&&(identical(other.appointmentsCount, _this.appointmentsCount) || other.appointmentsCount == _this.appointmentsCount)&&const DeepCollectionEquality().equals(other.appointments, _this.appointments)&&(identical(other.releasedTimeOff, _this.releasedTimeOff) || other.releasedTimeOff == _this.releasedTimeOff)&&(identical(other.releasedBlocks, _this.releasedBlocks) || other.releasedBlocks == _this.releasedBlocks)&&const DeepCollectionEquality().equals(other.releasedItems, _this.releasedItems)&&const DeepCollectionEquality().equals(other.schedules, _this.schedules)&&const DeepCollectionEquality().equals(other.servicesWithoutStaff, _this.servicesWithoutStaff));
}


@override
int get hashCode {
  final _this = this as ChangePreviewDto;
  return Object.hash(runtimeType,_this.kind,_this.blocking,_this.refusal,_this.appointmentsCount,const DeepCollectionEquality().hash(_this.appointments),_this.releasedTimeOff,_this.releasedBlocks,const DeepCollectionEquality().hash(_this.releasedItems),const DeepCollectionEquality().hash(_this.schedules),const DeepCollectionEquality().hash(_this.servicesWithoutStaff));
}

@override
String toString() {
  final _this = this as ChangePreviewDto;
  return 'ChangePreviewDto(kind: ${_this.kind}, blocking: ${_this.blocking}, refusal: ${_this.refusal}, appointmentsCount: ${_this.appointmentsCount}, appointments: ${_this.appointments}, releasedTimeOff: ${_this.releasedTimeOff}, releasedBlocks: ${_this.releasedBlocks}, releasedItems: ${_this.releasedItems}, schedules: ${_this.schedules}, servicesWithoutStaff: ${_this.servicesWithoutStaff})';
}


}

/// @nodoc
abstract mixin class $ChangePreviewDtoCopyWith<$Res>  {
  factory $ChangePreviewDtoCopyWith(ChangePreviewDto value, $Res Function(ChangePreviewDto) _then) = _$ChangePreviewDtoCopyWithImpl;
@useResult
$Res call({
 String? kind, bool blocking, String? refusal, int appointmentsCount, List<AffectedAppointmentDto> appointments, int releasedTimeOff, int releasedBlocks, List<ReleasedItemDto> releasedItems, List<ScheduleDiffDto> schedules, List<({String? id, String? name,})> servicesWithoutStaff
});




}
/// @nodoc
class _$ChangePreviewDtoCopyWithImpl<$Res>
    implements $ChangePreviewDtoCopyWith<$Res> {
  _$ChangePreviewDtoCopyWithImpl(this._self, this._then);

  final ChangePreviewDto _self;
  final $Res Function(ChangePreviewDto) _then;

/// Create a copy of ChangePreviewDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? kind = freezed,Object? blocking = null,Object? refusal = freezed,Object? appointmentsCount = null,Object? appointments = null,Object? releasedTimeOff = null,Object? releasedBlocks = null,Object? releasedItems = null,Object? schedules = null,Object? servicesWithoutStaff = null,}) {
  return _then(ChangePreviewDto(
kind: freezed == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as String?,blocking: null == blocking ? _self.blocking : blocking // ignore: cast_nullable_to_non_nullable
as bool,refusal: freezed == refusal ? _self.refusal : refusal // ignore: cast_nullable_to_non_nullable
as String?,appointmentsCount: null == appointmentsCount ? _self.appointmentsCount : appointmentsCount // ignore: cast_nullable_to_non_nullable
as int,appointments: null == appointments ? _self.appointments : appointments // ignore: cast_nullable_to_non_nullable
as List<AffectedAppointmentDto>,releasedTimeOff: null == releasedTimeOff ? _self.releasedTimeOff : releasedTimeOff // ignore: cast_nullable_to_non_nullable
as int,releasedBlocks: null == releasedBlocks ? _self.releasedBlocks : releasedBlocks // ignore: cast_nullable_to_non_nullable
as int,releasedItems: null == releasedItems ? _self.releasedItems : releasedItems // ignore: cast_nullable_to_non_nullable
as List<ReleasedItemDto>,schedules: null == schedules ? _self.schedules : schedules // ignore: cast_nullable_to_non_nullable
as List<ScheduleDiffDto>,servicesWithoutStaff: null == servicesWithoutStaff ? _self.servicesWithoutStaff : servicesWithoutStaff // ignore: cast_nullable_to_non_nullable
as List<({String? id, String? name,})>,
  ));
}

}


/// Adds pattern-matching-related methods to [ChangePreviewDto].
extension ChangePreviewDtoPatterns on ChangePreviewDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ChangePreviewDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ChangePreviewDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ChangePreviewDto value)  $default,){
final _that = this;
switch (_that) {
case _ChangePreviewDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ChangePreviewDto value)?  $default,){
final _that = this;
switch (_that) {
case _ChangePreviewDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? kind,  bool blocking,  String? refusal,  int appointmentsCount,  List<AffectedAppointmentDto> appointments,  int releasedTimeOff,  int releasedBlocks,  List<ReleasedItemDto> releasedItems,  List<ScheduleDiffDto> schedules,  List<({String? id, String? name,})> servicesWithoutStaff)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ChangePreviewDto() when $default != null:
return $default(_that.kind,_that.blocking,_that.refusal,_that.appointmentsCount,_that.appointments,_that.releasedTimeOff,_that.releasedBlocks,_that.releasedItems,_that.schedules,_that.servicesWithoutStaff);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? kind,  bool blocking,  String? refusal,  int appointmentsCount,  List<AffectedAppointmentDto> appointments,  int releasedTimeOff,  int releasedBlocks,  List<ReleasedItemDto> releasedItems,  List<ScheduleDiffDto> schedules,  List<({String? id, String? name,})> servicesWithoutStaff)  $default,) {final _that = this;
switch (_that) {
case _ChangePreviewDto():
return $default(_that.kind,_that.blocking,_that.refusal,_that.appointmentsCount,_that.appointments,_that.releasedTimeOff,_that.releasedBlocks,_that.releasedItems,_that.schedules,_that.servicesWithoutStaff);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? kind,  bool blocking,  String? refusal,  int appointmentsCount,  List<AffectedAppointmentDto> appointments,  int releasedTimeOff,  int releasedBlocks,  List<ReleasedItemDto> releasedItems,  List<ScheduleDiffDto> schedules,  List<({String? id, String? name,})> servicesWithoutStaff)?  $default,) {final _that = this;
switch (_that) {
case _ChangePreviewDto() when $default != null:
return $default(_that.kind,_that.blocking,_that.refusal,_that.appointmentsCount,_that.appointments,_that.releasedTimeOff,_that.releasedBlocks,_that.releasedItems,_that.schedules,_that.servicesWithoutStaff);case _:
  return null;

}
}

}

/// @nodoc


class _ChangePreviewDto implements ChangePreviewDto {
  const _ChangePreviewDto({this.kind, this.blocking = false, this.refusal, this.appointmentsCount = 0,  List<AffectedAppointmentDto> appointments = const [], this.releasedTimeOff = 0, this.releasedBlocks = 0,  List<ReleasedItemDto> releasedItems = const [],  List<ScheduleDiffDto> schedules = const [],  List<({String? id, String? name,})> servicesWithoutStaff = const []}): _appointments = appointments,_releasedItems = releasedItems,_schedules = schedules,_servicesWithoutStaff = servicesWithoutStaff;
  

@override final  String? kind;
@override@JsonKey() final  bool blocking;
@override final  String? refusal;
@override@JsonKey() final  int appointmentsCount;
 final  List<AffectedAppointmentDto> _appointments;
@override@JsonKey() List<AffectedAppointmentDto> get appointments {
  if (_appointments is EqualUnmodifiableListView) return _appointments;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_appointments);
}

@override@JsonKey() final  int releasedTimeOff;
@override@JsonKey() final  int releasedBlocks;
 final  List<ReleasedItemDto> _releasedItems;
@override@JsonKey() List<ReleasedItemDto> get releasedItems {
  if (_releasedItems is EqualUnmodifiableListView) return _releasedItems;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_releasedItems);
}

 final  List<ScheduleDiffDto> _schedules;
@override@JsonKey() List<ScheduleDiffDto> get schedules {
  if (_schedules is EqualUnmodifiableListView) return _schedules;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_schedules);
}

 final  List<({String? id, String? name,})> _servicesWithoutStaff;
@override@JsonKey() List<({String? id, String? name,})> get servicesWithoutStaff {
  if (_servicesWithoutStaff is EqualUnmodifiableListView) return _servicesWithoutStaff;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_servicesWithoutStaff);
}


/// Create a copy of ChangePreviewDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChangePreviewDtoCopyWith<_ChangePreviewDto> get copyWith => __$ChangePreviewDtoCopyWithImpl<_ChangePreviewDto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ChangePreviewDto&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.blocking, blocking) || other.blocking == blocking)&&(identical(other.refusal, refusal) || other.refusal == refusal)&&(identical(other.appointmentsCount, appointmentsCount) || other.appointmentsCount == appointmentsCount)&&const DeepCollectionEquality().equals(other.appointments, _appointments)&&(identical(other.releasedTimeOff, releasedTimeOff) || other.releasedTimeOff == releasedTimeOff)&&(identical(other.releasedBlocks, releasedBlocks) || other.releasedBlocks == releasedBlocks)&&const DeepCollectionEquality().equals(other.releasedItems, _releasedItems)&&const DeepCollectionEquality().equals(other.schedules, _schedules)&&const DeepCollectionEquality().equals(other.servicesWithoutStaff, _servicesWithoutStaff));
}


@override
int get hashCode {
    return Object.hash(runtimeType,kind,blocking,refusal,appointmentsCount,const DeepCollectionEquality().hash(_appointments),releasedTimeOff,releasedBlocks,const DeepCollectionEquality().hash(_releasedItems),const DeepCollectionEquality().hash(_schedules),const DeepCollectionEquality().hash(_servicesWithoutStaff));
}

@override
String toString() {
    return 'ChangePreviewDto(kind: $kind, blocking: $blocking, refusal: $refusal, appointmentsCount: $appointmentsCount, appointments: $appointments, releasedTimeOff: $releasedTimeOff, releasedBlocks: $releasedBlocks, releasedItems: $releasedItems, schedules: $schedules, servicesWithoutStaff: $servicesWithoutStaff)';
}


}

/// @nodoc
abstract mixin class _$ChangePreviewDtoCopyWith<$Res> implements $ChangePreviewDtoCopyWith<$Res> {
  factory _$ChangePreviewDtoCopyWith(_ChangePreviewDto value, $Res Function(_ChangePreviewDto) _then) = __$ChangePreviewDtoCopyWithImpl;
@override @useResult
$Res call({
 String? kind, bool blocking, String? refusal, int appointmentsCount, List<AffectedAppointmentDto> appointments, int releasedTimeOff, int releasedBlocks, List<ReleasedItemDto> releasedItems, List<ScheduleDiffDto> schedules, List<({String? id, String? name,})> servicesWithoutStaff
});




}
/// @nodoc
class __$ChangePreviewDtoCopyWithImpl<$Res>
    implements _$ChangePreviewDtoCopyWith<$Res> {
  __$ChangePreviewDtoCopyWithImpl(this._self, this._then);

  final _ChangePreviewDto _self;
  final $Res Function(_ChangePreviewDto) _then;

/// Create a copy of ChangePreviewDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? kind = freezed,Object? blocking = null,Object? refusal = freezed,Object? appointmentsCount = null,Object? appointments = null,Object? releasedTimeOff = null,Object? releasedBlocks = null,Object? releasedItems = null,Object? schedules = null,Object? servicesWithoutStaff = null,}) {
  return _then(_ChangePreviewDto(
kind: freezed == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as String?,blocking: null == blocking ? _self.blocking : blocking // ignore: cast_nullable_to_non_nullable
as bool,refusal: freezed == refusal ? _self.refusal : refusal // ignore: cast_nullable_to_non_nullable
as String?,appointmentsCount: null == appointmentsCount ? _self.appointmentsCount : appointmentsCount // ignore: cast_nullable_to_non_nullable
as int,appointments: null == appointments ? _self._appointments : appointments // ignore: cast_nullable_to_non_nullable
as List<AffectedAppointmentDto>,releasedTimeOff: null == releasedTimeOff ? _self.releasedTimeOff : releasedTimeOff // ignore: cast_nullable_to_non_nullable
as int,releasedBlocks: null == releasedBlocks ? _self.releasedBlocks : releasedBlocks // ignore: cast_nullable_to_non_nullable
as int,releasedItems: null == releasedItems ? _self._releasedItems : releasedItems // ignore: cast_nullable_to_non_nullable
as List<ReleasedItemDto>,schedules: null == schedules ? _self._schedules : schedules // ignore: cast_nullable_to_non_nullable
as List<ScheduleDiffDto>,servicesWithoutStaff: null == servicesWithoutStaff ? _self._servicesWithoutStaff : servicesWithoutStaff // ignore: cast_nullable_to_non_nullable
as List<({String? id, String? name,})>,
  ));
}


}

// dart format on
