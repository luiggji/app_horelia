// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'merge_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$MergeRequest {

 String get id; MergeRequestStatus get status; String get establishmentId; String get establishmentName;/// One or two letters shown while the salon has no logo.
 String get initials;/// The color of the ring around the logo, as 0xAARRGGBB.
 int get accentColor;/// The visits that happened, counted now.
 int get completedCount;/// The appointments still to come, counted now.
 int get upcomingCount;/// Until when she can answer, in the time zone of the salon.
 ZonedDateTime get expiresAt;/// The address of the logo of the salon; null while it has none.
 String? get logoRef;/// Where the salon is: the street and number with the district ("Rua
/// das Acácias, 120 · Centro"), or else the district and the city
/// ("Centro · Santo Antônio da Platina"); null when the salon did not
/// say.
 String? get addressLine;/// When she answered, in the time zone of the salon; null while it waits.
 ZonedDateTime? get answeredAt;
/// Create a copy of MergeRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MergeRequestCopyWith<MergeRequest> get copyWith => _$MergeRequestCopyWithImpl<MergeRequest>(this as MergeRequest, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as MergeRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MergeRequest&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.establishmentId, _this.establishmentId) || other.establishmentId == _this.establishmentId)&&(identical(other.establishmentName, _this.establishmentName) || other.establishmentName == _this.establishmentName)&&(identical(other.initials, _this.initials) || other.initials == _this.initials)&&(identical(other.accentColor, _this.accentColor) || other.accentColor == _this.accentColor)&&(identical(other.completedCount, _this.completedCount) || other.completedCount == _this.completedCount)&&(identical(other.upcomingCount, _this.upcomingCount) || other.upcomingCount == _this.upcomingCount)&&(identical(other.expiresAt, _this.expiresAt) || other.expiresAt == _this.expiresAt)&&(identical(other.logoRef, _this.logoRef) || other.logoRef == _this.logoRef)&&(identical(other.addressLine, _this.addressLine) || other.addressLine == _this.addressLine)&&(identical(other.answeredAt, _this.answeredAt) || other.answeredAt == _this.answeredAt));
}


@override
int get hashCode {
  final _this = this as MergeRequest;
  return Object.hash(runtimeType,_this.id,_this.status,_this.establishmentId,_this.establishmentName,_this.initials,_this.accentColor,_this.completedCount,_this.upcomingCount,_this.expiresAt,_this.logoRef,_this.addressLine,_this.answeredAt);
}

@override
String toString() {
  final _this = this as MergeRequest;
  return 'MergeRequest(id: ${_this.id}, status: ${_this.status}, establishmentId: ${_this.establishmentId}, establishmentName: ${_this.establishmentName}, initials: ${_this.initials}, accentColor: ${_this.accentColor}, completedCount: ${_this.completedCount}, upcomingCount: ${_this.upcomingCount}, expiresAt: ${_this.expiresAt}, logoRef: ${_this.logoRef}, addressLine: ${_this.addressLine}, answeredAt: ${_this.answeredAt})';
}


}

/// @nodoc
abstract mixin class $MergeRequestCopyWith<$Res>  {
  factory $MergeRequestCopyWith(MergeRequest value, $Res Function(MergeRequest) _then) = _$MergeRequestCopyWithImpl;
@useResult
$Res call({
 String id, MergeRequestStatus status, String establishmentId, String establishmentName, String initials, int accentColor, int completedCount, int upcomingCount, ZonedDateTime expiresAt, String? logoRef, String? addressLine, ZonedDateTime? answeredAt
});




}
/// @nodoc
class _$MergeRequestCopyWithImpl<$Res>
    implements $MergeRequestCopyWith<$Res> {
  _$MergeRequestCopyWithImpl(this._self, this._then);

  final MergeRequest _self;
  final $Res Function(MergeRequest) _then;

/// Create a copy of MergeRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? status = null,Object? establishmentId = null,Object? establishmentName = null,Object? initials = null,Object? accentColor = null,Object? completedCount = null,Object? upcomingCount = null,Object? expiresAt = null,Object? logoRef = freezed,Object? addressLine = freezed,Object? answeredAt = freezed,}) {
  return _then(MergeRequest(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as MergeRequestStatus,establishmentId: null == establishmentId ? _self.establishmentId : establishmentId // ignore: cast_nullable_to_non_nullable
as String,establishmentName: null == establishmentName ? _self.establishmentName : establishmentName // ignore: cast_nullable_to_non_nullable
as String,initials: null == initials ? _self.initials : initials // ignore: cast_nullable_to_non_nullable
as String,accentColor: null == accentColor ? _self.accentColor : accentColor // ignore: cast_nullable_to_non_nullable
as int,completedCount: null == completedCount ? _self.completedCount : completedCount // ignore: cast_nullable_to_non_nullable
as int,upcomingCount: null == upcomingCount ? _self.upcomingCount : upcomingCount // ignore: cast_nullable_to_non_nullable
as int,expiresAt: null == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as ZonedDateTime,logoRef: freezed == logoRef ? _self.logoRef : logoRef // ignore: cast_nullable_to_non_nullable
as String?,addressLine: freezed == addressLine ? _self.addressLine : addressLine // ignore: cast_nullable_to_non_nullable
as String?,answeredAt: freezed == answeredAt ? _self.answeredAt : answeredAt // ignore: cast_nullable_to_non_nullable
as ZonedDateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [MergeRequest].
extension MergeRequestPatterns on MergeRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MergeRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MergeRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MergeRequest value)  $default,){
final _that = this;
switch (_that) {
case _MergeRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MergeRequest value)?  $default,){
final _that = this;
switch (_that) {
case _MergeRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  MergeRequestStatus status,  String establishmentId,  String establishmentName,  String initials,  int accentColor,  int completedCount,  int upcomingCount,  ZonedDateTime expiresAt,  String? logoRef,  String? addressLine,  ZonedDateTime? answeredAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MergeRequest() when $default != null:
return $default(_that.id,_that.status,_that.establishmentId,_that.establishmentName,_that.initials,_that.accentColor,_that.completedCount,_that.upcomingCount,_that.expiresAt,_that.logoRef,_that.addressLine,_that.answeredAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  MergeRequestStatus status,  String establishmentId,  String establishmentName,  String initials,  int accentColor,  int completedCount,  int upcomingCount,  ZonedDateTime expiresAt,  String? logoRef,  String? addressLine,  ZonedDateTime? answeredAt)  $default,) {final _that = this;
switch (_that) {
case _MergeRequest():
return $default(_that.id,_that.status,_that.establishmentId,_that.establishmentName,_that.initials,_that.accentColor,_that.completedCount,_that.upcomingCount,_that.expiresAt,_that.logoRef,_that.addressLine,_that.answeredAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  MergeRequestStatus status,  String establishmentId,  String establishmentName,  String initials,  int accentColor,  int completedCount,  int upcomingCount,  ZonedDateTime expiresAt,  String? logoRef,  String? addressLine,  ZonedDateTime? answeredAt)?  $default,) {final _that = this;
switch (_that) {
case _MergeRequest() when $default != null:
return $default(_that.id,_that.status,_that.establishmentId,_that.establishmentName,_that.initials,_that.accentColor,_that.completedCount,_that.upcomingCount,_that.expiresAt,_that.logoRef,_that.addressLine,_that.answeredAt);case _:
  return null;

}
}

}

/// @nodoc


class _MergeRequest implements MergeRequest {
  const _MergeRequest({required this.id, required this.status, required this.establishmentId, required this.establishmentName, required this.initials, required this.accentColor, required this.completedCount, required this.upcomingCount, required this.expiresAt, this.logoRef, this.addressLine, this.answeredAt});
  

@override final  String id;
@override final  MergeRequestStatus status;
@override final  String establishmentId;
@override final  String establishmentName;
/// One or two letters shown while the salon has no logo.
@override final  String initials;
/// The color of the ring around the logo, as 0xAARRGGBB.
@override final  int accentColor;
/// The visits that happened, counted now.
@override final  int completedCount;
/// The appointments still to come, counted now.
@override final  int upcomingCount;
/// Until when she can answer, in the time zone of the salon.
@override final  ZonedDateTime expiresAt;
/// The address of the logo of the salon; null while it has none.
@override final  String? logoRef;
/// Where the salon is: the street and number with the district ("Rua
/// das Acácias, 120 · Centro"), or else the district and the city
/// ("Centro · Santo Antônio da Platina"); null when the salon did not
/// say.
@override final  String? addressLine;
/// When she answered, in the time zone of the salon; null while it waits.
@override final  ZonedDateTime? answeredAt;

/// Create a copy of MergeRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MergeRequestCopyWith<_MergeRequest> get copyWith => __$MergeRequestCopyWithImpl<_MergeRequest>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MergeRequest&&(identical(other.id, id) || other.id == id)&&(identical(other.status, status) || other.status == status)&&(identical(other.establishmentId, establishmentId) || other.establishmentId == establishmentId)&&(identical(other.establishmentName, establishmentName) || other.establishmentName == establishmentName)&&(identical(other.initials, initials) || other.initials == initials)&&(identical(other.accentColor, accentColor) || other.accentColor == accentColor)&&(identical(other.completedCount, completedCount) || other.completedCount == completedCount)&&(identical(other.upcomingCount, upcomingCount) || other.upcomingCount == upcomingCount)&&(identical(other.expiresAt, expiresAt) || other.expiresAt == expiresAt)&&(identical(other.logoRef, logoRef) || other.logoRef == logoRef)&&(identical(other.addressLine, addressLine) || other.addressLine == addressLine)&&(identical(other.answeredAt, answeredAt) || other.answeredAt == answeredAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,status,establishmentId,establishmentName,initials,accentColor,completedCount,upcomingCount,expiresAt,logoRef,addressLine,answeredAt);
}

@override
String toString() {
    return 'MergeRequest(id: $id, status: $status, establishmentId: $establishmentId, establishmentName: $establishmentName, initials: $initials, accentColor: $accentColor, completedCount: $completedCount, upcomingCount: $upcomingCount, expiresAt: $expiresAt, logoRef: $logoRef, addressLine: $addressLine, answeredAt: $answeredAt)';
}


}

/// @nodoc
abstract mixin class _$MergeRequestCopyWith<$Res> implements $MergeRequestCopyWith<$Res> {
  factory _$MergeRequestCopyWith(_MergeRequest value, $Res Function(_MergeRequest) _then) = __$MergeRequestCopyWithImpl;
@override @useResult
$Res call({
 String id, MergeRequestStatus status, String establishmentId, String establishmentName, String initials, int accentColor, int completedCount, int upcomingCount, ZonedDateTime expiresAt, String? logoRef, String? addressLine, ZonedDateTime? answeredAt
});




}
/// @nodoc
class __$MergeRequestCopyWithImpl<$Res>
    implements _$MergeRequestCopyWith<$Res> {
  __$MergeRequestCopyWithImpl(this._self, this._then);

  final _MergeRequest _self;
  final $Res Function(_MergeRequest) _then;

/// Create a copy of MergeRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? status = null,Object? establishmentId = null,Object? establishmentName = null,Object? initials = null,Object? accentColor = null,Object? completedCount = null,Object? upcomingCount = null,Object? expiresAt = null,Object? logoRef = freezed,Object? addressLine = freezed,Object? answeredAt = freezed,}) {
  return _then(_MergeRequest(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as MergeRequestStatus,establishmentId: null == establishmentId ? _self.establishmentId : establishmentId // ignore: cast_nullable_to_non_nullable
as String,establishmentName: null == establishmentName ? _self.establishmentName : establishmentName // ignore: cast_nullable_to_non_nullable
as String,initials: null == initials ? _self.initials : initials // ignore: cast_nullable_to_non_nullable
as String,accentColor: null == accentColor ? _self.accentColor : accentColor // ignore: cast_nullable_to_non_nullable
as int,completedCount: null == completedCount ? _self.completedCount : completedCount // ignore: cast_nullable_to_non_nullable
as int,upcomingCount: null == upcomingCount ? _self.upcomingCount : upcomingCount // ignore: cast_nullable_to_non_nullable
as int,expiresAt: null == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as ZonedDateTime,logoRef: freezed == logoRef ? _self.logoRef : logoRef // ignore: cast_nullable_to_non_nullable
as String?,addressLine: freezed == addressLine ? _self.addressLine : addressLine // ignore: cast_nullable_to_non_nullable
as String?,answeredAt: freezed == answeredAt ? _self.answeredAt : answeredAt // ignore: cast_nullable_to_non_nullable
as ZonedDateTime?,
  ));
}


}

/// @nodoc
mixin _$MergeAnswer {

/// `accepted` or `declined`.
 MergeRequestStatus get status;/// The appointments that moved to her account (only when accepted).
 int get movedAppointments;
/// Create a copy of MergeAnswer
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MergeAnswerCopyWith<MergeAnswer> get copyWith => _$MergeAnswerCopyWithImpl<MergeAnswer>(this as MergeAnswer, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as MergeAnswer;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MergeAnswer&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.movedAppointments, _this.movedAppointments) || other.movedAppointments == _this.movedAppointments));
}


@override
int get hashCode {
  final _this = this as MergeAnswer;
  return Object.hash(runtimeType,_this.status,_this.movedAppointments);
}

@override
String toString() {
  final _this = this as MergeAnswer;
  return 'MergeAnswer(status: ${_this.status}, movedAppointments: ${_this.movedAppointments})';
}


}

/// @nodoc
abstract mixin class $MergeAnswerCopyWith<$Res>  {
  factory $MergeAnswerCopyWith(MergeAnswer value, $Res Function(MergeAnswer) _then) = _$MergeAnswerCopyWithImpl;
@useResult
$Res call({
 MergeRequestStatus status, int movedAppointments
});




}
/// @nodoc
class _$MergeAnswerCopyWithImpl<$Res>
    implements $MergeAnswerCopyWith<$Res> {
  _$MergeAnswerCopyWithImpl(this._self, this._then);

  final MergeAnswer _self;
  final $Res Function(MergeAnswer) _then;

/// Create a copy of MergeAnswer
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? movedAppointments = null,}) {
  return _then(MergeAnswer(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as MergeRequestStatus,movedAppointments: null == movedAppointments ? _self.movedAppointments : movedAppointments // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [MergeAnswer].
extension MergeAnswerPatterns on MergeAnswer {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MergeAnswer value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MergeAnswer() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MergeAnswer value)  $default,){
final _that = this;
switch (_that) {
case _MergeAnswer():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MergeAnswer value)?  $default,){
final _that = this;
switch (_that) {
case _MergeAnswer() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( MergeRequestStatus status,  int movedAppointments)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MergeAnswer() when $default != null:
return $default(_that.status,_that.movedAppointments);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( MergeRequestStatus status,  int movedAppointments)  $default,) {final _that = this;
switch (_that) {
case _MergeAnswer():
return $default(_that.status,_that.movedAppointments);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( MergeRequestStatus status,  int movedAppointments)?  $default,) {final _that = this;
switch (_that) {
case _MergeAnswer() when $default != null:
return $default(_that.status,_that.movedAppointments);case _:
  return null;

}
}

}

/// @nodoc


class _MergeAnswer implements MergeAnswer {
  const _MergeAnswer({required this.status, this.movedAppointments = 0});
  

/// `accepted` or `declined`.
@override final  MergeRequestStatus status;
/// The appointments that moved to her account (only when accepted).
@override@JsonKey() final  int movedAppointments;

/// Create a copy of MergeAnswer
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MergeAnswerCopyWith<_MergeAnswer> get copyWith => __$MergeAnswerCopyWithImpl<_MergeAnswer>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MergeAnswer&&(identical(other.status, status) || other.status == status)&&(identical(other.movedAppointments, movedAppointments) || other.movedAppointments == movedAppointments));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,movedAppointments);
}

@override
String toString() {
    return 'MergeAnswer(status: $status, movedAppointments: $movedAppointments)';
}


}

/// @nodoc
abstract mixin class _$MergeAnswerCopyWith<$Res> implements $MergeAnswerCopyWith<$Res> {
  factory _$MergeAnswerCopyWith(_MergeAnswer value, $Res Function(_MergeAnswer) _then) = __$MergeAnswerCopyWithImpl;
@override @useResult
$Res call({
 MergeRequestStatus status, int movedAppointments
});




}
/// @nodoc
class __$MergeAnswerCopyWithImpl<$Res>
    implements _$MergeAnswerCopyWith<$Res> {
  __$MergeAnswerCopyWithImpl(this._self, this._then);

  final _MergeAnswer _self;
  final $Res Function(_MergeAnswer) _then;

/// Create a copy of MergeAnswer
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? movedAppointments = null,}) {
  return _then(_MergeAnswer(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as MergeRequestStatus,movedAppointments: null == movedAppointments ? _self.movedAppointments : movedAppointments // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
