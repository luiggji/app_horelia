// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'salon_schedule_dto.dart';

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
mixin _$StaffScheduleDto {

 String? get staffMemberId; String? get displayName; bool get active; List<HourRangeDto> get ranges;
/// Create a copy of StaffScheduleDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StaffScheduleDtoCopyWith<StaffScheduleDto> get copyWith => _$StaffScheduleDtoCopyWithImpl<StaffScheduleDto>(this as StaffScheduleDto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StaffScheduleDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StaffScheduleDto&&(identical(other.staffMemberId, _this.staffMemberId) || other.staffMemberId == _this.staffMemberId)&&(identical(other.displayName, _this.displayName) || other.displayName == _this.displayName)&&(identical(other.active, _this.active) || other.active == _this.active)&&const DeepCollectionEquality().equals(other.ranges, _this.ranges));
}


@override
int get hashCode {
  final _this = this as StaffScheduleDto;
  return Object.hash(runtimeType,_this.staffMemberId,_this.displayName,_this.active,const DeepCollectionEquality().hash(_this.ranges));
}

@override
String toString() {
  final _this = this as StaffScheduleDto;
  return 'StaffScheduleDto(staffMemberId: ${_this.staffMemberId}, displayName: ${_this.displayName}, active: ${_this.active}, ranges: ${_this.ranges})';
}


}

/// @nodoc
abstract mixin class $StaffScheduleDtoCopyWith<$Res>  {
  factory $StaffScheduleDtoCopyWith(StaffScheduleDto value, $Res Function(StaffScheduleDto) _then) = _$StaffScheduleDtoCopyWithImpl;
@useResult
$Res call({
 String? staffMemberId, String? displayName, bool active, List<HourRangeDto> ranges
});




}
/// @nodoc
class _$StaffScheduleDtoCopyWithImpl<$Res>
    implements $StaffScheduleDtoCopyWith<$Res> {
  _$StaffScheduleDtoCopyWithImpl(this._self, this._then);

  final StaffScheduleDto _self;
  final $Res Function(StaffScheduleDto) _then;

/// Create a copy of StaffScheduleDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? staffMemberId = freezed,Object? displayName = freezed,Object? active = null,Object? ranges = null,}) {
  return _then(StaffScheduleDto(
staffMemberId: freezed == staffMemberId ? _self.staffMemberId : staffMemberId // ignore: cast_nullable_to_non_nullable
as String?,displayName: freezed == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String?,active: null == active ? _self.active : active // ignore: cast_nullable_to_non_nullable
as bool,ranges: null == ranges ? _self.ranges : ranges // ignore: cast_nullable_to_non_nullable
as List<HourRangeDto>,
  ));
}

}


/// Adds pattern-matching-related methods to [StaffScheduleDto].
extension StaffScheduleDtoPatterns on StaffScheduleDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StaffScheduleDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StaffScheduleDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StaffScheduleDto value)  $default,){
final _that = this;
switch (_that) {
case _StaffScheduleDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StaffScheduleDto value)?  $default,){
final _that = this;
switch (_that) {
case _StaffScheduleDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? staffMemberId,  String? displayName,  bool active,  List<HourRangeDto> ranges)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StaffScheduleDto() when $default != null:
return $default(_that.staffMemberId,_that.displayName,_that.active,_that.ranges);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? staffMemberId,  String? displayName,  bool active,  List<HourRangeDto> ranges)  $default,) {final _that = this;
switch (_that) {
case _StaffScheduleDto():
return $default(_that.staffMemberId,_that.displayName,_that.active,_that.ranges);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? staffMemberId,  String? displayName,  bool active,  List<HourRangeDto> ranges)?  $default,) {final _that = this;
switch (_that) {
case _StaffScheduleDto() when $default != null:
return $default(_that.staffMemberId,_that.displayName,_that.active,_that.ranges);case _:
  return null;

}
}

}

/// @nodoc


class _StaffScheduleDto implements StaffScheduleDto {
  const _StaffScheduleDto({this.staffMemberId, this.displayName, this.active = true,  List<HourRangeDto> ranges = const []}): _ranges = ranges;
  

@override final  String? staffMemberId;
@override final  String? displayName;
@override@JsonKey() final  bool active;
 final  List<HourRangeDto> _ranges;
@override@JsonKey() List<HourRangeDto> get ranges {
  if (_ranges is EqualUnmodifiableListView) return _ranges;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_ranges);
}


/// Create a copy of StaffScheduleDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StaffScheduleDtoCopyWith<_StaffScheduleDto> get copyWith => __$StaffScheduleDtoCopyWithImpl<_StaffScheduleDto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StaffScheduleDto&&(identical(other.staffMemberId, staffMemberId) || other.staffMemberId == staffMemberId)&&(identical(other.displayName, displayName) || other.displayName == displayName)&&(identical(other.active, active) || other.active == active)&&const DeepCollectionEquality().equals(other.ranges, _ranges));
}


@override
int get hashCode {
    return Object.hash(runtimeType,staffMemberId,displayName,active,const DeepCollectionEquality().hash(_ranges));
}

@override
String toString() {
    return 'StaffScheduleDto(staffMemberId: $staffMemberId, displayName: $displayName, active: $active, ranges: $ranges)';
}


}

/// @nodoc
abstract mixin class _$StaffScheduleDtoCopyWith<$Res> implements $StaffScheduleDtoCopyWith<$Res> {
  factory _$StaffScheduleDtoCopyWith(_StaffScheduleDto value, $Res Function(_StaffScheduleDto) _then) = __$StaffScheduleDtoCopyWithImpl;
@override @useResult
$Res call({
 String? staffMemberId, String? displayName, bool active, List<HourRangeDto> ranges
});




}
/// @nodoc
class __$StaffScheduleDtoCopyWithImpl<$Res>
    implements _$StaffScheduleDtoCopyWith<$Res> {
  __$StaffScheduleDtoCopyWithImpl(this._self, this._then);

  final _StaffScheduleDto _self;
  final $Res Function(_StaffScheduleDto) _then;

/// Create a copy of StaffScheduleDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? staffMemberId = freezed,Object? displayName = freezed,Object? active = null,Object? ranges = null,}) {
  return _then(_StaffScheduleDto(
staffMemberId: freezed == staffMemberId ? _self.staffMemberId : staffMemberId // ignore: cast_nullable_to_non_nullable
as String?,displayName: freezed == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String?,active: null == active ? _self.active : active // ignore: cast_nullable_to_non_nullable
as bool,ranges: null == ranges ? _self._ranges : ranges // ignore: cast_nullable_to_non_nullable
as List<HourRangeDto>,
  ));
}


}

/// @nodoc
mixin _$ClosureDto {

 String? get id; String? get startsOn; String? get endsOn; String? get note;
/// Create a copy of ClosureDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ClosureDtoCopyWith<ClosureDto> get copyWith => _$ClosureDtoCopyWithImpl<ClosureDto>(this as ClosureDto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ClosureDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ClosureDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.startsOn, _this.startsOn) || other.startsOn == _this.startsOn)&&(identical(other.endsOn, _this.endsOn) || other.endsOn == _this.endsOn)&&(identical(other.note, _this.note) || other.note == _this.note));
}


@override
int get hashCode {
  final _this = this as ClosureDto;
  return Object.hash(runtimeType,_this.id,_this.startsOn,_this.endsOn,_this.note);
}

@override
String toString() {
  final _this = this as ClosureDto;
  return 'ClosureDto(id: ${_this.id}, startsOn: ${_this.startsOn}, endsOn: ${_this.endsOn}, note: ${_this.note})';
}


}

/// @nodoc
abstract mixin class $ClosureDtoCopyWith<$Res>  {
  factory $ClosureDtoCopyWith(ClosureDto value, $Res Function(ClosureDto) _then) = _$ClosureDtoCopyWithImpl;
@useResult
$Res call({
 String? id, String? startsOn, String? endsOn, String? note
});




}
/// @nodoc
class _$ClosureDtoCopyWithImpl<$Res>
    implements $ClosureDtoCopyWith<$Res> {
  _$ClosureDtoCopyWithImpl(this._self, this._then);

  final ClosureDto _self;
  final $Res Function(ClosureDto) _then;

/// Create a copy of ClosureDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? startsOn = freezed,Object? endsOn = freezed,Object? note = freezed,}) {
  return _then(ClosureDto(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,startsOn: freezed == startsOn ? _self.startsOn : startsOn // ignore: cast_nullable_to_non_nullable
as String?,endsOn: freezed == endsOn ? _self.endsOn : endsOn // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ClosureDto].
extension ClosureDtoPatterns on ClosureDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ClosureDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ClosureDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ClosureDto value)  $default,){
final _that = this;
switch (_that) {
case _ClosureDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ClosureDto value)?  $default,){
final _that = this;
switch (_that) {
case _ClosureDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? id,  String? startsOn,  String? endsOn,  String? note)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ClosureDto() when $default != null:
return $default(_that.id,_that.startsOn,_that.endsOn,_that.note);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? id,  String? startsOn,  String? endsOn,  String? note)  $default,) {final _that = this;
switch (_that) {
case _ClosureDto():
return $default(_that.id,_that.startsOn,_that.endsOn,_that.note);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? id,  String? startsOn,  String? endsOn,  String? note)?  $default,) {final _that = this;
switch (_that) {
case _ClosureDto() when $default != null:
return $default(_that.id,_that.startsOn,_that.endsOn,_that.note);case _:
  return null;

}
}

}

/// @nodoc


class _ClosureDto implements ClosureDto {
  const _ClosureDto({this.id, this.startsOn, this.endsOn, this.note});
  

@override final  String? id;
@override final  String? startsOn;
@override final  String? endsOn;
@override final  String? note;

/// Create a copy of ClosureDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ClosureDtoCopyWith<_ClosureDto> get copyWith => __$ClosureDtoCopyWithImpl<_ClosureDto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ClosureDto&&(identical(other.id, id) || other.id == id)&&(identical(other.startsOn, startsOn) || other.startsOn == startsOn)&&(identical(other.endsOn, endsOn) || other.endsOn == endsOn)&&(identical(other.note, note) || other.note == note));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,startsOn,endsOn,note);
}

@override
String toString() {
    return 'ClosureDto(id: $id, startsOn: $startsOn, endsOn: $endsOn, note: $note)';
}


}

/// @nodoc
abstract mixin class _$ClosureDtoCopyWith<$Res> implements $ClosureDtoCopyWith<$Res> {
  factory _$ClosureDtoCopyWith(_ClosureDto value, $Res Function(_ClosureDto) _then) = __$ClosureDtoCopyWithImpl;
@override @useResult
$Res call({
 String? id, String? startsOn, String? endsOn, String? note
});




}
/// @nodoc
class __$ClosureDtoCopyWithImpl<$Res>
    implements _$ClosureDtoCopyWith<$Res> {
  __$ClosureDtoCopyWithImpl(this._self, this._then);

  final _ClosureDto _self;
  final $Res Function(_ClosureDto) _then;

/// Create a copy of ClosureDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? startsOn = freezed,Object? endsOn = freezed,Object? note = freezed,}) {
  return _then(_ClosureDto(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,startsOn: freezed == startsOn ? _self.startsOn : startsOn // ignore: cast_nullable_to_non_nullable
as String?,endsOn: freezed == endsOn ? _self.endsOn : endsOn // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$HolidayDto {

 String? get id; String? get date; String? get name; bool get opens;
/// Create a copy of HolidayDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HolidayDtoCopyWith<HolidayDto> get copyWith => _$HolidayDtoCopyWithImpl<HolidayDto>(this as HolidayDto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as HolidayDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HolidayDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.date, _this.date) || other.date == _this.date)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.opens, _this.opens) || other.opens == _this.opens));
}


@override
int get hashCode {
  final _this = this as HolidayDto;
  return Object.hash(runtimeType,_this.id,_this.date,_this.name,_this.opens);
}

@override
String toString() {
  final _this = this as HolidayDto;
  return 'HolidayDto(id: ${_this.id}, date: ${_this.date}, name: ${_this.name}, opens: ${_this.opens})';
}


}

/// @nodoc
abstract mixin class $HolidayDtoCopyWith<$Res>  {
  factory $HolidayDtoCopyWith(HolidayDto value, $Res Function(HolidayDto) _then) = _$HolidayDtoCopyWithImpl;
@useResult
$Res call({
 String? id, String? date, String? name, bool opens
});




}
/// @nodoc
class _$HolidayDtoCopyWithImpl<$Res>
    implements $HolidayDtoCopyWith<$Res> {
  _$HolidayDtoCopyWithImpl(this._self, this._then);

  final HolidayDto _self;
  final $Res Function(HolidayDto) _then;

/// Create a copy of HolidayDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? date = freezed,Object? name = freezed,Object? opens = null,}) {
  return _then(HolidayDto(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,date: freezed == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as String?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,opens: null == opens ? _self.opens : opens // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [HolidayDto].
extension HolidayDtoPatterns on HolidayDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HolidayDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HolidayDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HolidayDto value)  $default,){
final _that = this;
switch (_that) {
case _HolidayDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HolidayDto value)?  $default,){
final _that = this;
switch (_that) {
case _HolidayDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? id,  String? date,  String? name,  bool opens)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HolidayDto() when $default != null:
return $default(_that.id,_that.date,_that.name,_that.opens);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? id,  String? date,  String? name,  bool opens)  $default,) {final _that = this;
switch (_that) {
case _HolidayDto():
return $default(_that.id,_that.date,_that.name,_that.opens);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? id,  String? date,  String? name,  bool opens)?  $default,) {final _that = this;
switch (_that) {
case _HolidayDto() when $default != null:
return $default(_that.id,_that.date,_that.name,_that.opens);case _:
  return null;

}
}

}

/// @nodoc


class _HolidayDto implements HolidayDto {
  const _HolidayDto({this.id, this.date, this.name, this.opens = false});
  

@override final  String? id;
@override final  String? date;
@override final  String? name;
@override@JsonKey() final  bool opens;

/// Create a copy of HolidayDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HolidayDtoCopyWith<_HolidayDto> get copyWith => __$HolidayDtoCopyWithImpl<_HolidayDto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _HolidayDto&&(identical(other.id, id) || other.id == id)&&(identical(other.date, date) || other.date == date)&&(identical(other.name, name) || other.name == name)&&(identical(other.opens, opens) || other.opens == opens));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,date,name,opens);
}

@override
String toString() {
    return 'HolidayDto(id: $id, date: $date, name: $name, opens: $opens)';
}


}

/// @nodoc
abstract mixin class _$HolidayDtoCopyWith<$Res> implements $HolidayDtoCopyWith<$Res> {
  factory _$HolidayDtoCopyWith(_HolidayDto value, $Res Function(_HolidayDto) _then) = __$HolidayDtoCopyWithImpl;
@override @useResult
$Res call({
 String? id, String? date, String? name, bool opens
});




}
/// @nodoc
class __$HolidayDtoCopyWithImpl<$Res>
    implements _$HolidayDtoCopyWith<$Res> {
  __$HolidayDtoCopyWithImpl(this._self, this._then);

  final _HolidayDto _self;
  final $Res Function(_HolidayDto) _then;

/// Create a copy of HolidayDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? date = freezed,Object? name = freezed,Object? opens = null,}) {
  return _then(_HolidayDto(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,date: freezed == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as String?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,opens: null == opens ? _self.opens : opens // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
mixin _$TimeOffDto {

 String? get id; String? get staffMemberId; String? get kind; DateTime? get startsAt; DateTime? get endsAt; bool get allDay; String? get reason; bool get started;
/// Create a copy of TimeOffDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TimeOffDtoCopyWith<TimeOffDto> get copyWith => _$TimeOffDtoCopyWithImpl<TimeOffDto>(this as TimeOffDto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as TimeOffDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TimeOffDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.staffMemberId, _this.staffMemberId) || other.staffMemberId == _this.staffMemberId)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.startsAt, _this.startsAt) || other.startsAt == _this.startsAt)&&(identical(other.endsAt, _this.endsAt) || other.endsAt == _this.endsAt)&&(identical(other.allDay, _this.allDay) || other.allDay == _this.allDay)&&(identical(other.reason, _this.reason) || other.reason == _this.reason)&&(identical(other.started, _this.started) || other.started == _this.started));
}


@override
int get hashCode {
  final _this = this as TimeOffDto;
  return Object.hash(runtimeType,_this.id,_this.staffMemberId,_this.kind,_this.startsAt,_this.endsAt,_this.allDay,_this.reason,_this.started);
}

@override
String toString() {
  final _this = this as TimeOffDto;
  return 'TimeOffDto(id: ${_this.id}, staffMemberId: ${_this.staffMemberId}, kind: ${_this.kind}, startsAt: ${_this.startsAt}, endsAt: ${_this.endsAt}, allDay: ${_this.allDay}, reason: ${_this.reason}, started: ${_this.started})';
}


}

/// @nodoc
abstract mixin class $TimeOffDtoCopyWith<$Res>  {
  factory $TimeOffDtoCopyWith(TimeOffDto value, $Res Function(TimeOffDto) _then) = _$TimeOffDtoCopyWithImpl;
@useResult
$Res call({
 String? id, String? staffMemberId, String? kind, DateTime? startsAt, DateTime? endsAt, bool allDay, String? reason, bool started
});




}
/// @nodoc
class _$TimeOffDtoCopyWithImpl<$Res>
    implements $TimeOffDtoCopyWith<$Res> {
  _$TimeOffDtoCopyWithImpl(this._self, this._then);

  final TimeOffDto _self;
  final $Res Function(TimeOffDto) _then;

/// Create a copy of TimeOffDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? staffMemberId = freezed,Object? kind = freezed,Object? startsAt = freezed,Object? endsAt = freezed,Object? allDay = null,Object? reason = freezed,Object? started = null,}) {
  return _then(TimeOffDto(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,staffMemberId: freezed == staffMemberId ? _self.staffMemberId : staffMemberId // ignore: cast_nullable_to_non_nullable
as String?,kind: freezed == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as String?,startsAt: freezed == startsAt ? _self.startsAt : startsAt // ignore: cast_nullable_to_non_nullable
as DateTime?,endsAt: freezed == endsAt ? _self.endsAt : endsAt // ignore: cast_nullable_to_non_nullable
as DateTime?,allDay: null == allDay ? _self.allDay : allDay // ignore: cast_nullable_to_non_nullable
as bool,reason: freezed == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String?,started: null == started ? _self.started : started // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [TimeOffDto].
extension TimeOffDtoPatterns on TimeOffDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TimeOffDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TimeOffDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TimeOffDto value)  $default,){
final _that = this;
switch (_that) {
case _TimeOffDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TimeOffDto value)?  $default,){
final _that = this;
switch (_that) {
case _TimeOffDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? id,  String? staffMemberId,  String? kind,  DateTime? startsAt,  DateTime? endsAt,  bool allDay,  String? reason,  bool started)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TimeOffDto() when $default != null:
return $default(_that.id,_that.staffMemberId,_that.kind,_that.startsAt,_that.endsAt,_that.allDay,_that.reason,_that.started);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? id,  String? staffMemberId,  String? kind,  DateTime? startsAt,  DateTime? endsAt,  bool allDay,  String? reason,  bool started)  $default,) {final _that = this;
switch (_that) {
case _TimeOffDto():
return $default(_that.id,_that.staffMemberId,_that.kind,_that.startsAt,_that.endsAt,_that.allDay,_that.reason,_that.started);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? id,  String? staffMemberId,  String? kind,  DateTime? startsAt,  DateTime? endsAt,  bool allDay,  String? reason,  bool started)?  $default,) {final _that = this;
switch (_that) {
case _TimeOffDto() when $default != null:
return $default(_that.id,_that.staffMemberId,_that.kind,_that.startsAt,_that.endsAt,_that.allDay,_that.reason,_that.started);case _:
  return null;

}
}

}

/// @nodoc


class _TimeOffDto implements TimeOffDto {
  const _TimeOffDto({this.id, this.staffMemberId, this.kind, this.startsAt, this.endsAt, this.allDay = false, this.reason, this.started = false});
  

@override final  String? id;
@override final  String? staffMemberId;
@override final  String? kind;
@override final  DateTime? startsAt;
@override final  DateTime? endsAt;
@override@JsonKey() final  bool allDay;
@override final  String? reason;
@override@JsonKey() final  bool started;

/// Create a copy of TimeOffDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TimeOffDtoCopyWith<_TimeOffDto> get copyWith => __$TimeOffDtoCopyWithImpl<_TimeOffDto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TimeOffDto&&(identical(other.id, id) || other.id == id)&&(identical(other.staffMemberId, staffMemberId) || other.staffMemberId == staffMemberId)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.startsAt, startsAt) || other.startsAt == startsAt)&&(identical(other.endsAt, endsAt) || other.endsAt == endsAt)&&(identical(other.allDay, allDay) || other.allDay == allDay)&&(identical(other.reason, reason) || other.reason == reason)&&(identical(other.started, started) || other.started == started));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,staffMemberId,kind,startsAt,endsAt,allDay,reason,started);
}

@override
String toString() {
    return 'TimeOffDto(id: $id, staffMemberId: $staffMemberId, kind: $kind, startsAt: $startsAt, endsAt: $endsAt, allDay: $allDay, reason: $reason, started: $started)';
}


}

/// @nodoc
abstract mixin class _$TimeOffDtoCopyWith<$Res> implements $TimeOffDtoCopyWith<$Res> {
  factory _$TimeOffDtoCopyWith(_TimeOffDto value, $Res Function(_TimeOffDto) _then) = __$TimeOffDtoCopyWithImpl;
@override @useResult
$Res call({
 String? id, String? staffMemberId, String? kind, DateTime? startsAt, DateTime? endsAt, bool allDay, String? reason, bool started
});




}
/// @nodoc
class __$TimeOffDtoCopyWithImpl<$Res>
    implements _$TimeOffDtoCopyWith<$Res> {
  __$TimeOffDtoCopyWithImpl(this._self, this._then);

  final _TimeOffDto _self;
  final $Res Function(_TimeOffDto) _then;

/// Create a copy of TimeOffDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? staffMemberId = freezed,Object? kind = freezed,Object? startsAt = freezed,Object? endsAt = freezed,Object? allDay = null,Object? reason = freezed,Object? started = null,}) {
  return _then(_TimeOffDto(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,staffMemberId: freezed == staffMemberId ? _self.staffMemberId : staffMemberId // ignore: cast_nullable_to_non_nullable
as String?,kind: freezed == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as String?,startsAt: freezed == startsAt ? _self.startsAt : startsAt // ignore: cast_nullable_to_non_nullable
as DateTime?,endsAt: freezed == endsAt ? _self.endsAt : endsAt // ignore: cast_nullable_to_non_nullable
as DateTime?,allDay: null == allDay ? _self.allDay : allDay // ignore: cast_nullable_to_non_nullable
as bool,reason: freezed == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String?,started: null == started ? _self.started : started // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
mixin _$SalonScheduleDto {

 String? get timezone; bool get canEdit; bool get canManageTimeOff; List<HourRangeDto> get businessHours; List<StaffScheduleDto> get workSchedules; List<ClosureDto> get closures; List<HolidayDto> get holidays; List<TimeOffDto> get timeOff;
/// Create a copy of SalonScheduleDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SalonScheduleDtoCopyWith<SalonScheduleDto> get copyWith => _$SalonScheduleDtoCopyWithImpl<SalonScheduleDto>(this as SalonScheduleDto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SalonScheduleDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SalonScheduleDto&&(identical(other.timezone, _this.timezone) || other.timezone == _this.timezone)&&(identical(other.canEdit, _this.canEdit) || other.canEdit == _this.canEdit)&&(identical(other.canManageTimeOff, _this.canManageTimeOff) || other.canManageTimeOff == _this.canManageTimeOff)&&const DeepCollectionEquality().equals(other.businessHours, _this.businessHours)&&const DeepCollectionEquality().equals(other.workSchedules, _this.workSchedules)&&const DeepCollectionEquality().equals(other.closures, _this.closures)&&const DeepCollectionEquality().equals(other.holidays, _this.holidays)&&const DeepCollectionEquality().equals(other.timeOff, _this.timeOff));
}


@override
int get hashCode {
  final _this = this as SalonScheduleDto;
  return Object.hash(runtimeType,_this.timezone,_this.canEdit,_this.canManageTimeOff,const DeepCollectionEquality().hash(_this.businessHours),const DeepCollectionEquality().hash(_this.workSchedules),const DeepCollectionEquality().hash(_this.closures),const DeepCollectionEquality().hash(_this.holidays),const DeepCollectionEquality().hash(_this.timeOff));
}

@override
String toString() {
  final _this = this as SalonScheduleDto;
  return 'SalonScheduleDto(timezone: ${_this.timezone}, canEdit: ${_this.canEdit}, canManageTimeOff: ${_this.canManageTimeOff}, businessHours: ${_this.businessHours}, workSchedules: ${_this.workSchedules}, closures: ${_this.closures}, holidays: ${_this.holidays}, timeOff: ${_this.timeOff})';
}


}

/// @nodoc
abstract mixin class $SalonScheduleDtoCopyWith<$Res>  {
  factory $SalonScheduleDtoCopyWith(SalonScheduleDto value, $Res Function(SalonScheduleDto) _then) = _$SalonScheduleDtoCopyWithImpl;
@useResult
$Res call({
 String? timezone, bool canEdit, bool canManageTimeOff, List<HourRangeDto> businessHours, List<StaffScheduleDto> workSchedules, List<ClosureDto> closures, List<HolidayDto> holidays, List<TimeOffDto> timeOff
});




}
/// @nodoc
class _$SalonScheduleDtoCopyWithImpl<$Res>
    implements $SalonScheduleDtoCopyWith<$Res> {
  _$SalonScheduleDtoCopyWithImpl(this._self, this._then);

  final SalonScheduleDto _self;
  final $Res Function(SalonScheduleDto) _then;

/// Create a copy of SalonScheduleDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? timezone = freezed,Object? canEdit = null,Object? canManageTimeOff = null,Object? businessHours = null,Object? workSchedules = null,Object? closures = null,Object? holidays = null,Object? timeOff = null,}) {
  return _then(SalonScheduleDto(
timezone: freezed == timezone ? _self.timezone : timezone // ignore: cast_nullable_to_non_nullable
as String?,canEdit: null == canEdit ? _self.canEdit : canEdit // ignore: cast_nullable_to_non_nullable
as bool,canManageTimeOff: null == canManageTimeOff ? _self.canManageTimeOff : canManageTimeOff // ignore: cast_nullable_to_non_nullable
as bool,businessHours: null == businessHours ? _self.businessHours : businessHours // ignore: cast_nullable_to_non_nullable
as List<HourRangeDto>,workSchedules: null == workSchedules ? _self.workSchedules : workSchedules // ignore: cast_nullable_to_non_nullable
as List<StaffScheduleDto>,closures: null == closures ? _self.closures : closures // ignore: cast_nullable_to_non_nullable
as List<ClosureDto>,holidays: null == holidays ? _self.holidays : holidays // ignore: cast_nullable_to_non_nullable
as List<HolidayDto>,timeOff: null == timeOff ? _self.timeOff : timeOff // ignore: cast_nullable_to_non_nullable
as List<TimeOffDto>,
  ));
}

}


/// Adds pattern-matching-related methods to [SalonScheduleDto].
extension SalonScheduleDtoPatterns on SalonScheduleDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SalonScheduleDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SalonScheduleDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SalonScheduleDto value)  $default,){
final _that = this;
switch (_that) {
case _SalonScheduleDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SalonScheduleDto value)?  $default,){
final _that = this;
switch (_that) {
case _SalonScheduleDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? timezone,  bool canEdit,  bool canManageTimeOff,  List<HourRangeDto> businessHours,  List<StaffScheduleDto> workSchedules,  List<ClosureDto> closures,  List<HolidayDto> holidays,  List<TimeOffDto> timeOff)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SalonScheduleDto() when $default != null:
return $default(_that.timezone,_that.canEdit,_that.canManageTimeOff,_that.businessHours,_that.workSchedules,_that.closures,_that.holidays,_that.timeOff);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? timezone,  bool canEdit,  bool canManageTimeOff,  List<HourRangeDto> businessHours,  List<StaffScheduleDto> workSchedules,  List<ClosureDto> closures,  List<HolidayDto> holidays,  List<TimeOffDto> timeOff)  $default,) {final _that = this;
switch (_that) {
case _SalonScheduleDto():
return $default(_that.timezone,_that.canEdit,_that.canManageTimeOff,_that.businessHours,_that.workSchedules,_that.closures,_that.holidays,_that.timeOff);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? timezone,  bool canEdit,  bool canManageTimeOff,  List<HourRangeDto> businessHours,  List<StaffScheduleDto> workSchedules,  List<ClosureDto> closures,  List<HolidayDto> holidays,  List<TimeOffDto> timeOff)?  $default,) {final _that = this;
switch (_that) {
case _SalonScheduleDto() when $default != null:
return $default(_that.timezone,_that.canEdit,_that.canManageTimeOff,_that.businessHours,_that.workSchedules,_that.closures,_that.holidays,_that.timeOff);case _:
  return null;

}
}

}

/// @nodoc


class _SalonScheduleDto implements SalonScheduleDto {
  const _SalonScheduleDto({this.timezone, this.canEdit = false, this.canManageTimeOff = false,  List<HourRangeDto> businessHours = const [],  List<StaffScheduleDto> workSchedules = const [],  List<ClosureDto> closures = const [],  List<HolidayDto> holidays = const [],  List<TimeOffDto> timeOff = const []}): _businessHours = businessHours,_workSchedules = workSchedules,_closures = closures,_holidays = holidays,_timeOff = timeOff;
  

@override final  String? timezone;
@override@JsonKey() final  bool canEdit;
@override@JsonKey() final  bool canManageTimeOff;
 final  List<HourRangeDto> _businessHours;
@override@JsonKey() List<HourRangeDto> get businessHours {
  if (_businessHours is EqualUnmodifiableListView) return _businessHours;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_businessHours);
}

 final  List<StaffScheduleDto> _workSchedules;
@override@JsonKey() List<StaffScheduleDto> get workSchedules {
  if (_workSchedules is EqualUnmodifiableListView) return _workSchedules;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_workSchedules);
}

 final  List<ClosureDto> _closures;
@override@JsonKey() List<ClosureDto> get closures {
  if (_closures is EqualUnmodifiableListView) return _closures;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_closures);
}

 final  List<HolidayDto> _holidays;
@override@JsonKey() List<HolidayDto> get holidays {
  if (_holidays is EqualUnmodifiableListView) return _holidays;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_holidays);
}

 final  List<TimeOffDto> _timeOff;
@override@JsonKey() List<TimeOffDto> get timeOff {
  if (_timeOff is EqualUnmodifiableListView) return _timeOff;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_timeOff);
}


/// Create a copy of SalonScheduleDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SalonScheduleDtoCopyWith<_SalonScheduleDto> get copyWith => __$SalonScheduleDtoCopyWithImpl<_SalonScheduleDto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SalonScheduleDto&&(identical(other.timezone, timezone) || other.timezone == timezone)&&(identical(other.canEdit, canEdit) || other.canEdit == canEdit)&&(identical(other.canManageTimeOff, canManageTimeOff) || other.canManageTimeOff == canManageTimeOff)&&const DeepCollectionEquality().equals(other.businessHours, _businessHours)&&const DeepCollectionEquality().equals(other.workSchedules, _workSchedules)&&const DeepCollectionEquality().equals(other.closures, _closures)&&const DeepCollectionEquality().equals(other.holidays, _holidays)&&const DeepCollectionEquality().equals(other.timeOff, _timeOff));
}


@override
int get hashCode {
    return Object.hash(runtimeType,timezone,canEdit,canManageTimeOff,const DeepCollectionEquality().hash(_businessHours),const DeepCollectionEquality().hash(_workSchedules),const DeepCollectionEquality().hash(_closures),const DeepCollectionEquality().hash(_holidays),const DeepCollectionEquality().hash(_timeOff));
}

@override
String toString() {
    return 'SalonScheduleDto(timezone: $timezone, canEdit: $canEdit, canManageTimeOff: $canManageTimeOff, businessHours: $businessHours, workSchedules: $workSchedules, closures: $closures, holidays: $holidays, timeOff: $timeOff)';
}


}

/// @nodoc
abstract mixin class _$SalonScheduleDtoCopyWith<$Res> implements $SalonScheduleDtoCopyWith<$Res> {
  factory _$SalonScheduleDtoCopyWith(_SalonScheduleDto value, $Res Function(_SalonScheduleDto) _then) = __$SalonScheduleDtoCopyWithImpl;
@override @useResult
$Res call({
 String? timezone, bool canEdit, bool canManageTimeOff, List<HourRangeDto> businessHours, List<StaffScheduleDto> workSchedules, List<ClosureDto> closures, List<HolidayDto> holidays, List<TimeOffDto> timeOff
});




}
/// @nodoc
class __$SalonScheduleDtoCopyWithImpl<$Res>
    implements _$SalonScheduleDtoCopyWith<$Res> {
  __$SalonScheduleDtoCopyWithImpl(this._self, this._then);

  final _SalonScheduleDto _self;
  final $Res Function(_SalonScheduleDto) _then;

/// Create a copy of SalonScheduleDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? timezone = freezed,Object? canEdit = null,Object? canManageTimeOff = null,Object? businessHours = null,Object? workSchedules = null,Object? closures = null,Object? holidays = null,Object? timeOff = null,}) {
  return _then(_SalonScheduleDto(
timezone: freezed == timezone ? _self.timezone : timezone // ignore: cast_nullable_to_non_nullable
as String?,canEdit: null == canEdit ? _self.canEdit : canEdit // ignore: cast_nullable_to_non_nullable
as bool,canManageTimeOff: null == canManageTimeOff ? _self.canManageTimeOff : canManageTimeOff // ignore: cast_nullable_to_non_nullable
as bool,businessHours: null == businessHours ? _self._businessHours : businessHours // ignore: cast_nullable_to_non_nullable
as List<HourRangeDto>,workSchedules: null == workSchedules ? _self._workSchedules : workSchedules // ignore: cast_nullable_to_non_nullable
as List<StaffScheduleDto>,closures: null == closures ? _self._closures : closures // ignore: cast_nullable_to_non_nullable
as List<ClosureDto>,holidays: null == holidays ? _self._holidays : holidays // ignore: cast_nullable_to_non_nullable
as List<HolidayDto>,timeOff: null == timeOff ? _self._timeOff : timeOff // ignore: cast_nullable_to_non_nullable
as List<TimeOffDto>,
  ));
}


}

/// @nodoc
mixin _$TrimmedScheduleDto {

 String? get staffMemberId; String? get displayName;
/// Create a copy of TrimmedScheduleDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TrimmedScheduleDtoCopyWith<TrimmedScheduleDto> get copyWith => _$TrimmedScheduleDtoCopyWithImpl<TrimmedScheduleDto>(this as TrimmedScheduleDto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as TrimmedScheduleDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TrimmedScheduleDto&&(identical(other.staffMemberId, _this.staffMemberId) || other.staffMemberId == _this.staffMemberId)&&(identical(other.displayName, _this.displayName) || other.displayName == _this.displayName));
}


@override
int get hashCode {
  final _this = this as TrimmedScheduleDto;
  return Object.hash(runtimeType,_this.staffMemberId,_this.displayName);
}

@override
String toString() {
  final _this = this as TrimmedScheduleDto;
  return 'TrimmedScheduleDto(staffMemberId: ${_this.staffMemberId}, displayName: ${_this.displayName})';
}


}

/// @nodoc
abstract mixin class $TrimmedScheduleDtoCopyWith<$Res>  {
  factory $TrimmedScheduleDtoCopyWith(TrimmedScheduleDto value, $Res Function(TrimmedScheduleDto) _then) = _$TrimmedScheduleDtoCopyWithImpl;
@useResult
$Res call({
 String? staffMemberId, String? displayName
});




}
/// @nodoc
class _$TrimmedScheduleDtoCopyWithImpl<$Res>
    implements $TrimmedScheduleDtoCopyWith<$Res> {
  _$TrimmedScheduleDtoCopyWithImpl(this._self, this._then);

  final TrimmedScheduleDto _self;
  final $Res Function(TrimmedScheduleDto) _then;

/// Create a copy of TrimmedScheduleDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? staffMemberId = freezed,Object? displayName = freezed,}) {
  return _then(TrimmedScheduleDto(
staffMemberId: freezed == staffMemberId ? _self.staffMemberId : staffMemberId // ignore: cast_nullable_to_non_nullable
as String?,displayName: freezed == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [TrimmedScheduleDto].
extension TrimmedScheduleDtoPatterns on TrimmedScheduleDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TrimmedScheduleDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TrimmedScheduleDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TrimmedScheduleDto value)  $default,){
final _that = this;
switch (_that) {
case _TrimmedScheduleDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TrimmedScheduleDto value)?  $default,){
final _that = this;
switch (_that) {
case _TrimmedScheduleDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? staffMemberId,  String? displayName)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TrimmedScheduleDto() when $default != null:
return $default(_that.staffMemberId,_that.displayName);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? staffMemberId,  String? displayName)  $default,) {final _that = this;
switch (_that) {
case _TrimmedScheduleDto():
return $default(_that.staffMemberId,_that.displayName);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? staffMemberId,  String? displayName)?  $default,) {final _that = this;
switch (_that) {
case _TrimmedScheduleDto() when $default != null:
return $default(_that.staffMemberId,_that.displayName);case _:
  return null;

}
}

}

/// @nodoc


class _TrimmedScheduleDto implements TrimmedScheduleDto {
  const _TrimmedScheduleDto({this.staffMemberId, this.displayName});
  

@override final  String? staffMemberId;
@override final  String? displayName;

/// Create a copy of TrimmedScheduleDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TrimmedScheduleDtoCopyWith<_TrimmedScheduleDto> get copyWith => __$TrimmedScheduleDtoCopyWithImpl<_TrimmedScheduleDto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TrimmedScheduleDto&&(identical(other.staffMemberId, staffMemberId) || other.staffMemberId == staffMemberId)&&(identical(other.displayName, displayName) || other.displayName == displayName));
}


@override
int get hashCode {
    return Object.hash(runtimeType,staffMemberId,displayName);
}

@override
String toString() {
    return 'TrimmedScheduleDto(staffMemberId: $staffMemberId, displayName: $displayName)';
}


}

/// @nodoc
abstract mixin class _$TrimmedScheduleDtoCopyWith<$Res> implements $TrimmedScheduleDtoCopyWith<$Res> {
  factory _$TrimmedScheduleDtoCopyWith(_TrimmedScheduleDto value, $Res Function(_TrimmedScheduleDto) _then) = __$TrimmedScheduleDtoCopyWithImpl;
@override @useResult
$Res call({
 String? staffMemberId, String? displayName
});




}
/// @nodoc
class __$TrimmedScheduleDtoCopyWithImpl<$Res>
    implements _$TrimmedScheduleDtoCopyWith<$Res> {
  __$TrimmedScheduleDtoCopyWithImpl(this._self, this._then);

  final _TrimmedScheduleDto _self;
  final $Res Function(_TrimmedScheduleDto) _then;

/// Create a copy of TrimmedScheduleDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? staffMemberId = freezed,Object? displayName = freezed,}) {
  return _then(_TrimmedScheduleDto(
staffMemberId: freezed == staffMemberId ? _self.staffMemberId : staffMemberId // ignore: cast_nullable_to_non_nullable
as String?,displayName: freezed == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
