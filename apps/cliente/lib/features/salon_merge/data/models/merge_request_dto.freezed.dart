// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'merge_request_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$MergeRequestDto {

 String get id;/// `pending`, `expired`, `accepted`, `declined` or `cancelled`.
 String get state; String get establishmentId; String get establishmentName; int get completedCount; int get upcomingCount; DateTime get expiresAt;/// The IANA zone of the salon.
 String get timezone;/// The path of the logo in the bucket of the catalog.
 String? get logoPath; String? get district; String? get city;/// Street and number with the district ("Rua das Acácias, 120 ·
/// Centro"); null for whoever goes to the client.
 String? get addressLine;/// The initials of the salon.
 String? get initials;/// The color of the salon, `#RRGGBB`.
 String? get accentColor;/// When she answered; null while the request waits.
 DateTime? get answeredAt;
/// Create a copy of MergeRequestDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MergeRequestDtoCopyWith<MergeRequestDto> get copyWith => _$MergeRequestDtoCopyWithImpl<MergeRequestDto>(this as MergeRequestDto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as MergeRequestDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MergeRequestDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.state, _this.state) || other.state == _this.state)&&(identical(other.establishmentId, _this.establishmentId) || other.establishmentId == _this.establishmentId)&&(identical(other.establishmentName, _this.establishmentName) || other.establishmentName == _this.establishmentName)&&(identical(other.completedCount, _this.completedCount) || other.completedCount == _this.completedCount)&&(identical(other.upcomingCount, _this.upcomingCount) || other.upcomingCount == _this.upcomingCount)&&(identical(other.expiresAt, _this.expiresAt) || other.expiresAt == _this.expiresAt)&&(identical(other.timezone, _this.timezone) || other.timezone == _this.timezone)&&(identical(other.logoPath, _this.logoPath) || other.logoPath == _this.logoPath)&&(identical(other.district, _this.district) || other.district == _this.district)&&(identical(other.city, _this.city) || other.city == _this.city)&&(identical(other.addressLine, _this.addressLine) || other.addressLine == _this.addressLine)&&(identical(other.initials, _this.initials) || other.initials == _this.initials)&&(identical(other.accentColor, _this.accentColor) || other.accentColor == _this.accentColor)&&(identical(other.answeredAt, _this.answeredAt) || other.answeredAt == _this.answeredAt));
}


@override
int get hashCode {
  final _this = this as MergeRequestDto;
  return Object.hash(runtimeType,_this.id,_this.state,_this.establishmentId,_this.establishmentName,_this.completedCount,_this.upcomingCount,_this.expiresAt,_this.timezone,_this.logoPath,_this.district,_this.city,_this.addressLine,_this.initials,_this.accentColor,_this.answeredAt);
}

@override
String toString() {
  final _this = this as MergeRequestDto;
  return 'MergeRequestDto(id: ${_this.id}, state: ${_this.state}, establishmentId: ${_this.establishmentId}, establishmentName: ${_this.establishmentName}, completedCount: ${_this.completedCount}, upcomingCount: ${_this.upcomingCount}, expiresAt: ${_this.expiresAt}, timezone: ${_this.timezone}, logoPath: ${_this.logoPath}, district: ${_this.district}, city: ${_this.city}, addressLine: ${_this.addressLine}, initials: ${_this.initials}, accentColor: ${_this.accentColor}, answeredAt: ${_this.answeredAt})';
}


}

/// @nodoc
abstract mixin class $MergeRequestDtoCopyWith<$Res>  {
  factory $MergeRequestDtoCopyWith(MergeRequestDto value, $Res Function(MergeRequestDto) _then) = _$MergeRequestDtoCopyWithImpl;
@useResult
$Res call({
 String id, String state, String establishmentId, String establishmentName, int completedCount, int upcomingCount, DateTime expiresAt, String timezone, String? logoPath, String? district, String? city, String? addressLine, String? initials, String? accentColor, DateTime? answeredAt
});




}
/// @nodoc
class _$MergeRequestDtoCopyWithImpl<$Res>
    implements $MergeRequestDtoCopyWith<$Res> {
  _$MergeRequestDtoCopyWithImpl(this._self, this._then);

  final MergeRequestDto _self;
  final $Res Function(MergeRequestDto) _then;

/// Create a copy of MergeRequestDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? state = null,Object? establishmentId = null,Object? establishmentName = null,Object? completedCount = null,Object? upcomingCount = null,Object? expiresAt = null,Object? timezone = null,Object? logoPath = freezed,Object? district = freezed,Object? city = freezed,Object? addressLine = freezed,Object? initials = freezed,Object? accentColor = freezed,Object? answeredAt = freezed,}) {
  return _then(MergeRequestDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as String,establishmentId: null == establishmentId ? _self.establishmentId : establishmentId // ignore: cast_nullable_to_non_nullable
as String,establishmentName: null == establishmentName ? _self.establishmentName : establishmentName // ignore: cast_nullable_to_non_nullable
as String,completedCount: null == completedCount ? _self.completedCount : completedCount // ignore: cast_nullable_to_non_nullable
as int,upcomingCount: null == upcomingCount ? _self.upcomingCount : upcomingCount // ignore: cast_nullable_to_non_nullable
as int,expiresAt: null == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime,timezone: null == timezone ? _self.timezone : timezone // ignore: cast_nullable_to_non_nullable
as String,logoPath: freezed == logoPath ? _self.logoPath : logoPath // ignore: cast_nullable_to_non_nullable
as String?,district: freezed == district ? _self.district : district // ignore: cast_nullable_to_non_nullable
as String?,city: freezed == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String?,addressLine: freezed == addressLine ? _self.addressLine : addressLine // ignore: cast_nullable_to_non_nullable
as String?,initials: freezed == initials ? _self.initials : initials // ignore: cast_nullable_to_non_nullable
as String?,accentColor: freezed == accentColor ? _self.accentColor : accentColor // ignore: cast_nullable_to_non_nullable
as String?,answeredAt: freezed == answeredAt ? _self.answeredAt : answeredAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [MergeRequestDto].
extension MergeRequestDtoPatterns on MergeRequestDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MergeRequestDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MergeRequestDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MergeRequestDto value)  $default,){
final _that = this;
switch (_that) {
case _MergeRequestDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MergeRequestDto value)?  $default,){
final _that = this;
switch (_that) {
case _MergeRequestDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String state,  String establishmentId,  String establishmentName,  int completedCount,  int upcomingCount,  DateTime expiresAt,  String timezone,  String? logoPath,  String? district,  String? city,  String? addressLine,  String? initials,  String? accentColor,  DateTime? answeredAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MergeRequestDto() when $default != null:
return $default(_that.id,_that.state,_that.establishmentId,_that.establishmentName,_that.completedCount,_that.upcomingCount,_that.expiresAt,_that.timezone,_that.logoPath,_that.district,_that.city,_that.addressLine,_that.initials,_that.accentColor,_that.answeredAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String state,  String establishmentId,  String establishmentName,  int completedCount,  int upcomingCount,  DateTime expiresAt,  String timezone,  String? logoPath,  String? district,  String? city,  String? addressLine,  String? initials,  String? accentColor,  DateTime? answeredAt)  $default,) {final _that = this;
switch (_that) {
case _MergeRequestDto():
return $default(_that.id,_that.state,_that.establishmentId,_that.establishmentName,_that.completedCount,_that.upcomingCount,_that.expiresAt,_that.timezone,_that.logoPath,_that.district,_that.city,_that.addressLine,_that.initials,_that.accentColor,_that.answeredAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String state,  String establishmentId,  String establishmentName,  int completedCount,  int upcomingCount,  DateTime expiresAt,  String timezone,  String? logoPath,  String? district,  String? city,  String? addressLine,  String? initials,  String? accentColor,  DateTime? answeredAt)?  $default,) {final _that = this;
switch (_that) {
case _MergeRequestDto() when $default != null:
return $default(_that.id,_that.state,_that.establishmentId,_that.establishmentName,_that.completedCount,_that.upcomingCount,_that.expiresAt,_that.timezone,_that.logoPath,_that.district,_that.city,_that.addressLine,_that.initials,_that.accentColor,_that.answeredAt);case _:
  return null;

}
}

}

/// @nodoc


class _MergeRequestDto implements MergeRequestDto {
  const _MergeRequestDto({required this.id, required this.state, required this.establishmentId, required this.establishmentName, required this.completedCount, required this.upcomingCount, required this.expiresAt, required this.timezone, this.logoPath, this.district, this.city, this.addressLine, this.initials, this.accentColor, this.answeredAt});
  

@override final  String id;
/// `pending`, `expired`, `accepted`, `declined` or `cancelled`.
@override final  String state;
@override final  String establishmentId;
@override final  String establishmentName;
@override final  int completedCount;
@override final  int upcomingCount;
@override final  DateTime expiresAt;
/// The IANA zone of the salon.
@override final  String timezone;
/// The path of the logo in the bucket of the catalog.
@override final  String? logoPath;
@override final  String? district;
@override final  String? city;
/// Street and number with the district ("Rua das Acácias, 120 ·
/// Centro"); null for whoever goes to the client.
@override final  String? addressLine;
/// The initials of the salon.
@override final  String? initials;
/// The color of the salon, `#RRGGBB`.
@override final  String? accentColor;
/// When she answered; null while the request waits.
@override final  DateTime? answeredAt;

/// Create a copy of MergeRequestDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MergeRequestDtoCopyWith<_MergeRequestDto> get copyWith => __$MergeRequestDtoCopyWithImpl<_MergeRequestDto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MergeRequestDto&&(identical(other.id, id) || other.id == id)&&(identical(other.state, state) || other.state == state)&&(identical(other.establishmentId, establishmentId) || other.establishmentId == establishmentId)&&(identical(other.establishmentName, establishmentName) || other.establishmentName == establishmentName)&&(identical(other.completedCount, completedCount) || other.completedCount == completedCount)&&(identical(other.upcomingCount, upcomingCount) || other.upcomingCount == upcomingCount)&&(identical(other.expiresAt, expiresAt) || other.expiresAt == expiresAt)&&(identical(other.timezone, timezone) || other.timezone == timezone)&&(identical(other.logoPath, logoPath) || other.logoPath == logoPath)&&(identical(other.district, district) || other.district == district)&&(identical(other.city, city) || other.city == city)&&(identical(other.addressLine, addressLine) || other.addressLine == addressLine)&&(identical(other.initials, initials) || other.initials == initials)&&(identical(other.accentColor, accentColor) || other.accentColor == accentColor)&&(identical(other.answeredAt, answeredAt) || other.answeredAt == answeredAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,state,establishmentId,establishmentName,completedCount,upcomingCount,expiresAt,timezone,logoPath,district,city,addressLine,initials,accentColor,answeredAt);
}

@override
String toString() {
    return 'MergeRequestDto(id: $id, state: $state, establishmentId: $establishmentId, establishmentName: $establishmentName, completedCount: $completedCount, upcomingCount: $upcomingCount, expiresAt: $expiresAt, timezone: $timezone, logoPath: $logoPath, district: $district, city: $city, addressLine: $addressLine, initials: $initials, accentColor: $accentColor, answeredAt: $answeredAt)';
}


}

/// @nodoc
abstract mixin class _$MergeRequestDtoCopyWith<$Res> implements $MergeRequestDtoCopyWith<$Res> {
  factory _$MergeRequestDtoCopyWith(_MergeRequestDto value, $Res Function(_MergeRequestDto) _then) = __$MergeRequestDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String state, String establishmentId, String establishmentName, int completedCount, int upcomingCount, DateTime expiresAt, String timezone, String? logoPath, String? district, String? city, String? addressLine, String? initials, String? accentColor, DateTime? answeredAt
});




}
/// @nodoc
class __$MergeRequestDtoCopyWithImpl<$Res>
    implements _$MergeRequestDtoCopyWith<$Res> {
  __$MergeRequestDtoCopyWithImpl(this._self, this._then);

  final _MergeRequestDto _self;
  final $Res Function(_MergeRequestDto) _then;

/// Create a copy of MergeRequestDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? state = null,Object? establishmentId = null,Object? establishmentName = null,Object? completedCount = null,Object? upcomingCount = null,Object? expiresAt = null,Object? timezone = null,Object? logoPath = freezed,Object? district = freezed,Object? city = freezed,Object? addressLine = freezed,Object? initials = freezed,Object? accentColor = freezed,Object? answeredAt = freezed,}) {
  return _then(_MergeRequestDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as String,establishmentId: null == establishmentId ? _self.establishmentId : establishmentId // ignore: cast_nullable_to_non_nullable
as String,establishmentName: null == establishmentName ? _self.establishmentName : establishmentName // ignore: cast_nullable_to_non_nullable
as String,completedCount: null == completedCount ? _self.completedCount : completedCount // ignore: cast_nullable_to_non_nullable
as int,upcomingCount: null == upcomingCount ? _self.upcomingCount : upcomingCount // ignore: cast_nullable_to_non_nullable
as int,expiresAt: null == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime,timezone: null == timezone ? _self.timezone : timezone // ignore: cast_nullable_to_non_nullable
as String,logoPath: freezed == logoPath ? _self.logoPath : logoPath // ignore: cast_nullable_to_non_nullable
as String?,district: freezed == district ? _self.district : district // ignore: cast_nullable_to_non_nullable
as String?,city: freezed == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String?,addressLine: freezed == addressLine ? _self.addressLine : addressLine // ignore: cast_nullable_to_non_nullable
as String?,initials: freezed == initials ? _self.initials : initials // ignore: cast_nullable_to_non_nullable
as String?,accentColor: freezed == accentColor ? _self.accentColor : accentColor // ignore: cast_nullable_to_non_nullable
as String?,answeredAt: freezed == answeredAt ? _self.answeredAt : answeredAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

/// @nodoc
mixin _$MergeAnswerDto {

 String get state; int get movedAppointments;
/// Create a copy of MergeAnswerDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MergeAnswerDtoCopyWith<MergeAnswerDto> get copyWith => _$MergeAnswerDtoCopyWithImpl<MergeAnswerDto>(this as MergeAnswerDto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as MergeAnswerDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MergeAnswerDto&&(identical(other.state, _this.state) || other.state == _this.state)&&(identical(other.movedAppointments, _this.movedAppointments) || other.movedAppointments == _this.movedAppointments));
}


@override
int get hashCode {
  final _this = this as MergeAnswerDto;
  return Object.hash(runtimeType,_this.state,_this.movedAppointments);
}

@override
String toString() {
  final _this = this as MergeAnswerDto;
  return 'MergeAnswerDto(state: ${_this.state}, movedAppointments: ${_this.movedAppointments})';
}


}

/// @nodoc
abstract mixin class $MergeAnswerDtoCopyWith<$Res>  {
  factory $MergeAnswerDtoCopyWith(MergeAnswerDto value, $Res Function(MergeAnswerDto) _then) = _$MergeAnswerDtoCopyWithImpl;
@useResult
$Res call({
 String state, int movedAppointments
});




}
/// @nodoc
class _$MergeAnswerDtoCopyWithImpl<$Res>
    implements $MergeAnswerDtoCopyWith<$Res> {
  _$MergeAnswerDtoCopyWithImpl(this._self, this._then);

  final MergeAnswerDto _self;
  final $Res Function(MergeAnswerDto) _then;

/// Create a copy of MergeAnswerDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? state = null,Object? movedAppointments = null,}) {
  return _then(MergeAnswerDto(
state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as String,movedAppointments: null == movedAppointments ? _self.movedAppointments : movedAppointments // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [MergeAnswerDto].
extension MergeAnswerDtoPatterns on MergeAnswerDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MergeAnswerDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MergeAnswerDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MergeAnswerDto value)  $default,){
final _that = this;
switch (_that) {
case _MergeAnswerDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MergeAnswerDto value)?  $default,){
final _that = this;
switch (_that) {
case _MergeAnswerDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String state,  int movedAppointments)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MergeAnswerDto() when $default != null:
return $default(_that.state,_that.movedAppointments);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String state,  int movedAppointments)  $default,) {final _that = this;
switch (_that) {
case _MergeAnswerDto():
return $default(_that.state,_that.movedAppointments);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String state,  int movedAppointments)?  $default,) {final _that = this;
switch (_that) {
case _MergeAnswerDto() when $default != null:
return $default(_that.state,_that.movedAppointments);case _:
  return null;

}
}

}

/// @nodoc


class _MergeAnswerDto implements MergeAnswerDto {
  const _MergeAnswerDto({required this.state, this.movedAppointments = 0});
  

@override final  String state;
@override@JsonKey() final  int movedAppointments;

/// Create a copy of MergeAnswerDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MergeAnswerDtoCopyWith<_MergeAnswerDto> get copyWith => __$MergeAnswerDtoCopyWithImpl<_MergeAnswerDto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MergeAnswerDto&&(identical(other.state, state) || other.state == state)&&(identical(other.movedAppointments, movedAppointments) || other.movedAppointments == movedAppointments));
}


@override
int get hashCode {
    return Object.hash(runtimeType,state,movedAppointments);
}

@override
String toString() {
    return 'MergeAnswerDto(state: $state, movedAppointments: $movedAppointments)';
}


}

/// @nodoc
abstract mixin class _$MergeAnswerDtoCopyWith<$Res> implements $MergeAnswerDtoCopyWith<$Res> {
  factory _$MergeAnswerDtoCopyWith(_MergeAnswerDto value, $Res Function(_MergeAnswerDto) _then) = __$MergeAnswerDtoCopyWithImpl;
@override @useResult
$Res call({
 String state, int movedAppointments
});




}
/// @nodoc
class __$MergeAnswerDtoCopyWithImpl<$Res>
    implements _$MergeAnswerDtoCopyWith<$Res> {
  __$MergeAnswerDtoCopyWithImpl(this._self, this._then);

  final _MergeAnswerDto _self;
  final $Res Function(_MergeAnswerDto) _then;

/// Create a copy of MergeAnswerDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? state = null,Object? movedAppointments = null,}) {
  return _then(_MergeAnswerDto(
state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as String,movedAppointments: null == movedAppointments ? _self.movedAppointments : movedAppointments // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
