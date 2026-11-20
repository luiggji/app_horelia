// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'appointment_summary.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AppointmentSummary {

 String get id; String get serviceName;/// When it starts, in the time zone of the place.
 ZonedDateTime get start; String get placeName; AppointmentStatus get status;/// Where the photo of the service is: an asset path or a URL.
 String get imageRef;/// Who attends; null when the client had no preference.
 String? get professionalName;
/// Create a copy of AppointmentSummary
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppointmentSummaryCopyWith<AppointmentSummary> get copyWith => _$AppointmentSummaryCopyWithImpl<AppointmentSummary>(this as AppointmentSummary, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AppointmentSummary;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AppointmentSummary&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.serviceName, _this.serviceName) || other.serviceName == _this.serviceName)&&(identical(other.start, _this.start) || other.start == _this.start)&&(identical(other.placeName, _this.placeName) || other.placeName == _this.placeName)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.imageRef, _this.imageRef) || other.imageRef == _this.imageRef)&&(identical(other.professionalName, _this.professionalName) || other.professionalName == _this.professionalName));
}


@override
int get hashCode {
  final _this = this as AppointmentSummary;
  return Object.hash(runtimeType,_this.id,_this.serviceName,_this.start,_this.placeName,_this.status,_this.imageRef,_this.professionalName);
}

@override
String toString() {
  final _this = this as AppointmentSummary;
  return 'AppointmentSummary(id: ${_this.id}, serviceName: ${_this.serviceName}, start: ${_this.start}, placeName: ${_this.placeName}, status: ${_this.status}, imageRef: ${_this.imageRef}, professionalName: ${_this.professionalName})';
}


}

/// @nodoc
abstract mixin class $AppointmentSummaryCopyWith<$Res>  {
  factory $AppointmentSummaryCopyWith(AppointmentSummary value, $Res Function(AppointmentSummary) _then) = _$AppointmentSummaryCopyWithImpl;
@useResult
$Res call({
 String id, String serviceName, ZonedDateTime start, String placeName, AppointmentStatus status, String imageRef, String? professionalName
});




}
/// @nodoc
class _$AppointmentSummaryCopyWithImpl<$Res>
    implements $AppointmentSummaryCopyWith<$Res> {
  _$AppointmentSummaryCopyWithImpl(this._self, this._then);

  final AppointmentSummary _self;
  final $Res Function(AppointmentSummary) _then;

/// Create a copy of AppointmentSummary
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? serviceName = null,Object? start = null,Object? placeName = null,Object? status = null,Object? imageRef = null,Object? professionalName = freezed,}) {
  return _then(AppointmentSummary(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,serviceName: null == serviceName ? _self.serviceName : serviceName // ignore: cast_nullable_to_non_nullable
as String,start: null == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as ZonedDateTime,placeName: null == placeName ? _self.placeName : placeName // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AppointmentStatus,imageRef: null == imageRef ? _self.imageRef : imageRef // ignore: cast_nullable_to_non_nullable
as String,professionalName: freezed == professionalName ? _self.professionalName : professionalName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [AppointmentSummary].
extension AppointmentSummaryPatterns on AppointmentSummary {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AppointmentSummary value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AppointmentSummary() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AppointmentSummary value)  $default,){
final _that = this;
switch (_that) {
case _AppointmentSummary():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AppointmentSummary value)?  $default,){
final _that = this;
switch (_that) {
case _AppointmentSummary() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String serviceName,  ZonedDateTime start,  String placeName,  AppointmentStatus status,  String imageRef,  String? professionalName)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AppointmentSummary() when $default != null:
return $default(_that.id,_that.serviceName,_that.start,_that.placeName,_that.status,_that.imageRef,_that.professionalName);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String serviceName,  ZonedDateTime start,  String placeName,  AppointmentStatus status,  String imageRef,  String? professionalName)  $default,) {final _that = this;
switch (_that) {
case _AppointmentSummary():
return $default(_that.id,_that.serviceName,_that.start,_that.placeName,_that.status,_that.imageRef,_that.professionalName);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String serviceName,  ZonedDateTime start,  String placeName,  AppointmentStatus status,  String imageRef,  String? professionalName)?  $default,) {final _that = this;
switch (_that) {
case _AppointmentSummary() when $default != null:
return $default(_that.id,_that.serviceName,_that.start,_that.placeName,_that.status,_that.imageRef,_that.professionalName);case _:
  return null;

}
}

}

/// @nodoc


class _AppointmentSummary implements AppointmentSummary {
  const _AppointmentSummary({required this.id, required this.serviceName, required this.start, required this.placeName, required this.status, required this.imageRef, this.professionalName});
  

@override final  String id;
@override final  String serviceName;
/// When it starts, in the time zone of the place.
@override final  ZonedDateTime start;
@override final  String placeName;
@override final  AppointmentStatus status;
/// Where the photo of the service is: an asset path or a URL.
@override final  String imageRef;
/// Who attends; null when the client had no preference.
@override final  String? professionalName;

/// Create a copy of AppointmentSummary
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AppointmentSummaryCopyWith<_AppointmentSummary> get copyWith => __$AppointmentSummaryCopyWithImpl<_AppointmentSummary>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AppointmentSummary&&(identical(other.id, id) || other.id == id)&&(identical(other.serviceName, serviceName) || other.serviceName == serviceName)&&(identical(other.start, start) || other.start == start)&&(identical(other.placeName, placeName) || other.placeName == placeName)&&(identical(other.status, status) || other.status == status)&&(identical(other.imageRef, imageRef) || other.imageRef == imageRef)&&(identical(other.professionalName, professionalName) || other.professionalName == professionalName));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,serviceName,start,placeName,status,imageRef,professionalName);
}

@override
String toString() {
    return 'AppointmentSummary(id: $id, serviceName: $serviceName, start: $start, placeName: $placeName, status: $status, imageRef: $imageRef, professionalName: $professionalName)';
}


}

/// @nodoc
abstract mixin class _$AppointmentSummaryCopyWith<$Res> implements $AppointmentSummaryCopyWith<$Res> {
  factory _$AppointmentSummaryCopyWith(_AppointmentSummary value, $Res Function(_AppointmentSummary) _then) = __$AppointmentSummaryCopyWithImpl;
@override @useResult
$Res call({
 String id, String serviceName, ZonedDateTime start, String placeName, AppointmentStatus status, String imageRef, String? professionalName
});




}
/// @nodoc
class __$AppointmentSummaryCopyWithImpl<$Res>
    implements _$AppointmentSummaryCopyWith<$Res> {
  __$AppointmentSummaryCopyWithImpl(this._self, this._then);

  final _AppointmentSummary _self;
  final $Res Function(_AppointmentSummary) _then;

/// Create a copy of AppointmentSummary
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? serviceName = null,Object? start = null,Object? placeName = null,Object? status = null,Object? imageRef = null,Object? professionalName = freezed,}) {
  return _then(_AppointmentSummary(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,serviceName: null == serviceName ? _self.serviceName : serviceName // ignore: cast_nullable_to_non_nullable
as String,start: null == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as ZonedDateTime,placeName: null == placeName ? _self.placeName : placeName // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AppointmentStatus,imageRef: null == imageRef ? _self.imageRef : imageRef // ignore: cast_nullable_to_non_nullable
as String,professionalName: freezed == professionalName ? _self.professionalName : professionalName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
