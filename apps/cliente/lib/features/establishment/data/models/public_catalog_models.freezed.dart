// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'public_catalog_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PhotoDto {

 String get id; String get path; String? get smallPath;/// Null when the salon wrote none: the app writes one (FR-033).
 String? get description;
/// Create a copy of PhotoDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PhotoDtoCopyWith<PhotoDto> get copyWith => _$PhotoDtoCopyWithImpl<PhotoDto>(this as PhotoDto, _$identity);

  /// Serializes this PhotoDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PhotoDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PhotoDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.path, _this.path) || other.path == _this.path)&&(identical(other.smallPath, _this.smallPath) || other.smallPath == _this.smallPath)&&(identical(other.description, _this.description) || other.description == _this.description));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PhotoDto;
  return Object.hash(runtimeType,_this.id,_this.path,_this.smallPath,_this.description);
}

@override
String toString() {
  final _this = this as PhotoDto;
  return 'PhotoDto(id: ${_this.id}, path: ${_this.path}, smallPath: ${_this.smallPath}, description: ${_this.description})';
}


}

/// @nodoc
abstract mixin class $PhotoDtoCopyWith<$Res>  {
  factory $PhotoDtoCopyWith(PhotoDto value, $Res Function(PhotoDto) _then) = _$PhotoDtoCopyWithImpl;
@useResult
$Res call({
 String id, String path, String? smallPath, String? description
});




}
/// @nodoc
class _$PhotoDtoCopyWithImpl<$Res>
    implements $PhotoDtoCopyWith<$Res> {
  _$PhotoDtoCopyWithImpl(this._self, this._then);

  final PhotoDto _self;
  final $Res Function(PhotoDto) _then;

/// Create a copy of PhotoDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? path = null,Object? smallPath = freezed,Object? description = freezed,}) {
  return _then(PhotoDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,path: null == path ? _self.path : path // ignore: cast_nullable_to_non_nullable
as String,smallPath: freezed == smallPath ? _self.smallPath : smallPath // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [PhotoDto].
extension PhotoDtoPatterns on PhotoDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PhotoDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PhotoDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PhotoDto value)  $default,){
final _that = this;
switch (_that) {
case _PhotoDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PhotoDto value)?  $default,){
final _that = this;
switch (_that) {
case _PhotoDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String path,  String? smallPath,  String? description)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PhotoDto() when $default != null:
return $default(_that.id,_that.path,_that.smallPath,_that.description);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String path,  String? smallPath,  String? description)  $default,) {final _that = this;
switch (_that) {
case _PhotoDto():
return $default(_that.id,_that.path,_that.smallPath,_that.description);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String path,  String? smallPath,  String? description)?  $default,) {final _that = this;
switch (_that) {
case _PhotoDto() when $default != null:
return $default(_that.id,_that.path,_that.smallPath,_that.description);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PhotoDto implements PhotoDto {
  const _PhotoDto({required this.id, required this.path, this.smallPath, this.description});
  factory _PhotoDto.fromJson(Map<String, dynamic> json) => _$PhotoDtoFromJson(json);

@override final  String id;
@override final  String path;
@override final  String? smallPath;
/// Null when the salon wrote none: the app writes one (FR-033).
@override final  String? description;

/// Create a copy of PhotoDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PhotoDtoCopyWith<_PhotoDto> get copyWith => __$PhotoDtoCopyWithImpl<_PhotoDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PhotoDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PhotoDto&&(identical(other.id, id) || other.id == id)&&(identical(other.path, path) || other.path == path)&&(identical(other.smallPath, smallPath) || other.smallPath == smallPath)&&(identical(other.description, description) || other.description == description));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,path,smallPath,description);
}

@override
String toString() {
    return 'PhotoDto(id: $id, path: $path, smallPath: $smallPath, description: $description)';
}


}

/// @nodoc
abstract mixin class _$PhotoDtoCopyWith<$Res> implements $PhotoDtoCopyWith<$Res> {
  factory _$PhotoDtoCopyWith(_PhotoDto value, $Res Function(_PhotoDto) _then) = __$PhotoDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String path, String? smallPath, String? description
});




}
/// @nodoc
class __$PhotoDtoCopyWithImpl<$Res>
    implements _$PhotoDtoCopyWith<$Res> {
  __$PhotoDtoCopyWithImpl(this._self, this._then);

  final _PhotoDto _self;
  final $Res Function(_PhotoDto) _then;

/// Create a copy of PhotoDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? path = null,Object? smallPath = freezed,Object? description = freezed,}) {
  return _then(_PhotoDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,path: null == path ? _self.path : path // ignore: cast_nullable_to_non_nullable
as String,smallPath: freezed == smallPath ? _self.smallPath : smallPath // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$OpenRangeDto {

 int get startMinute; int get endMinute;
/// Create a copy of OpenRangeDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OpenRangeDtoCopyWith<OpenRangeDto> get copyWith => _$OpenRangeDtoCopyWithImpl<OpenRangeDto>(this as OpenRangeDto, _$identity);

  /// Serializes this OpenRangeDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as OpenRangeDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OpenRangeDto&&(identical(other.startMinute, _this.startMinute) || other.startMinute == _this.startMinute)&&(identical(other.endMinute, _this.endMinute) || other.endMinute == _this.endMinute));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as OpenRangeDto;
  return Object.hash(runtimeType,_this.startMinute,_this.endMinute);
}

@override
String toString() {
  final _this = this as OpenRangeDto;
  return 'OpenRangeDto(startMinute: ${_this.startMinute}, endMinute: ${_this.endMinute})';
}


}

/// @nodoc
abstract mixin class $OpenRangeDtoCopyWith<$Res>  {
  factory $OpenRangeDtoCopyWith(OpenRangeDto value, $Res Function(OpenRangeDto) _then) = _$OpenRangeDtoCopyWithImpl;
@useResult
$Res call({
 int startMinute, int endMinute
});




}
/// @nodoc
class _$OpenRangeDtoCopyWithImpl<$Res>
    implements $OpenRangeDtoCopyWith<$Res> {
  _$OpenRangeDtoCopyWithImpl(this._self, this._then);

  final OpenRangeDto _self;
  final $Res Function(OpenRangeDto) _then;

/// Create a copy of OpenRangeDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? startMinute = null,Object? endMinute = null,}) {
  return _then(OpenRangeDto(
startMinute: null == startMinute ? _self.startMinute : startMinute // ignore: cast_nullable_to_non_nullable
as int,endMinute: null == endMinute ? _self.endMinute : endMinute // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [OpenRangeDto].
extension OpenRangeDtoPatterns on OpenRangeDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OpenRangeDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OpenRangeDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OpenRangeDto value)  $default,){
final _that = this;
switch (_that) {
case _OpenRangeDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OpenRangeDto value)?  $default,){
final _that = this;
switch (_that) {
case _OpenRangeDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int startMinute,  int endMinute)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OpenRangeDto() when $default != null:
return $default(_that.startMinute,_that.endMinute);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int startMinute,  int endMinute)  $default,) {final _that = this;
switch (_that) {
case _OpenRangeDto():
return $default(_that.startMinute,_that.endMinute);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int startMinute,  int endMinute)?  $default,) {final _that = this;
switch (_that) {
case _OpenRangeDto() when $default != null:
return $default(_that.startMinute,_that.endMinute);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _OpenRangeDto implements OpenRangeDto {
  const _OpenRangeDto({required this.startMinute, required this.endMinute});
  factory _OpenRangeDto.fromJson(Map<String, dynamic> json) => _$OpenRangeDtoFromJson(json);

@override final  int startMinute;
@override final  int endMinute;

/// Create a copy of OpenRangeDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OpenRangeDtoCopyWith<_OpenRangeDto> get copyWith => __$OpenRangeDtoCopyWithImpl<_OpenRangeDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$OpenRangeDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OpenRangeDto&&(identical(other.startMinute, startMinute) || other.startMinute == startMinute)&&(identical(other.endMinute, endMinute) || other.endMinute == endMinute));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,startMinute,endMinute);
}

@override
String toString() {
    return 'OpenRangeDto(startMinute: $startMinute, endMinute: $endMinute)';
}


}

/// @nodoc
abstract mixin class _$OpenRangeDtoCopyWith<$Res> implements $OpenRangeDtoCopyWith<$Res> {
  factory _$OpenRangeDtoCopyWith(_OpenRangeDto value, $Res Function(_OpenRangeDto) _then) = __$OpenRangeDtoCopyWithImpl;
@override @useResult
$Res call({
 int startMinute, int endMinute
});




}
/// @nodoc
class __$OpenRangeDtoCopyWithImpl<$Res>
    implements _$OpenRangeDtoCopyWith<$Res> {
  __$OpenRangeDtoCopyWithImpl(this._self, this._then);

  final _OpenRangeDto _self;
  final $Res Function(_OpenRangeDto) _then;

/// Create a copy of OpenRangeDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? startMinute = null,Object? endMinute = null,}) {
  return _then(_OpenRangeDto(
startMinute: null == startMinute ? _self.startMinute : startMinute // ignore: cast_nullable_to_non_nullable
as int,endMinute: null == endMinute ? _self.endMinute : endMinute // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$DayHoursDto {

 int get weekday; List<OpenRangeDto> get ranges;
/// Create a copy of DayHoursDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DayHoursDtoCopyWith<DayHoursDto> get copyWith => _$DayHoursDtoCopyWithImpl<DayHoursDto>(this as DayHoursDto, _$identity);

  /// Serializes this DayHoursDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DayHoursDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DayHoursDto&&(identical(other.weekday, _this.weekday) || other.weekday == _this.weekday)&&const DeepCollectionEquality().equals(other.ranges, _this.ranges));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DayHoursDto;
  return Object.hash(runtimeType,_this.weekday,const DeepCollectionEquality().hash(_this.ranges));
}

@override
String toString() {
  final _this = this as DayHoursDto;
  return 'DayHoursDto(weekday: ${_this.weekday}, ranges: ${_this.ranges})';
}


}

/// @nodoc
abstract mixin class $DayHoursDtoCopyWith<$Res>  {
  factory $DayHoursDtoCopyWith(DayHoursDto value, $Res Function(DayHoursDto) _then) = _$DayHoursDtoCopyWithImpl;
@useResult
$Res call({
 int weekday, List<OpenRangeDto> ranges
});




}
/// @nodoc
class _$DayHoursDtoCopyWithImpl<$Res>
    implements $DayHoursDtoCopyWith<$Res> {
  _$DayHoursDtoCopyWithImpl(this._self, this._then);

  final DayHoursDto _self;
  final $Res Function(DayHoursDto) _then;

/// Create a copy of DayHoursDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? weekday = null,Object? ranges = null,}) {
  return _then(DayHoursDto(
weekday: null == weekday ? _self.weekday : weekday // ignore: cast_nullable_to_non_nullable
as int,ranges: null == ranges ? _self.ranges : ranges // ignore: cast_nullable_to_non_nullable
as List<OpenRangeDto>,
  ));
}

}


/// Adds pattern-matching-related methods to [DayHoursDto].
extension DayHoursDtoPatterns on DayHoursDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DayHoursDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DayHoursDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DayHoursDto value)  $default,){
final _that = this;
switch (_that) {
case _DayHoursDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DayHoursDto value)?  $default,){
final _that = this;
switch (_that) {
case _DayHoursDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int weekday,  List<OpenRangeDto> ranges)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DayHoursDto() when $default != null:
return $default(_that.weekday,_that.ranges);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int weekday,  List<OpenRangeDto> ranges)  $default,) {final _that = this;
switch (_that) {
case _DayHoursDto():
return $default(_that.weekday,_that.ranges);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int weekday,  List<OpenRangeDto> ranges)?  $default,) {final _that = this;
switch (_that) {
case _DayHoursDto() when $default != null:
return $default(_that.weekday,_that.ranges);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DayHoursDto implements DayHoursDto {
  const _DayHoursDto({required this.weekday,  List<OpenRangeDto> ranges = const <OpenRangeDto>[]}): _ranges = ranges;
  factory _DayHoursDto.fromJson(Map<String, dynamic> json) => _$DayHoursDtoFromJson(json);

@override final  int weekday;
 final  List<OpenRangeDto> _ranges;
@override@JsonKey() List<OpenRangeDto> get ranges {
  if (_ranges is EqualUnmodifiableListView) return _ranges;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_ranges);
}


/// Create a copy of DayHoursDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DayHoursDtoCopyWith<_DayHoursDto> get copyWith => __$DayHoursDtoCopyWithImpl<_DayHoursDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DayHoursDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DayHoursDto&&(identical(other.weekday, weekday) || other.weekday == weekday)&&const DeepCollectionEquality().equals(other.ranges, _ranges));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,weekday,const DeepCollectionEquality().hash(_ranges));
}

@override
String toString() {
    return 'DayHoursDto(weekday: $weekday, ranges: $ranges)';
}


}

/// @nodoc
abstract mixin class _$DayHoursDtoCopyWith<$Res> implements $DayHoursDtoCopyWith<$Res> {
  factory _$DayHoursDtoCopyWith(_DayHoursDto value, $Res Function(_DayHoursDto) _then) = __$DayHoursDtoCopyWithImpl;
@override @useResult
$Res call({
 int weekday, List<OpenRangeDto> ranges
});




}
/// @nodoc
class __$DayHoursDtoCopyWithImpl<$Res>
    implements _$DayHoursDtoCopyWith<$Res> {
  __$DayHoursDtoCopyWithImpl(this._self, this._then);

  final _DayHoursDto _self;
  final $Res Function(_DayHoursDto) _then;

/// Create a copy of DayHoursDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? weekday = null,Object? ranges = null,}) {
  return _then(_DayHoursDto(
weekday: null == weekday ? _self.weekday : weekday // ignore: cast_nullable_to_non_nullable
as int,ranges: null == ranges ? _self._ranges : ranges // ignore: cast_nullable_to_non_nullable
as List<OpenRangeDto>,
  ));
}


}


/// @nodoc
mixin _$PublicPlaceDto {

 String get id; String get slug; String get name; String get kind;/// Null while the salon has no point on the map yet: the database
/// accepts it (spec 010, P1-A), and the profile opens without it.
 double? get latitude; double? get longitude; String? get district; String? get city; String? get state; int? get distanceMeters; PhotoDto? get cover; String? get accentColor; String? get initials; List<String> get nicheCodes; List<String> get nicheNames; int? get minPriceCents; bool get goesToClient; double? get rating; int get reviewCount; String? get nextFreeSlot;/// Whether the account of the session saved the place; always false
/// for a guest (spec 007, contracts/rpc-cliente.md).
 bool get isFavorite; String? get tagline; String? get description; String? get instagramHandle; String? get whatsappE164; List<String> get amenities; List<String> get paymentMethods; String? get timezone; String? get postalCode; String? get street; String? get streetNumber; String? get addressComplement; PhotoDto? get logo; List<PhotoDto> get photos; List<DayHoursDto> get weekHours;/// Local days, `YYYY-MM-DD`.
 List<String> get closedDays; bool get hasVisibleServices; int? get freeCancelHours; int? get lateToleranceMinutes;/// Whether the salon takes "sem preferência" (spec 005, R19).
 bool get acceptsNoPreference;
/// Create a copy of PublicPlaceDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PublicPlaceDtoCopyWith<PublicPlaceDto> get copyWith => _$PublicPlaceDtoCopyWithImpl<PublicPlaceDto>(this as PublicPlaceDto, _$identity);

  /// Serializes this PublicPlaceDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PublicPlaceDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PublicPlaceDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.slug, _this.slug) || other.slug == _this.slug)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.latitude, _this.latitude) || other.latitude == _this.latitude)&&(identical(other.longitude, _this.longitude) || other.longitude == _this.longitude)&&(identical(other.district, _this.district) || other.district == _this.district)&&(identical(other.city, _this.city) || other.city == _this.city)&&(identical(other.state, _this.state) || other.state == _this.state)&&(identical(other.distanceMeters, _this.distanceMeters) || other.distanceMeters == _this.distanceMeters)&&(identical(other.cover, _this.cover) || other.cover == _this.cover)&&(identical(other.accentColor, _this.accentColor) || other.accentColor == _this.accentColor)&&(identical(other.initials, _this.initials) || other.initials == _this.initials)&&const DeepCollectionEquality().equals(other.nicheCodes, _this.nicheCodes)&&const DeepCollectionEquality().equals(other.nicheNames, _this.nicheNames)&&(identical(other.minPriceCents, _this.minPriceCents) || other.minPriceCents == _this.minPriceCents)&&(identical(other.goesToClient, _this.goesToClient) || other.goesToClient == _this.goesToClient)&&(identical(other.rating, _this.rating) || other.rating == _this.rating)&&(identical(other.reviewCount, _this.reviewCount) || other.reviewCount == _this.reviewCount)&&(identical(other.nextFreeSlot, _this.nextFreeSlot) || other.nextFreeSlot == _this.nextFreeSlot)&&(identical(other.isFavorite, _this.isFavorite) || other.isFavorite == _this.isFavorite)&&(identical(other.tagline, _this.tagline) || other.tagline == _this.tagline)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.instagramHandle, _this.instagramHandle) || other.instagramHandle == _this.instagramHandle)&&(identical(other.whatsappE164, _this.whatsappE164) || other.whatsappE164 == _this.whatsappE164)&&const DeepCollectionEquality().equals(other.amenities, _this.amenities)&&const DeepCollectionEquality().equals(other.paymentMethods, _this.paymentMethods)&&(identical(other.timezone, _this.timezone) || other.timezone == _this.timezone)&&(identical(other.postalCode, _this.postalCode) || other.postalCode == _this.postalCode)&&(identical(other.street, _this.street) || other.street == _this.street)&&(identical(other.streetNumber, _this.streetNumber) || other.streetNumber == _this.streetNumber)&&(identical(other.addressComplement, _this.addressComplement) || other.addressComplement == _this.addressComplement)&&(identical(other.logo, _this.logo) || other.logo == _this.logo)&&const DeepCollectionEquality().equals(other.photos, _this.photos)&&const DeepCollectionEquality().equals(other.weekHours, _this.weekHours)&&const DeepCollectionEquality().equals(other.closedDays, _this.closedDays)&&(identical(other.hasVisibleServices, _this.hasVisibleServices) || other.hasVisibleServices == _this.hasVisibleServices)&&(identical(other.freeCancelHours, _this.freeCancelHours) || other.freeCancelHours == _this.freeCancelHours)&&(identical(other.lateToleranceMinutes, _this.lateToleranceMinutes) || other.lateToleranceMinutes == _this.lateToleranceMinutes)&&(identical(other.acceptsNoPreference, _this.acceptsNoPreference) || other.acceptsNoPreference == _this.acceptsNoPreference));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PublicPlaceDto;
  return Object.hashAll([runtimeType,_this.id,_this.slug,_this.name,_this.kind,_this.latitude,_this.longitude,_this.district,_this.city,_this.state,_this.distanceMeters,_this.cover,_this.accentColor,_this.initials,const DeepCollectionEquality().hash(_this.nicheCodes),const DeepCollectionEquality().hash(_this.nicheNames),_this.minPriceCents,_this.goesToClient,_this.rating,_this.reviewCount,_this.nextFreeSlot,_this.isFavorite,_this.tagline,_this.description,_this.instagramHandle,_this.whatsappE164,const DeepCollectionEquality().hash(_this.amenities),const DeepCollectionEquality().hash(_this.paymentMethods),_this.timezone,_this.postalCode,_this.street,_this.streetNumber,_this.addressComplement,_this.logo,const DeepCollectionEquality().hash(_this.photos),const DeepCollectionEquality().hash(_this.weekHours),const DeepCollectionEquality().hash(_this.closedDays),_this.hasVisibleServices,_this.freeCancelHours,_this.lateToleranceMinutes,_this.acceptsNoPreference]);
}

@override
String toString() {
  final _this = this as PublicPlaceDto;
  return 'PublicPlaceDto(id: ${_this.id}, slug: ${_this.slug}, name: ${_this.name}, kind: ${_this.kind}, latitude: ${_this.latitude}, longitude: ${_this.longitude}, district: ${_this.district}, city: ${_this.city}, state: ${_this.state}, distanceMeters: ${_this.distanceMeters}, cover: ${_this.cover}, accentColor: ${_this.accentColor}, initials: ${_this.initials}, nicheCodes: ${_this.nicheCodes}, nicheNames: ${_this.nicheNames}, minPriceCents: ${_this.minPriceCents}, goesToClient: ${_this.goesToClient}, rating: ${_this.rating}, reviewCount: ${_this.reviewCount}, nextFreeSlot: ${_this.nextFreeSlot}, isFavorite: ${_this.isFavorite}, tagline: ${_this.tagline}, description: ${_this.description}, instagramHandle: ${_this.instagramHandle}, whatsappE164: ${_this.whatsappE164}, amenities: ${_this.amenities}, paymentMethods: ${_this.paymentMethods}, timezone: ${_this.timezone}, postalCode: ${_this.postalCode}, street: ${_this.street}, streetNumber: ${_this.streetNumber}, addressComplement: ${_this.addressComplement}, logo: ${_this.logo}, photos: ${_this.photos}, weekHours: ${_this.weekHours}, closedDays: ${_this.closedDays}, hasVisibleServices: ${_this.hasVisibleServices}, freeCancelHours: ${_this.freeCancelHours}, lateToleranceMinutes: ${_this.lateToleranceMinutes}, acceptsNoPreference: ${_this.acceptsNoPreference})';
}


}

/// @nodoc
abstract mixin class $PublicPlaceDtoCopyWith<$Res>  {
  factory $PublicPlaceDtoCopyWith(PublicPlaceDto value, $Res Function(PublicPlaceDto) _then) = _$PublicPlaceDtoCopyWithImpl;
@useResult
$Res call({
 String id, String slug, String name, String kind, double? latitude, double? longitude, String? district, String? city, String? state, int? distanceMeters, PhotoDto? cover, String? accentColor, String? initials, List<String> nicheCodes, List<String> nicheNames, int? minPriceCents, bool goesToClient, double? rating, int reviewCount, String? nextFreeSlot, bool isFavorite, String? tagline, String? description, String? instagramHandle, String? whatsappE164, List<String> amenities, List<String> paymentMethods, String? timezone, String? postalCode, String? street, String? streetNumber, String? addressComplement, PhotoDto? logo, List<PhotoDto> photos, List<DayHoursDto> weekHours, List<String> closedDays, bool hasVisibleServices, int? freeCancelHours, int? lateToleranceMinutes, bool acceptsNoPreference
});


$PhotoDtoCopyWith<$Res>? get cover;$PhotoDtoCopyWith<$Res>? get logo;

}
/// @nodoc
class _$PublicPlaceDtoCopyWithImpl<$Res>
    implements $PublicPlaceDtoCopyWith<$Res> {
  _$PublicPlaceDtoCopyWithImpl(this._self, this._then);

  final PublicPlaceDto _self;
  final $Res Function(PublicPlaceDto) _then;

/// Create a copy of PublicPlaceDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? slug = null,Object? name = null,Object? kind = null,Object? latitude = freezed,Object? longitude = freezed,Object? district = freezed,Object? city = freezed,Object? state = freezed,Object? distanceMeters = freezed,Object? cover = freezed,Object? accentColor = freezed,Object? initials = freezed,Object? nicheCodes = null,Object? nicheNames = null,Object? minPriceCents = freezed,Object? goesToClient = null,Object? rating = freezed,Object? reviewCount = null,Object? nextFreeSlot = freezed,Object? isFavorite = null,Object? tagline = freezed,Object? description = freezed,Object? instagramHandle = freezed,Object? whatsappE164 = freezed,Object? amenities = null,Object? paymentMethods = null,Object? timezone = freezed,Object? postalCode = freezed,Object? street = freezed,Object? streetNumber = freezed,Object? addressComplement = freezed,Object? logo = freezed,Object? photos = null,Object? weekHours = null,Object? closedDays = null,Object? hasVisibleServices = null,Object? freeCancelHours = freezed,Object? lateToleranceMinutes = freezed,Object? acceptsNoPreference = null,}) {
  return _then(PublicPlaceDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as String,latitude: freezed == latitude ? _self.latitude : latitude // ignore: cast_nullable_to_non_nullable
as double?,longitude: freezed == longitude ? _self.longitude : longitude // ignore: cast_nullable_to_non_nullable
as double?,district: freezed == district ? _self.district : district // ignore: cast_nullable_to_non_nullable
as String?,city: freezed == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String?,state: freezed == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as String?,distanceMeters: freezed == distanceMeters ? _self.distanceMeters : distanceMeters // ignore: cast_nullable_to_non_nullable
as int?,cover: freezed == cover ? _self.cover : cover // ignore: cast_nullable_to_non_nullable
as PhotoDto?,accentColor: freezed == accentColor ? _self.accentColor : accentColor // ignore: cast_nullable_to_non_nullable
as String?,initials: freezed == initials ? _self.initials : initials // ignore: cast_nullable_to_non_nullable
as String?,nicheCodes: null == nicheCodes ? _self.nicheCodes : nicheCodes // ignore: cast_nullable_to_non_nullable
as List<String>,nicheNames: null == nicheNames ? _self.nicheNames : nicheNames // ignore: cast_nullable_to_non_nullable
as List<String>,minPriceCents: freezed == minPriceCents ? _self.minPriceCents : minPriceCents // ignore: cast_nullable_to_non_nullable
as int?,goesToClient: null == goesToClient ? _self.goesToClient : goesToClient // ignore: cast_nullable_to_non_nullable
as bool,rating: freezed == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as double?,reviewCount: null == reviewCount ? _self.reviewCount : reviewCount // ignore: cast_nullable_to_non_nullable
as int,nextFreeSlot: freezed == nextFreeSlot ? _self.nextFreeSlot : nextFreeSlot // ignore: cast_nullable_to_non_nullable
as String?,isFavorite: null == isFavorite ? _self.isFavorite : isFavorite // ignore: cast_nullable_to_non_nullable
as bool,tagline: freezed == tagline ? _self.tagline : tagline // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,instagramHandle: freezed == instagramHandle ? _self.instagramHandle : instagramHandle // ignore: cast_nullable_to_non_nullable
as String?,whatsappE164: freezed == whatsappE164 ? _self.whatsappE164 : whatsappE164 // ignore: cast_nullable_to_non_nullable
as String?,amenities: null == amenities ? _self.amenities : amenities // ignore: cast_nullable_to_non_nullable
as List<String>,paymentMethods: null == paymentMethods ? _self.paymentMethods : paymentMethods // ignore: cast_nullable_to_non_nullable
as List<String>,timezone: freezed == timezone ? _self.timezone : timezone // ignore: cast_nullable_to_non_nullable
as String?,postalCode: freezed == postalCode ? _self.postalCode : postalCode // ignore: cast_nullable_to_non_nullable
as String?,street: freezed == street ? _self.street : street // ignore: cast_nullable_to_non_nullable
as String?,streetNumber: freezed == streetNumber ? _self.streetNumber : streetNumber // ignore: cast_nullable_to_non_nullable
as String?,addressComplement: freezed == addressComplement ? _self.addressComplement : addressComplement // ignore: cast_nullable_to_non_nullable
as String?,logo: freezed == logo ? _self.logo : logo // ignore: cast_nullable_to_non_nullable
as PhotoDto?,photos: null == photos ? _self.photos : photos // ignore: cast_nullable_to_non_nullable
as List<PhotoDto>,weekHours: null == weekHours ? _self.weekHours : weekHours // ignore: cast_nullable_to_non_nullable
as List<DayHoursDto>,closedDays: null == closedDays ? _self.closedDays : closedDays // ignore: cast_nullable_to_non_nullable
as List<String>,hasVisibleServices: null == hasVisibleServices ? _self.hasVisibleServices : hasVisibleServices // ignore: cast_nullable_to_non_nullable
as bool,freeCancelHours: freezed == freeCancelHours ? _self.freeCancelHours : freeCancelHours // ignore: cast_nullable_to_non_nullable
as int?,lateToleranceMinutes: freezed == lateToleranceMinutes ? _self.lateToleranceMinutes : lateToleranceMinutes // ignore: cast_nullable_to_non_nullable
as int?,acceptsNoPreference: null == acceptsNoPreference ? _self.acceptsNoPreference : acceptsNoPreference // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of PublicPlaceDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PhotoDtoCopyWith<$Res>? get cover {
    if (_self.cover == null) {
    return null;
  }

  return $PhotoDtoCopyWith<$Res>(_self.cover!, (value) {
    return _then(_self.copyWith(cover: value));
  });
}/// Create a copy of PublicPlaceDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PhotoDtoCopyWith<$Res>? get logo {
    if (_self.logo == null) {
    return null;
  }

  return $PhotoDtoCopyWith<$Res>(_self.logo!, (value) {
    return _then(_self.copyWith(logo: value));
  });
}
}


/// Adds pattern-matching-related methods to [PublicPlaceDto].
extension PublicPlaceDtoPatterns on PublicPlaceDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PublicPlaceDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PublicPlaceDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PublicPlaceDto value)  $default,){
final _that = this;
switch (_that) {
case _PublicPlaceDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PublicPlaceDto value)?  $default,){
final _that = this;
switch (_that) {
case _PublicPlaceDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String slug,  String name,  String kind,  double? latitude,  double? longitude,  String? district,  String? city,  String? state,  int? distanceMeters,  PhotoDto? cover,  String? accentColor,  String? initials,  List<String> nicheCodes,  List<String> nicheNames,  int? minPriceCents,  bool goesToClient,  double? rating,  int reviewCount,  String? nextFreeSlot,  bool isFavorite,  String? tagline,  String? description,  String? instagramHandle,  String? whatsappE164,  List<String> amenities,  List<String> paymentMethods,  String? timezone,  String? postalCode,  String? street,  String? streetNumber,  String? addressComplement,  PhotoDto? logo,  List<PhotoDto> photos,  List<DayHoursDto> weekHours,  List<String> closedDays,  bool hasVisibleServices,  int? freeCancelHours,  int? lateToleranceMinutes,  bool acceptsNoPreference)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PublicPlaceDto() when $default != null:
return $default(_that.id,_that.slug,_that.name,_that.kind,_that.latitude,_that.longitude,_that.district,_that.city,_that.state,_that.distanceMeters,_that.cover,_that.accentColor,_that.initials,_that.nicheCodes,_that.nicheNames,_that.minPriceCents,_that.goesToClient,_that.rating,_that.reviewCount,_that.nextFreeSlot,_that.isFavorite,_that.tagline,_that.description,_that.instagramHandle,_that.whatsappE164,_that.amenities,_that.paymentMethods,_that.timezone,_that.postalCode,_that.street,_that.streetNumber,_that.addressComplement,_that.logo,_that.photos,_that.weekHours,_that.closedDays,_that.hasVisibleServices,_that.freeCancelHours,_that.lateToleranceMinutes,_that.acceptsNoPreference);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String slug,  String name,  String kind,  double? latitude,  double? longitude,  String? district,  String? city,  String? state,  int? distanceMeters,  PhotoDto? cover,  String? accentColor,  String? initials,  List<String> nicheCodes,  List<String> nicheNames,  int? minPriceCents,  bool goesToClient,  double? rating,  int reviewCount,  String? nextFreeSlot,  bool isFavorite,  String? tagline,  String? description,  String? instagramHandle,  String? whatsappE164,  List<String> amenities,  List<String> paymentMethods,  String? timezone,  String? postalCode,  String? street,  String? streetNumber,  String? addressComplement,  PhotoDto? logo,  List<PhotoDto> photos,  List<DayHoursDto> weekHours,  List<String> closedDays,  bool hasVisibleServices,  int? freeCancelHours,  int? lateToleranceMinutes,  bool acceptsNoPreference)  $default,) {final _that = this;
switch (_that) {
case _PublicPlaceDto():
return $default(_that.id,_that.slug,_that.name,_that.kind,_that.latitude,_that.longitude,_that.district,_that.city,_that.state,_that.distanceMeters,_that.cover,_that.accentColor,_that.initials,_that.nicheCodes,_that.nicheNames,_that.minPriceCents,_that.goesToClient,_that.rating,_that.reviewCount,_that.nextFreeSlot,_that.isFavorite,_that.tagline,_that.description,_that.instagramHandle,_that.whatsappE164,_that.amenities,_that.paymentMethods,_that.timezone,_that.postalCode,_that.street,_that.streetNumber,_that.addressComplement,_that.logo,_that.photos,_that.weekHours,_that.closedDays,_that.hasVisibleServices,_that.freeCancelHours,_that.lateToleranceMinutes,_that.acceptsNoPreference);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String slug,  String name,  String kind,  double? latitude,  double? longitude,  String? district,  String? city,  String? state,  int? distanceMeters,  PhotoDto? cover,  String? accentColor,  String? initials,  List<String> nicheCodes,  List<String> nicheNames,  int? minPriceCents,  bool goesToClient,  double? rating,  int reviewCount,  String? nextFreeSlot,  bool isFavorite,  String? tagline,  String? description,  String? instagramHandle,  String? whatsappE164,  List<String> amenities,  List<String> paymentMethods,  String? timezone,  String? postalCode,  String? street,  String? streetNumber,  String? addressComplement,  PhotoDto? logo,  List<PhotoDto> photos,  List<DayHoursDto> weekHours,  List<String> closedDays,  bool hasVisibleServices,  int? freeCancelHours,  int? lateToleranceMinutes,  bool acceptsNoPreference)?  $default,) {final _that = this;
switch (_that) {
case _PublicPlaceDto() when $default != null:
return $default(_that.id,_that.slug,_that.name,_that.kind,_that.latitude,_that.longitude,_that.district,_that.city,_that.state,_that.distanceMeters,_that.cover,_that.accentColor,_that.initials,_that.nicheCodes,_that.nicheNames,_that.minPriceCents,_that.goesToClient,_that.rating,_that.reviewCount,_that.nextFreeSlot,_that.isFavorite,_that.tagline,_that.description,_that.instagramHandle,_that.whatsappE164,_that.amenities,_that.paymentMethods,_that.timezone,_that.postalCode,_that.street,_that.streetNumber,_that.addressComplement,_that.logo,_that.photos,_that.weekHours,_that.closedDays,_that.hasVisibleServices,_that.freeCancelHours,_that.lateToleranceMinutes,_that.acceptsNoPreference);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PublicPlaceDto implements PublicPlaceDto {
  const _PublicPlaceDto({required this.id, required this.slug, required this.name, required this.kind, this.latitude, this.longitude, this.district, this.city, this.state, this.distanceMeters, this.cover, this.accentColor, this.initials,  List<String> nicheCodes = const <String>[],  List<String> nicheNames = const <String>[], this.minPriceCents, this.goesToClient = false, this.rating, this.reviewCount = 0, this.nextFreeSlot, this.isFavorite = false, this.tagline, this.description, this.instagramHandle, this.whatsappE164,  List<String> amenities = const <String>[],  List<String> paymentMethods = const <String>[], this.timezone, this.postalCode, this.street, this.streetNumber, this.addressComplement, this.logo,  List<PhotoDto> photos = const <PhotoDto>[],  List<DayHoursDto> weekHours = const <DayHoursDto>[],  List<String> closedDays = const <String>[], this.hasVisibleServices = true, this.freeCancelHours, this.lateToleranceMinutes, this.acceptsNoPreference = true}): _nicheCodes = nicheCodes,_nicheNames = nicheNames,_amenities = amenities,_paymentMethods = paymentMethods,_photos = photos,_weekHours = weekHours,_closedDays = closedDays;
  factory _PublicPlaceDto.fromJson(Map<String, dynamic> json) => _$PublicPlaceDtoFromJson(json);

@override final  String id;
@override final  String slug;
@override final  String name;
@override final  String kind;
/// Null while the salon has no point on the map yet: the database
/// accepts it (spec 010, P1-A), and the profile opens without it.
@override final  double? latitude;
@override final  double? longitude;
@override final  String? district;
@override final  String? city;
@override final  String? state;
@override final  int? distanceMeters;
@override final  PhotoDto? cover;
@override final  String? accentColor;
@override final  String? initials;
 final  List<String> _nicheCodes;
@override@JsonKey() List<String> get nicheCodes {
  if (_nicheCodes is EqualUnmodifiableListView) return _nicheCodes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_nicheCodes);
}

 final  List<String> _nicheNames;
@override@JsonKey() List<String> get nicheNames {
  if (_nicheNames is EqualUnmodifiableListView) return _nicheNames;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_nicheNames);
}

@override final  int? minPriceCents;
@override@JsonKey() final  bool goesToClient;
@override final  double? rating;
@override@JsonKey() final  int reviewCount;
@override final  String? nextFreeSlot;
/// Whether the account of the session saved the place; always false
/// for a guest (spec 007, contracts/rpc-cliente.md).
@override@JsonKey() final  bool isFavorite;
@override final  String? tagline;
@override final  String? description;
@override final  String? instagramHandle;
@override final  String? whatsappE164;
 final  List<String> _amenities;
@override@JsonKey() List<String> get amenities {
  if (_amenities is EqualUnmodifiableListView) return _amenities;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_amenities);
}

 final  List<String> _paymentMethods;
@override@JsonKey() List<String> get paymentMethods {
  if (_paymentMethods is EqualUnmodifiableListView) return _paymentMethods;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_paymentMethods);
}

@override final  String? timezone;
@override final  String? postalCode;
@override final  String? street;
@override final  String? streetNumber;
@override final  String? addressComplement;
@override final  PhotoDto? logo;
 final  List<PhotoDto> _photos;
@override@JsonKey() List<PhotoDto> get photos {
  if (_photos is EqualUnmodifiableListView) return _photos;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_photos);
}

 final  List<DayHoursDto> _weekHours;
@override@JsonKey() List<DayHoursDto> get weekHours {
  if (_weekHours is EqualUnmodifiableListView) return _weekHours;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_weekHours);
}

/// Local days, `YYYY-MM-DD`.
 final  List<String> _closedDays;
/// Local days, `YYYY-MM-DD`.
@override@JsonKey() List<String> get closedDays {
  if (_closedDays is EqualUnmodifiableListView) return _closedDays;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_closedDays);
}

@override@JsonKey() final  bool hasVisibleServices;
@override final  int? freeCancelHours;
@override final  int? lateToleranceMinutes;
/// Whether the salon takes "sem preferência" (spec 005, R19).
@override@JsonKey() final  bool acceptsNoPreference;

/// Create a copy of PublicPlaceDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PublicPlaceDtoCopyWith<_PublicPlaceDto> get copyWith => __$PublicPlaceDtoCopyWithImpl<_PublicPlaceDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PublicPlaceDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PublicPlaceDto&&(identical(other.id, id) || other.id == id)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.name, name) || other.name == name)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.latitude, latitude) || other.latitude == latitude)&&(identical(other.longitude, longitude) || other.longitude == longitude)&&(identical(other.district, district) || other.district == district)&&(identical(other.city, city) || other.city == city)&&(identical(other.state, state) || other.state == state)&&(identical(other.distanceMeters, distanceMeters) || other.distanceMeters == distanceMeters)&&(identical(other.cover, cover) || other.cover == cover)&&(identical(other.accentColor, accentColor) || other.accentColor == accentColor)&&(identical(other.initials, initials) || other.initials == initials)&&const DeepCollectionEquality().equals(other.nicheCodes, _nicheCodes)&&const DeepCollectionEquality().equals(other.nicheNames, _nicheNames)&&(identical(other.minPriceCents, minPriceCents) || other.minPriceCents == minPriceCents)&&(identical(other.goesToClient, goesToClient) || other.goesToClient == goesToClient)&&(identical(other.rating, rating) || other.rating == rating)&&(identical(other.reviewCount, reviewCount) || other.reviewCount == reviewCount)&&(identical(other.nextFreeSlot, nextFreeSlot) || other.nextFreeSlot == nextFreeSlot)&&(identical(other.isFavorite, isFavorite) || other.isFavorite == isFavorite)&&(identical(other.tagline, tagline) || other.tagline == tagline)&&(identical(other.description, description) || other.description == description)&&(identical(other.instagramHandle, instagramHandle) || other.instagramHandle == instagramHandle)&&(identical(other.whatsappE164, whatsappE164) || other.whatsappE164 == whatsappE164)&&const DeepCollectionEquality().equals(other.amenities, _amenities)&&const DeepCollectionEquality().equals(other.paymentMethods, _paymentMethods)&&(identical(other.timezone, timezone) || other.timezone == timezone)&&(identical(other.postalCode, postalCode) || other.postalCode == postalCode)&&(identical(other.street, street) || other.street == street)&&(identical(other.streetNumber, streetNumber) || other.streetNumber == streetNumber)&&(identical(other.addressComplement, addressComplement) || other.addressComplement == addressComplement)&&(identical(other.logo, logo) || other.logo == logo)&&const DeepCollectionEquality().equals(other.photos, _photos)&&const DeepCollectionEquality().equals(other.weekHours, _weekHours)&&const DeepCollectionEquality().equals(other.closedDays, _closedDays)&&(identical(other.hasVisibleServices, hasVisibleServices) || other.hasVisibleServices == hasVisibleServices)&&(identical(other.freeCancelHours, freeCancelHours) || other.freeCancelHours == freeCancelHours)&&(identical(other.lateToleranceMinutes, lateToleranceMinutes) || other.lateToleranceMinutes == lateToleranceMinutes)&&(identical(other.acceptsNoPreference, acceptsNoPreference) || other.acceptsNoPreference == acceptsNoPreference));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,id,slug,name,kind,latitude,longitude,district,city,state,distanceMeters,cover,accentColor,initials,const DeepCollectionEquality().hash(_nicheCodes),const DeepCollectionEquality().hash(_nicheNames),minPriceCents,goesToClient,rating,reviewCount,nextFreeSlot,isFavorite,tagline,description,instagramHandle,whatsappE164,const DeepCollectionEquality().hash(_amenities),const DeepCollectionEquality().hash(_paymentMethods),timezone,postalCode,street,streetNumber,addressComplement,logo,const DeepCollectionEquality().hash(_photos),const DeepCollectionEquality().hash(_weekHours),const DeepCollectionEquality().hash(_closedDays),hasVisibleServices,freeCancelHours,lateToleranceMinutes,acceptsNoPreference]);
}

@override
String toString() {
    return 'PublicPlaceDto(id: $id, slug: $slug, name: $name, kind: $kind, latitude: $latitude, longitude: $longitude, district: $district, city: $city, state: $state, distanceMeters: $distanceMeters, cover: $cover, accentColor: $accentColor, initials: $initials, nicheCodes: $nicheCodes, nicheNames: $nicheNames, minPriceCents: $minPriceCents, goesToClient: $goesToClient, rating: $rating, reviewCount: $reviewCount, nextFreeSlot: $nextFreeSlot, isFavorite: $isFavorite, tagline: $tagline, description: $description, instagramHandle: $instagramHandle, whatsappE164: $whatsappE164, amenities: $amenities, paymentMethods: $paymentMethods, timezone: $timezone, postalCode: $postalCode, street: $street, streetNumber: $streetNumber, addressComplement: $addressComplement, logo: $logo, photos: $photos, weekHours: $weekHours, closedDays: $closedDays, hasVisibleServices: $hasVisibleServices, freeCancelHours: $freeCancelHours, lateToleranceMinutes: $lateToleranceMinutes, acceptsNoPreference: $acceptsNoPreference)';
}


}

/// @nodoc
abstract mixin class _$PublicPlaceDtoCopyWith<$Res> implements $PublicPlaceDtoCopyWith<$Res> {
  factory _$PublicPlaceDtoCopyWith(_PublicPlaceDto value, $Res Function(_PublicPlaceDto) _then) = __$PublicPlaceDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String slug, String name, String kind, double? latitude, double? longitude, String? district, String? city, String? state, int? distanceMeters, PhotoDto? cover, String? accentColor, String? initials, List<String> nicheCodes, List<String> nicheNames, int? minPriceCents, bool goesToClient, double? rating, int reviewCount, String? nextFreeSlot, bool isFavorite, String? tagline, String? description, String? instagramHandle, String? whatsappE164, List<String> amenities, List<String> paymentMethods, String? timezone, String? postalCode, String? street, String? streetNumber, String? addressComplement, PhotoDto? logo, List<PhotoDto> photos, List<DayHoursDto> weekHours, List<String> closedDays, bool hasVisibleServices, int? freeCancelHours, int? lateToleranceMinutes, bool acceptsNoPreference
});


@override $PhotoDtoCopyWith<$Res>? get cover;@override $PhotoDtoCopyWith<$Res>? get logo;

}
/// @nodoc
class __$PublicPlaceDtoCopyWithImpl<$Res>
    implements _$PublicPlaceDtoCopyWith<$Res> {
  __$PublicPlaceDtoCopyWithImpl(this._self, this._then);

  final _PublicPlaceDto _self;
  final $Res Function(_PublicPlaceDto) _then;

/// Create a copy of PublicPlaceDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? slug = null,Object? name = null,Object? kind = null,Object? latitude = freezed,Object? longitude = freezed,Object? district = freezed,Object? city = freezed,Object? state = freezed,Object? distanceMeters = freezed,Object? cover = freezed,Object? accentColor = freezed,Object? initials = freezed,Object? nicheCodes = null,Object? nicheNames = null,Object? minPriceCents = freezed,Object? goesToClient = null,Object? rating = freezed,Object? reviewCount = null,Object? nextFreeSlot = freezed,Object? isFavorite = null,Object? tagline = freezed,Object? description = freezed,Object? instagramHandle = freezed,Object? whatsappE164 = freezed,Object? amenities = null,Object? paymentMethods = null,Object? timezone = freezed,Object? postalCode = freezed,Object? street = freezed,Object? streetNumber = freezed,Object? addressComplement = freezed,Object? logo = freezed,Object? photos = null,Object? weekHours = null,Object? closedDays = null,Object? hasVisibleServices = null,Object? freeCancelHours = freezed,Object? lateToleranceMinutes = freezed,Object? acceptsNoPreference = null,}) {
  return _then(_PublicPlaceDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as String,latitude: freezed == latitude ? _self.latitude : latitude // ignore: cast_nullable_to_non_nullable
as double?,longitude: freezed == longitude ? _self.longitude : longitude // ignore: cast_nullable_to_non_nullable
as double?,district: freezed == district ? _self.district : district // ignore: cast_nullable_to_non_nullable
as String?,city: freezed == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String?,state: freezed == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as String?,distanceMeters: freezed == distanceMeters ? _self.distanceMeters : distanceMeters // ignore: cast_nullable_to_non_nullable
as int?,cover: freezed == cover ? _self.cover : cover // ignore: cast_nullable_to_non_nullable
as PhotoDto?,accentColor: freezed == accentColor ? _self.accentColor : accentColor // ignore: cast_nullable_to_non_nullable
as String?,initials: freezed == initials ? _self.initials : initials // ignore: cast_nullable_to_non_nullable
as String?,nicheCodes: null == nicheCodes ? _self._nicheCodes : nicheCodes // ignore: cast_nullable_to_non_nullable
as List<String>,nicheNames: null == nicheNames ? _self._nicheNames : nicheNames // ignore: cast_nullable_to_non_nullable
as List<String>,minPriceCents: freezed == minPriceCents ? _self.minPriceCents : minPriceCents // ignore: cast_nullable_to_non_nullable
as int?,goesToClient: null == goesToClient ? _self.goesToClient : goesToClient // ignore: cast_nullable_to_non_nullable
as bool,rating: freezed == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as double?,reviewCount: null == reviewCount ? _self.reviewCount : reviewCount // ignore: cast_nullable_to_non_nullable
as int,nextFreeSlot: freezed == nextFreeSlot ? _self.nextFreeSlot : nextFreeSlot // ignore: cast_nullable_to_non_nullable
as String?,isFavorite: null == isFavorite ? _self.isFavorite : isFavorite // ignore: cast_nullable_to_non_nullable
as bool,tagline: freezed == tagline ? _self.tagline : tagline // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,instagramHandle: freezed == instagramHandle ? _self.instagramHandle : instagramHandle // ignore: cast_nullable_to_non_nullable
as String?,whatsappE164: freezed == whatsappE164 ? _self.whatsappE164 : whatsappE164 // ignore: cast_nullable_to_non_nullable
as String?,amenities: null == amenities ? _self._amenities : amenities // ignore: cast_nullable_to_non_nullable
as List<String>,paymentMethods: null == paymentMethods ? _self._paymentMethods : paymentMethods // ignore: cast_nullable_to_non_nullable
as List<String>,timezone: freezed == timezone ? _self.timezone : timezone // ignore: cast_nullable_to_non_nullable
as String?,postalCode: freezed == postalCode ? _self.postalCode : postalCode // ignore: cast_nullable_to_non_nullable
as String?,street: freezed == street ? _self.street : street // ignore: cast_nullable_to_non_nullable
as String?,streetNumber: freezed == streetNumber ? _self.streetNumber : streetNumber // ignore: cast_nullable_to_non_nullable
as String?,addressComplement: freezed == addressComplement ? _self.addressComplement : addressComplement // ignore: cast_nullable_to_non_nullable
as String?,logo: freezed == logo ? _self.logo : logo // ignore: cast_nullable_to_non_nullable
as PhotoDto?,photos: null == photos ? _self._photos : photos // ignore: cast_nullable_to_non_nullable
as List<PhotoDto>,weekHours: null == weekHours ? _self._weekHours : weekHours // ignore: cast_nullable_to_non_nullable
as List<DayHoursDto>,closedDays: null == closedDays ? _self._closedDays : closedDays // ignore: cast_nullable_to_non_nullable
as List<String>,hasVisibleServices: null == hasVisibleServices ? _self.hasVisibleServices : hasVisibleServices // ignore: cast_nullable_to_non_nullable
as bool,freeCancelHours: freezed == freeCancelHours ? _self.freeCancelHours : freeCancelHours // ignore: cast_nullable_to_non_nullable
as int?,lateToleranceMinutes: freezed == lateToleranceMinutes ? _self.lateToleranceMinutes : lateToleranceMinutes // ignore: cast_nullable_to_non_nullable
as int?,acceptsNoPreference: null == acceptsNoPreference ? _self.acceptsNoPreference : acceptsNoPreference // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of PublicPlaceDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PhotoDtoCopyWith<$Res>? get cover {
    if (_self.cover == null) {
    return null;
  }

  return $PhotoDtoCopyWith<$Res>(_self.cover!, (value) {
    return _then(_self.copyWith(cover: value));
  });
}/// Create a copy of PublicPlaceDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PhotoDtoCopyWith<$Res>? get logo {
    if (_self.logo == null) {
    return null;
  }

  return $PhotoDtoCopyWith<$Res>(_self.logo!, (value) {
    return _then(_self.copyWith(logo: value));
  });
}
}


/// @nodoc
mixin _$ServicePartDto {

 String get id; String get name; int get durationMinutes; int get priceCents;
/// Create a copy of ServicePartDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ServicePartDtoCopyWith<ServicePartDto> get copyWith => _$ServicePartDtoCopyWithImpl<ServicePartDto>(this as ServicePartDto, _$identity);

  /// Serializes this ServicePartDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ServicePartDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ServicePartDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.durationMinutes, _this.durationMinutes) || other.durationMinutes == _this.durationMinutes)&&(identical(other.priceCents, _this.priceCents) || other.priceCents == _this.priceCents));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ServicePartDto;
  return Object.hash(runtimeType,_this.id,_this.name,_this.durationMinutes,_this.priceCents);
}

@override
String toString() {
  final _this = this as ServicePartDto;
  return 'ServicePartDto(id: ${_this.id}, name: ${_this.name}, durationMinutes: ${_this.durationMinutes}, priceCents: ${_this.priceCents})';
}


}

/// @nodoc
abstract mixin class $ServicePartDtoCopyWith<$Res>  {
  factory $ServicePartDtoCopyWith(ServicePartDto value, $Res Function(ServicePartDto) _then) = _$ServicePartDtoCopyWithImpl;
@useResult
$Res call({
 String id, String name, int durationMinutes, int priceCents
});




}
/// @nodoc
class _$ServicePartDtoCopyWithImpl<$Res>
    implements $ServicePartDtoCopyWith<$Res> {
  _$ServicePartDtoCopyWithImpl(this._self, this._then);

  final ServicePartDto _self;
  final $Res Function(ServicePartDto) _then;

/// Create a copy of ServicePartDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? durationMinutes = null,Object? priceCents = null,}) {
  return _then(ServicePartDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,durationMinutes: null == durationMinutes ? _self.durationMinutes : durationMinutes // ignore: cast_nullable_to_non_nullable
as int,priceCents: null == priceCents ? _self.priceCents : priceCents // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [ServicePartDto].
extension ServicePartDtoPatterns on ServicePartDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ServicePartDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ServicePartDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ServicePartDto value)  $default,){
final _that = this;
switch (_that) {
case _ServicePartDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ServicePartDto value)?  $default,){
final _that = this;
switch (_that) {
case _ServicePartDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  int durationMinutes,  int priceCents)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ServicePartDto() when $default != null:
return $default(_that.id,_that.name,_that.durationMinutes,_that.priceCents);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  int durationMinutes,  int priceCents)  $default,) {final _that = this;
switch (_that) {
case _ServicePartDto():
return $default(_that.id,_that.name,_that.durationMinutes,_that.priceCents);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  int durationMinutes,  int priceCents)?  $default,) {final _that = this;
switch (_that) {
case _ServicePartDto() when $default != null:
return $default(_that.id,_that.name,_that.durationMinutes,_that.priceCents);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ServicePartDto implements ServicePartDto {
  const _ServicePartDto({required this.id, required this.name, required this.durationMinutes, required this.priceCents});
  factory _ServicePartDto.fromJson(Map<String, dynamic> json) => _$ServicePartDtoFromJson(json);

@override final  String id;
@override final  String name;
@override final  int durationMinutes;
@override final  int priceCents;

/// Create a copy of ServicePartDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ServicePartDtoCopyWith<_ServicePartDto> get copyWith => __$ServicePartDtoCopyWithImpl<_ServicePartDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ServicePartDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ServicePartDto&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.durationMinutes, durationMinutes) || other.durationMinutes == durationMinutes)&&(identical(other.priceCents, priceCents) || other.priceCents == priceCents));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,durationMinutes,priceCents);
}

@override
String toString() {
    return 'ServicePartDto(id: $id, name: $name, durationMinutes: $durationMinutes, priceCents: $priceCents)';
}


}

/// @nodoc
abstract mixin class _$ServicePartDtoCopyWith<$Res> implements $ServicePartDtoCopyWith<$Res> {
  factory _$ServicePartDtoCopyWith(_ServicePartDto value, $Res Function(_ServicePartDto) _then) = __$ServicePartDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, int durationMinutes, int priceCents
});




}
/// @nodoc
class __$ServicePartDtoCopyWithImpl<$Res>
    implements _$ServicePartDtoCopyWith<$Res> {
  __$ServicePartDtoCopyWithImpl(this._self, this._then);

  final _ServicePartDto _self;
  final $Res Function(_ServicePartDto) _then;

/// Create a copy of ServicePartDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? durationMinutes = null,Object? priceCents = null,}) {
  return _then(_ServicePartDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,durationMinutes: null == durationMinutes ? _self.durationMinutes : durationMinutes // ignore: cast_nullable_to_non_nullable
as int,priceCents: null == priceCents ? _self.priceCents : priceCents // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$PublicServiceDto {

 String get id; String get establishmentId; String get nicheCode; String get nicheName; String get name;/// `fixed`, `from` or `on_evaluation`.
 String get priceMode; int get durationMinutes; String? get nicheImagePath; String? get description; String? get preparationNote; int? get priceCents; String? get optionsTitle; List<ServicePartDto> get variants; List<ServicePartDto> get addons; PhotoDto? get photo;/// Only from `get_public_service`.
 String? get establishmentSlug;
/// Create a copy of PublicServiceDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PublicServiceDtoCopyWith<PublicServiceDto> get copyWith => _$PublicServiceDtoCopyWithImpl<PublicServiceDto>(this as PublicServiceDto, _$identity);

  /// Serializes this PublicServiceDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PublicServiceDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PublicServiceDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.establishmentId, _this.establishmentId) || other.establishmentId == _this.establishmentId)&&(identical(other.nicheCode, _this.nicheCode) || other.nicheCode == _this.nicheCode)&&(identical(other.nicheName, _this.nicheName) || other.nicheName == _this.nicheName)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.priceMode, _this.priceMode) || other.priceMode == _this.priceMode)&&(identical(other.durationMinutes, _this.durationMinutes) || other.durationMinutes == _this.durationMinutes)&&(identical(other.nicheImagePath, _this.nicheImagePath) || other.nicheImagePath == _this.nicheImagePath)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.preparationNote, _this.preparationNote) || other.preparationNote == _this.preparationNote)&&(identical(other.priceCents, _this.priceCents) || other.priceCents == _this.priceCents)&&(identical(other.optionsTitle, _this.optionsTitle) || other.optionsTitle == _this.optionsTitle)&&const DeepCollectionEquality().equals(other.variants, _this.variants)&&const DeepCollectionEquality().equals(other.addons, _this.addons)&&(identical(other.photo, _this.photo) || other.photo == _this.photo)&&(identical(other.establishmentSlug, _this.establishmentSlug) || other.establishmentSlug == _this.establishmentSlug));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PublicServiceDto;
  return Object.hash(runtimeType,_this.id,_this.establishmentId,_this.nicheCode,_this.nicheName,_this.name,_this.priceMode,_this.durationMinutes,_this.nicheImagePath,_this.description,_this.preparationNote,_this.priceCents,_this.optionsTitle,const DeepCollectionEquality().hash(_this.variants),const DeepCollectionEquality().hash(_this.addons),_this.photo,_this.establishmentSlug);
}

@override
String toString() {
  final _this = this as PublicServiceDto;
  return 'PublicServiceDto(id: ${_this.id}, establishmentId: ${_this.establishmentId}, nicheCode: ${_this.nicheCode}, nicheName: ${_this.nicheName}, name: ${_this.name}, priceMode: ${_this.priceMode}, durationMinutes: ${_this.durationMinutes}, nicheImagePath: ${_this.nicheImagePath}, description: ${_this.description}, preparationNote: ${_this.preparationNote}, priceCents: ${_this.priceCents}, optionsTitle: ${_this.optionsTitle}, variants: ${_this.variants}, addons: ${_this.addons}, photo: ${_this.photo}, establishmentSlug: ${_this.establishmentSlug})';
}


}

/// @nodoc
abstract mixin class $PublicServiceDtoCopyWith<$Res>  {
  factory $PublicServiceDtoCopyWith(PublicServiceDto value, $Res Function(PublicServiceDto) _then) = _$PublicServiceDtoCopyWithImpl;
@useResult
$Res call({
 String id, String establishmentId, String nicheCode, String nicheName, String name, String priceMode, int durationMinutes, String? nicheImagePath, String? description, String? preparationNote, int? priceCents, String? optionsTitle, List<ServicePartDto> variants, List<ServicePartDto> addons, PhotoDto? photo, String? establishmentSlug
});


$PhotoDtoCopyWith<$Res>? get photo;

}
/// @nodoc
class _$PublicServiceDtoCopyWithImpl<$Res>
    implements $PublicServiceDtoCopyWith<$Res> {
  _$PublicServiceDtoCopyWithImpl(this._self, this._then);

  final PublicServiceDto _self;
  final $Res Function(PublicServiceDto) _then;

/// Create a copy of PublicServiceDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? establishmentId = null,Object? nicheCode = null,Object? nicheName = null,Object? name = null,Object? priceMode = null,Object? durationMinutes = null,Object? nicheImagePath = freezed,Object? description = freezed,Object? preparationNote = freezed,Object? priceCents = freezed,Object? optionsTitle = freezed,Object? variants = null,Object? addons = null,Object? photo = freezed,Object? establishmentSlug = freezed,}) {
  return _then(PublicServiceDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,establishmentId: null == establishmentId ? _self.establishmentId : establishmentId // ignore: cast_nullable_to_non_nullable
as String,nicheCode: null == nicheCode ? _self.nicheCode : nicheCode // ignore: cast_nullable_to_non_nullable
as String,nicheName: null == nicheName ? _self.nicheName : nicheName // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,priceMode: null == priceMode ? _self.priceMode : priceMode // ignore: cast_nullable_to_non_nullable
as String,durationMinutes: null == durationMinutes ? _self.durationMinutes : durationMinutes // ignore: cast_nullable_to_non_nullable
as int,nicheImagePath: freezed == nicheImagePath ? _self.nicheImagePath : nicheImagePath // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,preparationNote: freezed == preparationNote ? _self.preparationNote : preparationNote // ignore: cast_nullable_to_non_nullable
as String?,priceCents: freezed == priceCents ? _self.priceCents : priceCents // ignore: cast_nullable_to_non_nullable
as int?,optionsTitle: freezed == optionsTitle ? _self.optionsTitle : optionsTitle // ignore: cast_nullable_to_non_nullable
as String?,variants: null == variants ? _self.variants : variants // ignore: cast_nullable_to_non_nullable
as List<ServicePartDto>,addons: null == addons ? _self.addons : addons // ignore: cast_nullable_to_non_nullable
as List<ServicePartDto>,photo: freezed == photo ? _self.photo : photo // ignore: cast_nullable_to_non_nullable
as PhotoDto?,establishmentSlug: freezed == establishmentSlug ? _self.establishmentSlug : establishmentSlug // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of PublicServiceDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PhotoDtoCopyWith<$Res>? get photo {
    if (_self.photo == null) {
    return null;
  }

  return $PhotoDtoCopyWith<$Res>(_self.photo!, (value) {
    return _then(_self.copyWith(photo: value));
  });
}
}


/// Adds pattern-matching-related methods to [PublicServiceDto].
extension PublicServiceDtoPatterns on PublicServiceDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PublicServiceDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PublicServiceDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PublicServiceDto value)  $default,){
final _that = this;
switch (_that) {
case _PublicServiceDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PublicServiceDto value)?  $default,){
final _that = this;
switch (_that) {
case _PublicServiceDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String establishmentId,  String nicheCode,  String nicheName,  String name,  String priceMode,  int durationMinutes,  String? nicheImagePath,  String? description,  String? preparationNote,  int? priceCents,  String? optionsTitle,  List<ServicePartDto> variants,  List<ServicePartDto> addons,  PhotoDto? photo,  String? establishmentSlug)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PublicServiceDto() when $default != null:
return $default(_that.id,_that.establishmentId,_that.nicheCode,_that.nicheName,_that.name,_that.priceMode,_that.durationMinutes,_that.nicheImagePath,_that.description,_that.preparationNote,_that.priceCents,_that.optionsTitle,_that.variants,_that.addons,_that.photo,_that.establishmentSlug);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String establishmentId,  String nicheCode,  String nicheName,  String name,  String priceMode,  int durationMinutes,  String? nicheImagePath,  String? description,  String? preparationNote,  int? priceCents,  String? optionsTitle,  List<ServicePartDto> variants,  List<ServicePartDto> addons,  PhotoDto? photo,  String? establishmentSlug)  $default,) {final _that = this;
switch (_that) {
case _PublicServiceDto():
return $default(_that.id,_that.establishmentId,_that.nicheCode,_that.nicheName,_that.name,_that.priceMode,_that.durationMinutes,_that.nicheImagePath,_that.description,_that.preparationNote,_that.priceCents,_that.optionsTitle,_that.variants,_that.addons,_that.photo,_that.establishmentSlug);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String establishmentId,  String nicheCode,  String nicheName,  String name,  String priceMode,  int durationMinutes,  String? nicheImagePath,  String? description,  String? preparationNote,  int? priceCents,  String? optionsTitle,  List<ServicePartDto> variants,  List<ServicePartDto> addons,  PhotoDto? photo,  String? establishmentSlug)?  $default,) {final _that = this;
switch (_that) {
case _PublicServiceDto() when $default != null:
return $default(_that.id,_that.establishmentId,_that.nicheCode,_that.nicheName,_that.name,_that.priceMode,_that.durationMinutes,_that.nicheImagePath,_that.description,_that.preparationNote,_that.priceCents,_that.optionsTitle,_that.variants,_that.addons,_that.photo,_that.establishmentSlug);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PublicServiceDto implements PublicServiceDto {
  const _PublicServiceDto({required this.id, required this.establishmentId, required this.nicheCode, required this.nicheName, required this.name, required this.priceMode, required this.durationMinutes, this.nicheImagePath, this.description, this.preparationNote, this.priceCents, this.optionsTitle,  List<ServicePartDto> variants = const <ServicePartDto>[],  List<ServicePartDto> addons = const <ServicePartDto>[], this.photo, this.establishmentSlug}): _variants = variants,_addons = addons;
  factory _PublicServiceDto.fromJson(Map<String, dynamic> json) => _$PublicServiceDtoFromJson(json);

@override final  String id;
@override final  String establishmentId;
@override final  String nicheCode;
@override final  String nicheName;
@override final  String name;
/// `fixed`, `from` or `on_evaluation`.
@override final  String priceMode;
@override final  int durationMinutes;
@override final  String? nicheImagePath;
@override final  String? description;
@override final  String? preparationNote;
@override final  int? priceCents;
@override final  String? optionsTitle;
 final  List<ServicePartDto> _variants;
@override@JsonKey() List<ServicePartDto> get variants {
  if (_variants is EqualUnmodifiableListView) return _variants;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_variants);
}

 final  List<ServicePartDto> _addons;
@override@JsonKey() List<ServicePartDto> get addons {
  if (_addons is EqualUnmodifiableListView) return _addons;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_addons);
}

@override final  PhotoDto? photo;
/// Only from `get_public_service`.
@override final  String? establishmentSlug;

/// Create a copy of PublicServiceDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PublicServiceDtoCopyWith<_PublicServiceDto> get copyWith => __$PublicServiceDtoCopyWithImpl<_PublicServiceDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PublicServiceDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PublicServiceDto&&(identical(other.id, id) || other.id == id)&&(identical(other.establishmentId, establishmentId) || other.establishmentId == establishmentId)&&(identical(other.nicheCode, nicheCode) || other.nicheCode == nicheCode)&&(identical(other.nicheName, nicheName) || other.nicheName == nicheName)&&(identical(other.name, name) || other.name == name)&&(identical(other.priceMode, priceMode) || other.priceMode == priceMode)&&(identical(other.durationMinutes, durationMinutes) || other.durationMinutes == durationMinutes)&&(identical(other.nicheImagePath, nicheImagePath) || other.nicheImagePath == nicheImagePath)&&(identical(other.description, description) || other.description == description)&&(identical(other.preparationNote, preparationNote) || other.preparationNote == preparationNote)&&(identical(other.priceCents, priceCents) || other.priceCents == priceCents)&&(identical(other.optionsTitle, optionsTitle) || other.optionsTitle == optionsTitle)&&const DeepCollectionEquality().equals(other.variants, _variants)&&const DeepCollectionEquality().equals(other.addons, _addons)&&(identical(other.photo, photo) || other.photo == photo)&&(identical(other.establishmentSlug, establishmentSlug) || other.establishmentSlug == establishmentSlug));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,establishmentId,nicheCode,nicheName,name,priceMode,durationMinutes,nicheImagePath,description,preparationNote,priceCents,optionsTitle,const DeepCollectionEquality().hash(_variants),const DeepCollectionEquality().hash(_addons),photo,establishmentSlug);
}

@override
String toString() {
    return 'PublicServiceDto(id: $id, establishmentId: $establishmentId, nicheCode: $nicheCode, nicheName: $nicheName, name: $name, priceMode: $priceMode, durationMinutes: $durationMinutes, nicheImagePath: $nicheImagePath, description: $description, preparationNote: $preparationNote, priceCents: $priceCents, optionsTitle: $optionsTitle, variants: $variants, addons: $addons, photo: $photo, establishmentSlug: $establishmentSlug)';
}


}

/// @nodoc
abstract mixin class _$PublicServiceDtoCopyWith<$Res> implements $PublicServiceDtoCopyWith<$Res> {
  factory _$PublicServiceDtoCopyWith(_PublicServiceDto value, $Res Function(_PublicServiceDto) _then) = __$PublicServiceDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String establishmentId, String nicheCode, String nicheName, String name, String priceMode, int durationMinutes, String? nicheImagePath, String? description, String? preparationNote, int? priceCents, String? optionsTitle, List<ServicePartDto> variants, List<ServicePartDto> addons, PhotoDto? photo, String? establishmentSlug
});


@override $PhotoDtoCopyWith<$Res>? get photo;

}
/// @nodoc
class __$PublicServiceDtoCopyWithImpl<$Res>
    implements _$PublicServiceDtoCopyWith<$Res> {
  __$PublicServiceDtoCopyWithImpl(this._self, this._then);

  final _PublicServiceDto _self;
  final $Res Function(_PublicServiceDto) _then;

/// Create a copy of PublicServiceDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? establishmentId = null,Object? nicheCode = null,Object? nicheName = null,Object? name = null,Object? priceMode = null,Object? durationMinutes = null,Object? nicheImagePath = freezed,Object? description = freezed,Object? preparationNote = freezed,Object? priceCents = freezed,Object? optionsTitle = freezed,Object? variants = null,Object? addons = null,Object? photo = freezed,Object? establishmentSlug = freezed,}) {
  return _then(_PublicServiceDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,establishmentId: null == establishmentId ? _self.establishmentId : establishmentId // ignore: cast_nullable_to_non_nullable
as String,nicheCode: null == nicheCode ? _self.nicheCode : nicheCode // ignore: cast_nullable_to_non_nullable
as String,nicheName: null == nicheName ? _self.nicheName : nicheName // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,priceMode: null == priceMode ? _self.priceMode : priceMode // ignore: cast_nullable_to_non_nullable
as String,durationMinutes: null == durationMinutes ? _self.durationMinutes : durationMinutes // ignore: cast_nullable_to_non_nullable
as int,nicheImagePath: freezed == nicheImagePath ? _self.nicheImagePath : nicheImagePath // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,preparationNote: freezed == preparationNote ? _self.preparationNote : preparationNote // ignore: cast_nullable_to_non_nullable
as String?,priceCents: freezed == priceCents ? _self.priceCents : priceCents // ignore: cast_nullable_to_non_nullable
as int?,optionsTitle: freezed == optionsTitle ? _self.optionsTitle : optionsTitle // ignore: cast_nullable_to_non_nullable
as String?,variants: null == variants ? _self._variants : variants // ignore: cast_nullable_to_non_nullable
as List<ServicePartDto>,addons: null == addons ? _self._addons : addons // ignore: cast_nullable_to_non_nullable
as List<ServicePartDto>,photo: freezed == photo ? _self.photo : photo // ignore: cast_nullable_to_non_nullable
as PhotoDto?,establishmentSlug: freezed == establishmentSlug ? _self.establishmentSlug : establishmentSlug // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of PublicServiceDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PhotoDtoCopyWith<$Res>? get photo {
    if (_self.photo == null) {
    return null;
  }

  return $PhotoDtoCopyWith<$Res>(_self.photo!, (value) {
    return _then(_self.copyWith(photo: value));
  });
}
}


/// @nodoc
mixin _$PortfolioDto {

 String get id; String get path; String get title; String? get smallPath; String? get tag; String? get description;/// Null when the service is not visible or she no longer does it.
 String? get serviceId;
/// Create a copy of PortfolioDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PortfolioDtoCopyWith<PortfolioDto> get copyWith => _$PortfolioDtoCopyWithImpl<PortfolioDto>(this as PortfolioDto, _$identity);

  /// Serializes this PortfolioDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PortfolioDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PortfolioDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.path, _this.path) || other.path == _this.path)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.smallPath, _this.smallPath) || other.smallPath == _this.smallPath)&&(identical(other.tag, _this.tag) || other.tag == _this.tag)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.serviceId, _this.serviceId) || other.serviceId == _this.serviceId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PortfolioDto;
  return Object.hash(runtimeType,_this.id,_this.path,_this.title,_this.smallPath,_this.tag,_this.description,_this.serviceId);
}

@override
String toString() {
  final _this = this as PortfolioDto;
  return 'PortfolioDto(id: ${_this.id}, path: ${_this.path}, title: ${_this.title}, smallPath: ${_this.smallPath}, tag: ${_this.tag}, description: ${_this.description}, serviceId: ${_this.serviceId})';
}


}

/// @nodoc
abstract mixin class $PortfolioDtoCopyWith<$Res>  {
  factory $PortfolioDtoCopyWith(PortfolioDto value, $Res Function(PortfolioDto) _then) = _$PortfolioDtoCopyWithImpl;
@useResult
$Res call({
 String id, String path, String title, String? smallPath, String? tag, String? description, String? serviceId
});




}
/// @nodoc
class _$PortfolioDtoCopyWithImpl<$Res>
    implements $PortfolioDtoCopyWith<$Res> {
  _$PortfolioDtoCopyWithImpl(this._self, this._then);

  final PortfolioDto _self;
  final $Res Function(PortfolioDto) _then;

/// Create a copy of PortfolioDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? path = null,Object? title = null,Object? smallPath = freezed,Object? tag = freezed,Object? description = freezed,Object? serviceId = freezed,}) {
  return _then(PortfolioDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,path: null == path ? _self.path : path // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,smallPath: freezed == smallPath ? _self.smallPath : smallPath // ignore: cast_nullable_to_non_nullable
as String?,tag: freezed == tag ? _self.tag : tag // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,serviceId: freezed == serviceId ? _self.serviceId : serviceId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [PortfolioDto].
extension PortfolioDtoPatterns on PortfolioDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PortfolioDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PortfolioDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PortfolioDto value)  $default,){
final _that = this;
switch (_that) {
case _PortfolioDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PortfolioDto value)?  $default,){
final _that = this;
switch (_that) {
case _PortfolioDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String path,  String title,  String? smallPath,  String? tag,  String? description,  String? serviceId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PortfolioDto() when $default != null:
return $default(_that.id,_that.path,_that.title,_that.smallPath,_that.tag,_that.description,_that.serviceId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String path,  String title,  String? smallPath,  String? tag,  String? description,  String? serviceId)  $default,) {final _that = this;
switch (_that) {
case _PortfolioDto():
return $default(_that.id,_that.path,_that.title,_that.smallPath,_that.tag,_that.description,_that.serviceId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String path,  String title,  String? smallPath,  String? tag,  String? description,  String? serviceId)?  $default,) {final _that = this;
switch (_that) {
case _PortfolioDto() when $default != null:
return $default(_that.id,_that.path,_that.title,_that.smallPath,_that.tag,_that.description,_that.serviceId);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PortfolioDto implements PortfolioDto {
  const _PortfolioDto({required this.id, required this.path, required this.title, this.smallPath, this.tag, this.description, this.serviceId});
  factory _PortfolioDto.fromJson(Map<String, dynamic> json) => _$PortfolioDtoFromJson(json);

@override final  String id;
@override final  String path;
@override final  String title;
@override final  String? smallPath;
@override final  String? tag;
@override final  String? description;
/// Null when the service is not visible or she no longer does it.
@override final  String? serviceId;

/// Create a copy of PortfolioDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PortfolioDtoCopyWith<_PortfolioDto> get copyWith => __$PortfolioDtoCopyWithImpl<_PortfolioDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PortfolioDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PortfolioDto&&(identical(other.id, id) || other.id == id)&&(identical(other.path, path) || other.path == path)&&(identical(other.title, title) || other.title == title)&&(identical(other.smallPath, smallPath) || other.smallPath == smallPath)&&(identical(other.tag, tag) || other.tag == tag)&&(identical(other.description, description) || other.description == description)&&(identical(other.serviceId, serviceId) || other.serviceId == serviceId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,path,title,smallPath,tag,description,serviceId);
}

@override
String toString() {
    return 'PortfolioDto(id: $id, path: $path, title: $title, smallPath: $smallPath, tag: $tag, description: $description, serviceId: $serviceId)';
}


}

/// @nodoc
abstract mixin class _$PortfolioDtoCopyWith<$Res> implements $PortfolioDtoCopyWith<$Res> {
  factory _$PortfolioDtoCopyWith(_PortfolioDto value, $Res Function(_PortfolioDto) _then) = __$PortfolioDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String path, String title, String? smallPath, String? tag, String? description, String? serviceId
});




}
/// @nodoc
class __$PortfolioDtoCopyWithImpl<$Res>
    implements _$PortfolioDtoCopyWith<$Res> {
  __$PortfolioDtoCopyWithImpl(this._self, this._then);

  final _PortfolioDto _self;
  final $Res Function(_PortfolioDto) _then;

/// Create a copy of PortfolioDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? path = null,Object? title = null,Object? smallPath = freezed,Object? tag = freezed,Object? description = freezed,Object? serviceId = freezed,}) {
  return _then(_PortfolioDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,path: null == path ? _self.path : path // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,smallPath: freezed == smallPath ? _self.smallPath : smallPath // ignore: cast_nullable_to_non_nullable
as String?,tag: freezed == tag ? _self.tag : tag // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,serviceId: freezed == serviceId ? _self.serviceId : serviceId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$PublicStaffDto {

 String get id; String get establishmentId; String get displayName; String? get roleShort; String? get roleLong; String? get bio; PhotoDto? get photo; List<String> get serviceIds; List<PortfolioDto> get portfolio; String? get nextFreeSlot;/// The IANA zone of the place, next to [nextFreeSlot] (spec 005).
 String? get timezone;/// Only from `get_public_staff_member`.
 String? get establishmentSlug;
/// Create a copy of PublicStaffDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PublicStaffDtoCopyWith<PublicStaffDto> get copyWith => _$PublicStaffDtoCopyWithImpl<PublicStaffDto>(this as PublicStaffDto, _$identity);

  /// Serializes this PublicStaffDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PublicStaffDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PublicStaffDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.establishmentId, _this.establishmentId) || other.establishmentId == _this.establishmentId)&&(identical(other.displayName, _this.displayName) || other.displayName == _this.displayName)&&(identical(other.roleShort, _this.roleShort) || other.roleShort == _this.roleShort)&&(identical(other.roleLong, _this.roleLong) || other.roleLong == _this.roleLong)&&(identical(other.bio, _this.bio) || other.bio == _this.bio)&&(identical(other.photo, _this.photo) || other.photo == _this.photo)&&const DeepCollectionEquality().equals(other.serviceIds, _this.serviceIds)&&const DeepCollectionEquality().equals(other.portfolio, _this.portfolio)&&(identical(other.nextFreeSlot, _this.nextFreeSlot) || other.nextFreeSlot == _this.nextFreeSlot)&&(identical(other.timezone, _this.timezone) || other.timezone == _this.timezone)&&(identical(other.establishmentSlug, _this.establishmentSlug) || other.establishmentSlug == _this.establishmentSlug));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PublicStaffDto;
  return Object.hash(runtimeType,_this.id,_this.establishmentId,_this.displayName,_this.roleShort,_this.roleLong,_this.bio,_this.photo,const DeepCollectionEquality().hash(_this.serviceIds),const DeepCollectionEquality().hash(_this.portfolio),_this.nextFreeSlot,_this.timezone,_this.establishmentSlug);
}

@override
String toString() {
  final _this = this as PublicStaffDto;
  return 'PublicStaffDto(id: ${_this.id}, establishmentId: ${_this.establishmentId}, displayName: ${_this.displayName}, roleShort: ${_this.roleShort}, roleLong: ${_this.roleLong}, bio: ${_this.bio}, photo: ${_this.photo}, serviceIds: ${_this.serviceIds}, portfolio: ${_this.portfolio}, nextFreeSlot: ${_this.nextFreeSlot}, timezone: ${_this.timezone}, establishmentSlug: ${_this.establishmentSlug})';
}


}

/// @nodoc
abstract mixin class $PublicStaffDtoCopyWith<$Res>  {
  factory $PublicStaffDtoCopyWith(PublicStaffDto value, $Res Function(PublicStaffDto) _then) = _$PublicStaffDtoCopyWithImpl;
@useResult
$Res call({
 String id, String establishmentId, String displayName, String? roleShort, String? roleLong, String? bio, PhotoDto? photo, List<String> serviceIds, List<PortfolioDto> portfolio, String? nextFreeSlot, String? timezone, String? establishmentSlug
});


$PhotoDtoCopyWith<$Res>? get photo;

}
/// @nodoc
class _$PublicStaffDtoCopyWithImpl<$Res>
    implements $PublicStaffDtoCopyWith<$Res> {
  _$PublicStaffDtoCopyWithImpl(this._self, this._then);

  final PublicStaffDto _self;
  final $Res Function(PublicStaffDto) _then;

/// Create a copy of PublicStaffDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? establishmentId = null,Object? displayName = null,Object? roleShort = freezed,Object? roleLong = freezed,Object? bio = freezed,Object? photo = freezed,Object? serviceIds = null,Object? portfolio = null,Object? nextFreeSlot = freezed,Object? timezone = freezed,Object? establishmentSlug = freezed,}) {
  return _then(PublicStaffDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,establishmentId: null == establishmentId ? _self.establishmentId : establishmentId // ignore: cast_nullable_to_non_nullable
as String,displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,roleShort: freezed == roleShort ? _self.roleShort : roleShort // ignore: cast_nullable_to_non_nullable
as String?,roleLong: freezed == roleLong ? _self.roleLong : roleLong // ignore: cast_nullable_to_non_nullable
as String?,bio: freezed == bio ? _self.bio : bio // ignore: cast_nullable_to_non_nullable
as String?,photo: freezed == photo ? _self.photo : photo // ignore: cast_nullable_to_non_nullable
as PhotoDto?,serviceIds: null == serviceIds ? _self.serviceIds : serviceIds // ignore: cast_nullable_to_non_nullable
as List<String>,portfolio: null == portfolio ? _self.portfolio : portfolio // ignore: cast_nullable_to_non_nullable
as List<PortfolioDto>,nextFreeSlot: freezed == nextFreeSlot ? _self.nextFreeSlot : nextFreeSlot // ignore: cast_nullable_to_non_nullable
as String?,timezone: freezed == timezone ? _self.timezone : timezone // ignore: cast_nullable_to_non_nullable
as String?,establishmentSlug: freezed == establishmentSlug ? _self.establishmentSlug : establishmentSlug // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of PublicStaffDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PhotoDtoCopyWith<$Res>? get photo {
    if (_self.photo == null) {
    return null;
  }

  return $PhotoDtoCopyWith<$Res>(_self.photo!, (value) {
    return _then(_self.copyWith(photo: value));
  });
}
}


/// Adds pattern-matching-related methods to [PublicStaffDto].
extension PublicStaffDtoPatterns on PublicStaffDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PublicStaffDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PublicStaffDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PublicStaffDto value)  $default,){
final _that = this;
switch (_that) {
case _PublicStaffDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PublicStaffDto value)?  $default,){
final _that = this;
switch (_that) {
case _PublicStaffDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String establishmentId,  String displayName,  String? roleShort,  String? roleLong,  String? bio,  PhotoDto? photo,  List<String> serviceIds,  List<PortfolioDto> portfolio,  String? nextFreeSlot,  String? timezone,  String? establishmentSlug)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PublicStaffDto() when $default != null:
return $default(_that.id,_that.establishmentId,_that.displayName,_that.roleShort,_that.roleLong,_that.bio,_that.photo,_that.serviceIds,_that.portfolio,_that.nextFreeSlot,_that.timezone,_that.establishmentSlug);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String establishmentId,  String displayName,  String? roleShort,  String? roleLong,  String? bio,  PhotoDto? photo,  List<String> serviceIds,  List<PortfolioDto> portfolio,  String? nextFreeSlot,  String? timezone,  String? establishmentSlug)  $default,) {final _that = this;
switch (_that) {
case _PublicStaffDto():
return $default(_that.id,_that.establishmentId,_that.displayName,_that.roleShort,_that.roleLong,_that.bio,_that.photo,_that.serviceIds,_that.portfolio,_that.nextFreeSlot,_that.timezone,_that.establishmentSlug);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String establishmentId,  String displayName,  String? roleShort,  String? roleLong,  String? bio,  PhotoDto? photo,  List<String> serviceIds,  List<PortfolioDto> portfolio,  String? nextFreeSlot,  String? timezone,  String? establishmentSlug)?  $default,) {final _that = this;
switch (_that) {
case _PublicStaffDto() when $default != null:
return $default(_that.id,_that.establishmentId,_that.displayName,_that.roleShort,_that.roleLong,_that.bio,_that.photo,_that.serviceIds,_that.portfolio,_that.nextFreeSlot,_that.timezone,_that.establishmentSlug);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PublicStaffDto implements PublicStaffDto {
  const _PublicStaffDto({required this.id, required this.establishmentId, required this.displayName, this.roleShort, this.roleLong, this.bio, this.photo,  List<String> serviceIds = const <String>[],  List<PortfolioDto> portfolio = const <PortfolioDto>[], this.nextFreeSlot, this.timezone, this.establishmentSlug}): _serviceIds = serviceIds,_portfolio = portfolio;
  factory _PublicStaffDto.fromJson(Map<String, dynamic> json) => _$PublicStaffDtoFromJson(json);

@override final  String id;
@override final  String establishmentId;
@override final  String displayName;
@override final  String? roleShort;
@override final  String? roleLong;
@override final  String? bio;
@override final  PhotoDto? photo;
 final  List<String> _serviceIds;
@override@JsonKey() List<String> get serviceIds {
  if (_serviceIds is EqualUnmodifiableListView) return _serviceIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_serviceIds);
}

 final  List<PortfolioDto> _portfolio;
@override@JsonKey() List<PortfolioDto> get portfolio {
  if (_portfolio is EqualUnmodifiableListView) return _portfolio;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_portfolio);
}

@override final  String? nextFreeSlot;
/// The IANA zone of the place, next to [nextFreeSlot] (spec 005).
@override final  String? timezone;
/// Only from `get_public_staff_member`.
@override final  String? establishmentSlug;

/// Create a copy of PublicStaffDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PublicStaffDtoCopyWith<_PublicStaffDto> get copyWith => __$PublicStaffDtoCopyWithImpl<_PublicStaffDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PublicStaffDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PublicStaffDto&&(identical(other.id, id) || other.id == id)&&(identical(other.establishmentId, establishmentId) || other.establishmentId == establishmentId)&&(identical(other.displayName, displayName) || other.displayName == displayName)&&(identical(other.roleShort, roleShort) || other.roleShort == roleShort)&&(identical(other.roleLong, roleLong) || other.roleLong == roleLong)&&(identical(other.bio, bio) || other.bio == bio)&&(identical(other.photo, photo) || other.photo == photo)&&const DeepCollectionEquality().equals(other.serviceIds, _serviceIds)&&const DeepCollectionEquality().equals(other.portfolio, _portfolio)&&(identical(other.nextFreeSlot, nextFreeSlot) || other.nextFreeSlot == nextFreeSlot)&&(identical(other.timezone, timezone) || other.timezone == timezone)&&(identical(other.establishmentSlug, establishmentSlug) || other.establishmentSlug == establishmentSlug));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,establishmentId,displayName,roleShort,roleLong,bio,photo,const DeepCollectionEquality().hash(_serviceIds),const DeepCollectionEquality().hash(_portfolio),nextFreeSlot,timezone,establishmentSlug);
}

@override
String toString() {
    return 'PublicStaffDto(id: $id, establishmentId: $establishmentId, displayName: $displayName, roleShort: $roleShort, roleLong: $roleLong, bio: $bio, photo: $photo, serviceIds: $serviceIds, portfolio: $portfolio, nextFreeSlot: $nextFreeSlot, timezone: $timezone, establishmentSlug: $establishmentSlug)';
}


}

/// @nodoc
abstract mixin class _$PublicStaffDtoCopyWith<$Res> implements $PublicStaffDtoCopyWith<$Res> {
  factory _$PublicStaffDtoCopyWith(_PublicStaffDto value, $Res Function(_PublicStaffDto) _then) = __$PublicStaffDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String establishmentId, String displayName, String? roleShort, String? roleLong, String? bio, PhotoDto? photo, List<String> serviceIds, List<PortfolioDto> portfolio, String? nextFreeSlot, String? timezone, String? establishmentSlug
});


@override $PhotoDtoCopyWith<$Res>? get photo;

}
/// @nodoc
class __$PublicStaffDtoCopyWithImpl<$Res>
    implements _$PublicStaffDtoCopyWith<$Res> {
  __$PublicStaffDtoCopyWithImpl(this._self, this._then);

  final _PublicStaffDto _self;
  final $Res Function(_PublicStaffDto) _then;

/// Create a copy of PublicStaffDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? establishmentId = null,Object? displayName = null,Object? roleShort = freezed,Object? roleLong = freezed,Object? bio = freezed,Object? photo = freezed,Object? serviceIds = null,Object? portfolio = null,Object? nextFreeSlot = freezed,Object? timezone = freezed,Object? establishmentSlug = freezed,}) {
  return _then(_PublicStaffDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,establishmentId: null == establishmentId ? _self.establishmentId : establishmentId // ignore: cast_nullable_to_non_nullable
as String,displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,roleShort: freezed == roleShort ? _self.roleShort : roleShort // ignore: cast_nullable_to_non_nullable
as String?,roleLong: freezed == roleLong ? _self.roleLong : roleLong // ignore: cast_nullable_to_non_nullable
as String?,bio: freezed == bio ? _self.bio : bio // ignore: cast_nullable_to_non_nullable
as String?,photo: freezed == photo ? _self.photo : photo // ignore: cast_nullable_to_non_nullable
as PhotoDto?,serviceIds: null == serviceIds ? _self._serviceIds : serviceIds // ignore: cast_nullable_to_non_nullable
as List<String>,portfolio: null == portfolio ? _self._portfolio : portfolio // ignore: cast_nullable_to_non_nullable
as List<PortfolioDto>,nextFreeSlot: freezed == nextFreeSlot ? _self.nextFreeSlot : nextFreeSlot // ignore: cast_nullable_to_non_nullable
as String?,timezone: freezed == timezone ? _self.timezone : timezone // ignore: cast_nullable_to_non_nullable
as String?,establishmentSlug: freezed == establishmentSlug ? _self.establishmentSlug : establishmentSlug // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of PublicStaffDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PhotoDtoCopyWith<$Res>? get photo {
    if (_self.photo == null) {
    return null;
  }

  return $PhotoDtoCopyWith<$Res>(_self.photo!, (value) {
    return _then(_self.copyWith(photo: value));
  });
}
}


/// @nodoc
mixin _$ServiceTypeDto {

 String get id; String get code; String get name; bool get isOther;
/// Create a copy of ServiceTypeDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ServiceTypeDtoCopyWith<ServiceTypeDto> get copyWith => _$ServiceTypeDtoCopyWithImpl<ServiceTypeDto>(this as ServiceTypeDto, _$identity);

  /// Serializes this ServiceTypeDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ServiceTypeDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ServiceTypeDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.code, _this.code) || other.code == _this.code)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.isOther, _this.isOther) || other.isOther == _this.isOther));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ServiceTypeDto;
  return Object.hash(runtimeType,_this.id,_this.code,_this.name,_this.isOther);
}

@override
String toString() {
  final _this = this as ServiceTypeDto;
  return 'ServiceTypeDto(id: ${_this.id}, code: ${_this.code}, name: ${_this.name}, isOther: ${_this.isOther})';
}


}

/// @nodoc
abstract mixin class $ServiceTypeDtoCopyWith<$Res>  {
  factory $ServiceTypeDtoCopyWith(ServiceTypeDto value, $Res Function(ServiceTypeDto) _then) = _$ServiceTypeDtoCopyWithImpl;
@useResult
$Res call({
 String id, String code, String name, bool isOther
});




}
/// @nodoc
class _$ServiceTypeDtoCopyWithImpl<$Res>
    implements $ServiceTypeDtoCopyWith<$Res> {
  _$ServiceTypeDtoCopyWithImpl(this._self, this._then);

  final ServiceTypeDto _self;
  final $Res Function(ServiceTypeDto) _then;

/// Create a copy of ServiceTypeDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? code = null,Object? name = null,Object? isOther = null,}) {
  return _then(ServiceTypeDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,isOther: null == isOther ? _self.isOther : isOther // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [ServiceTypeDto].
extension ServiceTypeDtoPatterns on ServiceTypeDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ServiceTypeDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ServiceTypeDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ServiceTypeDto value)  $default,){
final _that = this;
switch (_that) {
case _ServiceTypeDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ServiceTypeDto value)?  $default,){
final _that = this;
switch (_that) {
case _ServiceTypeDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String code,  String name,  bool isOther)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ServiceTypeDto() when $default != null:
return $default(_that.id,_that.code,_that.name,_that.isOther);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String code,  String name,  bool isOther)  $default,) {final _that = this;
switch (_that) {
case _ServiceTypeDto():
return $default(_that.id,_that.code,_that.name,_that.isOther);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String code,  String name,  bool isOther)?  $default,) {final _that = this;
switch (_that) {
case _ServiceTypeDto() when $default != null:
return $default(_that.id,_that.code,_that.name,_that.isOther);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ServiceTypeDto implements ServiceTypeDto {
  const _ServiceTypeDto({required this.id, required this.code, required this.name, this.isOther = false});
  factory _ServiceTypeDto.fromJson(Map<String, dynamic> json) => _$ServiceTypeDtoFromJson(json);

@override final  String id;
@override final  String code;
@override final  String name;
@override@JsonKey() final  bool isOther;

/// Create a copy of ServiceTypeDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ServiceTypeDtoCopyWith<_ServiceTypeDto> get copyWith => __$ServiceTypeDtoCopyWithImpl<_ServiceTypeDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ServiceTypeDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ServiceTypeDto&&(identical(other.id, id) || other.id == id)&&(identical(other.code, code) || other.code == code)&&(identical(other.name, name) || other.name == name)&&(identical(other.isOther, isOther) || other.isOther == isOther));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,code,name,isOther);
}

@override
String toString() {
    return 'ServiceTypeDto(id: $id, code: $code, name: $name, isOther: $isOther)';
}


}

/// @nodoc
abstract mixin class _$ServiceTypeDtoCopyWith<$Res> implements $ServiceTypeDtoCopyWith<$Res> {
  factory _$ServiceTypeDtoCopyWith(_ServiceTypeDto value, $Res Function(_ServiceTypeDto) _then) = __$ServiceTypeDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String code, String name, bool isOther
});




}
/// @nodoc
class __$ServiceTypeDtoCopyWithImpl<$Res>
    implements _$ServiceTypeDtoCopyWith<$Res> {
  __$ServiceTypeDtoCopyWithImpl(this._self, this._then);

  final _ServiceTypeDto _self;
  final $Res Function(_ServiceTypeDto) _then;

/// Create a copy of ServiceTypeDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? code = null,Object? name = null,Object? isOther = null,}) {
  return _then(_ServiceTypeDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,isOther: null == isOther ? _self.isOther : isOther // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$NicheDto {

 String get code; String get name; String? get imagePath; int get listedPlaceCount; List<ServiceTypeDto> get types;
/// Create a copy of NicheDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NicheDtoCopyWith<NicheDto> get copyWith => _$NicheDtoCopyWithImpl<NicheDto>(this as NicheDto, _$identity);

  /// Serializes this NicheDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as NicheDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NicheDto&&(identical(other.code, _this.code) || other.code == _this.code)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.imagePath, _this.imagePath) || other.imagePath == _this.imagePath)&&(identical(other.listedPlaceCount, _this.listedPlaceCount) || other.listedPlaceCount == _this.listedPlaceCount)&&const DeepCollectionEquality().equals(other.types, _this.types));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as NicheDto;
  return Object.hash(runtimeType,_this.code,_this.name,_this.imagePath,_this.listedPlaceCount,const DeepCollectionEquality().hash(_this.types));
}

@override
String toString() {
  final _this = this as NicheDto;
  return 'NicheDto(code: ${_this.code}, name: ${_this.name}, imagePath: ${_this.imagePath}, listedPlaceCount: ${_this.listedPlaceCount}, types: ${_this.types})';
}


}

/// @nodoc
abstract mixin class $NicheDtoCopyWith<$Res>  {
  factory $NicheDtoCopyWith(NicheDto value, $Res Function(NicheDto) _then) = _$NicheDtoCopyWithImpl;
@useResult
$Res call({
 String code, String name, String? imagePath, int listedPlaceCount, List<ServiceTypeDto> types
});




}
/// @nodoc
class _$NicheDtoCopyWithImpl<$Res>
    implements $NicheDtoCopyWith<$Res> {
  _$NicheDtoCopyWithImpl(this._self, this._then);

  final NicheDto _self;
  final $Res Function(NicheDto) _then;

/// Create a copy of NicheDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? code = null,Object? name = null,Object? imagePath = freezed,Object? listedPlaceCount = null,Object? types = null,}) {
  return _then(NicheDto(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,imagePath: freezed == imagePath ? _self.imagePath : imagePath // ignore: cast_nullable_to_non_nullable
as String?,listedPlaceCount: null == listedPlaceCount ? _self.listedPlaceCount : listedPlaceCount // ignore: cast_nullable_to_non_nullable
as int,types: null == types ? _self.types : types // ignore: cast_nullable_to_non_nullable
as List<ServiceTypeDto>,
  ));
}

}


/// Adds pattern-matching-related methods to [NicheDto].
extension NicheDtoPatterns on NicheDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NicheDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NicheDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NicheDto value)  $default,){
final _that = this;
switch (_that) {
case _NicheDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NicheDto value)?  $default,){
final _that = this;
switch (_that) {
case _NicheDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String code,  String name,  String? imagePath,  int listedPlaceCount,  List<ServiceTypeDto> types)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NicheDto() when $default != null:
return $default(_that.code,_that.name,_that.imagePath,_that.listedPlaceCount,_that.types);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String code,  String name,  String? imagePath,  int listedPlaceCount,  List<ServiceTypeDto> types)  $default,) {final _that = this;
switch (_that) {
case _NicheDto():
return $default(_that.code,_that.name,_that.imagePath,_that.listedPlaceCount,_that.types);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String code,  String name,  String? imagePath,  int listedPlaceCount,  List<ServiceTypeDto> types)?  $default,) {final _that = this;
switch (_that) {
case _NicheDto() when $default != null:
return $default(_that.code,_that.name,_that.imagePath,_that.listedPlaceCount,_that.types);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _NicheDto implements NicheDto {
  const _NicheDto({required this.code, required this.name, this.imagePath, this.listedPlaceCount = 0,  List<ServiceTypeDto> types = const <ServiceTypeDto>[]}): _types = types;
  factory _NicheDto.fromJson(Map<String, dynamic> json) => _$NicheDtoFromJson(json);

@override final  String code;
@override final  String name;
@override final  String? imagePath;
@override@JsonKey() final  int listedPlaceCount;
 final  List<ServiceTypeDto> _types;
@override@JsonKey() List<ServiceTypeDto> get types {
  if (_types is EqualUnmodifiableListView) return _types;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_types);
}


/// Create a copy of NicheDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NicheDtoCopyWith<_NicheDto> get copyWith => __$NicheDtoCopyWithImpl<_NicheDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$NicheDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NicheDto&&(identical(other.code, code) || other.code == code)&&(identical(other.name, name) || other.name == name)&&(identical(other.imagePath, imagePath) || other.imagePath == imagePath)&&(identical(other.listedPlaceCount, listedPlaceCount) || other.listedPlaceCount == listedPlaceCount)&&const DeepCollectionEquality().equals(other.types, _types));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,code,name,imagePath,listedPlaceCount,const DeepCollectionEquality().hash(_types));
}

@override
String toString() {
    return 'NicheDto(code: $code, name: $name, imagePath: $imagePath, listedPlaceCount: $listedPlaceCount, types: $types)';
}


}

/// @nodoc
abstract mixin class _$NicheDtoCopyWith<$Res> implements $NicheDtoCopyWith<$Res> {
  factory _$NicheDtoCopyWith(_NicheDto value, $Res Function(_NicheDto) _then) = __$NicheDtoCopyWithImpl;
@override @useResult
$Res call({
 String code, String name, String? imagePath, int listedPlaceCount, List<ServiceTypeDto> types
});




}
/// @nodoc
class __$NicheDtoCopyWithImpl<$Res>
    implements _$NicheDtoCopyWith<$Res> {
  __$NicheDtoCopyWithImpl(this._self, this._then);

  final _NicheDto _self;
  final $Res Function(_NicheDto) _then;

/// Create a copy of NicheDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? code = null,Object? name = null,Object? imagePath = freezed,Object? listedPlaceCount = null,Object? types = null,}) {
  return _then(_NicheDto(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,imagePath: freezed == imagePath ? _self.imagePath : imagePath // ignore: cast_nullable_to_non_nullable
as String?,listedPlaceCount: null == listedPlaceCount ? _self.listedPlaceCount : listedPlaceCount // ignore: cast_nullable_to_non_nullable
as int,types: null == types ? _self._types : types // ignore: cast_nullable_to_non_nullable
as List<ServiceTypeDto>,
  ));
}


}


/// @nodoc
mixin _$CityDto {

 String get name; double get latitude; double get longitude; String? get state;
/// Create a copy of CityDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CityDtoCopyWith<CityDto> get copyWith => _$CityDtoCopyWithImpl<CityDto>(this as CityDto, _$identity);

  /// Serializes this CityDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CityDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CityDto&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.latitude, _this.latitude) || other.latitude == _this.latitude)&&(identical(other.longitude, _this.longitude) || other.longitude == _this.longitude)&&(identical(other.state, _this.state) || other.state == _this.state));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CityDto;
  return Object.hash(runtimeType,_this.name,_this.latitude,_this.longitude,_this.state);
}

@override
String toString() {
  final _this = this as CityDto;
  return 'CityDto(name: ${_this.name}, latitude: ${_this.latitude}, longitude: ${_this.longitude}, state: ${_this.state})';
}


}

/// @nodoc
abstract mixin class $CityDtoCopyWith<$Res>  {
  factory $CityDtoCopyWith(CityDto value, $Res Function(CityDto) _then) = _$CityDtoCopyWithImpl;
@useResult
$Res call({
 String name, double latitude, double longitude, String? state
});




}
/// @nodoc
class _$CityDtoCopyWithImpl<$Res>
    implements $CityDtoCopyWith<$Res> {
  _$CityDtoCopyWithImpl(this._self, this._then);

  final CityDto _self;
  final $Res Function(CityDto) _then;

/// Create a copy of CityDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? latitude = null,Object? longitude = null,Object? state = freezed,}) {
  return _then(CityDto(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,latitude: null == latitude ? _self.latitude : latitude // ignore: cast_nullable_to_non_nullable
as double,longitude: null == longitude ? _self.longitude : longitude // ignore: cast_nullable_to_non_nullable
as double,state: freezed == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [CityDto].
extension CityDtoPatterns on CityDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CityDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CityDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CityDto value)  $default,){
final _that = this;
switch (_that) {
case _CityDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CityDto value)?  $default,){
final _that = this;
switch (_that) {
case _CityDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  double latitude,  double longitude,  String? state)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CityDto() when $default != null:
return $default(_that.name,_that.latitude,_that.longitude,_that.state);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  double latitude,  double longitude,  String? state)  $default,) {final _that = this;
switch (_that) {
case _CityDto():
return $default(_that.name,_that.latitude,_that.longitude,_that.state);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  double latitude,  double longitude,  String? state)?  $default,) {final _that = this;
switch (_that) {
case _CityDto() when $default != null:
return $default(_that.name,_that.latitude,_that.longitude,_that.state);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CityDto implements CityDto {
  const _CityDto({required this.name, required this.latitude, required this.longitude, this.state});
  factory _CityDto.fromJson(Map<String, dynamic> json) => _$CityDtoFromJson(json);

@override final  String name;
@override final  double latitude;
@override final  double longitude;
@override final  String? state;

/// Create a copy of CityDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CityDtoCopyWith<_CityDto> get copyWith => __$CityDtoCopyWithImpl<_CityDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CityDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CityDto&&(identical(other.name, name) || other.name == name)&&(identical(other.latitude, latitude) || other.latitude == latitude)&&(identical(other.longitude, longitude) || other.longitude == longitude)&&(identical(other.state, state) || other.state == state));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,name,latitude,longitude,state);
}

@override
String toString() {
    return 'CityDto(name: $name, latitude: $latitude, longitude: $longitude, state: $state)';
}


}

/// @nodoc
abstract mixin class _$CityDtoCopyWith<$Res> implements $CityDtoCopyWith<$Res> {
  factory _$CityDtoCopyWith(_CityDto value, $Res Function(_CityDto) _then) = __$CityDtoCopyWithImpl;
@override @useResult
$Res call({
 String name, double latitude, double longitude, String? state
});




}
/// @nodoc
class __$CityDtoCopyWithImpl<$Res>
    implements _$CityDtoCopyWith<$Res> {
  __$CityDtoCopyWithImpl(this._self, this._then);

  final _CityDto _self;
  final $Res Function(_CityDto) _then;

/// Create a copy of CityDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? latitude = null,Object? longitude = null,Object? state = freezed,}) {
  return _then(_CityDto(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,latitude: null == latitude ? _self.latitude : latitude // ignore: cast_nullable_to_non_nullable
as double,longitude: null == longitude ? _self.longitude : longitude // ignore: cast_nullable_to_non_nullable
as double,state: freezed == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$SearchAnswerDto {

 CityDto get city; List<PublicPlaceDto> get places; int get total; bool get locationKnown; List<String> get alternatives;
/// Create a copy of SearchAnswerDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SearchAnswerDtoCopyWith<SearchAnswerDto> get copyWith => _$SearchAnswerDtoCopyWithImpl<SearchAnswerDto>(this as SearchAnswerDto, _$identity);

  /// Serializes this SearchAnswerDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SearchAnswerDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SearchAnswerDto&&(identical(other.city, _this.city) || other.city == _this.city)&&const DeepCollectionEquality().equals(other.places, _this.places)&&(identical(other.total, _this.total) || other.total == _this.total)&&(identical(other.locationKnown, _this.locationKnown) || other.locationKnown == _this.locationKnown)&&const DeepCollectionEquality().equals(other.alternatives, _this.alternatives));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SearchAnswerDto;
  return Object.hash(runtimeType,_this.city,const DeepCollectionEquality().hash(_this.places),_this.total,_this.locationKnown,const DeepCollectionEquality().hash(_this.alternatives));
}

@override
String toString() {
  final _this = this as SearchAnswerDto;
  return 'SearchAnswerDto(city: ${_this.city}, places: ${_this.places}, total: ${_this.total}, locationKnown: ${_this.locationKnown}, alternatives: ${_this.alternatives})';
}


}

/// @nodoc
abstract mixin class $SearchAnswerDtoCopyWith<$Res>  {
  factory $SearchAnswerDtoCopyWith(SearchAnswerDto value, $Res Function(SearchAnswerDto) _then) = _$SearchAnswerDtoCopyWithImpl;
@useResult
$Res call({
 CityDto city, List<PublicPlaceDto> places, int total, bool locationKnown, List<String> alternatives
});


$CityDtoCopyWith<$Res> get city;

}
/// @nodoc
class _$SearchAnswerDtoCopyWithImpl<$Res>
    implements $SearchAnswerDtoCopyWith<$Res> {
  _$SearchAnswerDtoCopyWithImpl(this._self, this._then);

  final SearchAnswerDto _self;
  final $Res Function(SearchAnswerDto) _then;

/// Create a copy of SearchAnswerDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? city = null,Object? places = null,Object? total = null,Object? locationKnown = null,Object? alternatives = null,}) {
  return _then(SearchAnswerDto(
city: null == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as CityDto,places: null == places ? _self.places : places // ignore: cast_nullable_to_non_nullable
as List<PublicPlaceDto>,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,locationKnown: null == locationKnown ? _self.locationKnown : locationKnown // ignore: cast_nullable_to_non_nullable
as bool,alternatives: null == alternatives ? _self.alternatives : alternatives // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}
/// Create a copy of SearchAnswerDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CityDtoCopyWith<$Res> get city {
  
  return $CityDtoCopyWith<$Res>(_self.city, (value) {
    return _then(_self.copyWith(city: value));
  });
}
}


/// Adds pattern-matching-related methods to [SearchAnswerDto].
extension SearchAnswerDtoPatterns on SearchAnswerDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SearchAnswerDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SearchAnswerDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SearchAnswerDto value)  $default,){
final _that = this;
switch (_that) {
case _SearchAnswerDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SearchAnswerDto value)?  $default,){
final _that = this;
switch (_that) {
case _SearchAnswerDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( CityDto city,  List<PublicPlaceDto> places,  int total,  bool locationKnown,  List<String> alternatives)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SearchAnswerDto() when $default != null:
return $default(_that.city,_that.places,_that.total,_that.locationKnown,_that.alternatives);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( CityDto city,  List<PublicPlaceDto> places,  int total,  bool locationKnown,  List<String> alternatives)  $default,) {final _that = this;
switch (_that) {
case _SearchAnswerDto():
return $default(_that.city,_that.places,_that.total,_that.locationKnown,_that.alternatives);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( CityDto city,  List<PublicPlaceDto> places,  int total,  bool locationKnown,  List<String> alternatives)?  $default,) {final _that = this;
switch (_that) {
case _SearchAnswerDto() when $default != null:
return $default(_that.city,_that.places,_that.total,_that.locationKnown,_that.alternatives);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SearchAnswerDto implements SearchAnswerDto {
  const _SearchAnswerDto({required this.city,  List<PublicPlaceDto> places = const <PublicPlaceDto>[], this.total = 0, this.locationKnown = false,  List<String> alternatives = const <String>[]}): _places = places,_alternatives = alternatives;
  factory _SearchAnswerDto.fromJson(Map<String, dynamic> json) => _$SearchAnswerDtoFromJson(json);

@override final  CityDto city;
 final  List<PublicPlaceDto> _places;
@override@JsonKey() List<PublicPlaceDto> get places {
  if (_places is EqualUnmodifiableListView) return _places;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_places);
}

@override@JsonKey() final  int total;
@override@JsonKey() final  bool locationKnown;
 final  List<String> _alternatives;
@override@JsonKey() List<String> get alternatives {
  if (_alternatives is EqualUnmodifiableListView) return _alternatives;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_alternatives);
}


/// Create a copy of SearchAnswerDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SearchAnswerDtoCopyWith<_SearchAnswerDto> get copyWith => __$SearchAnswerDtoCopyWithImpl<_SearchAnswerDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SearchAnswerDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SearchAnswerDto&&(identical(other.city, city) || other.city == city)&&const DeepCollectionEquality().equals(other.places, _places)&&(identical(other.total, total) || other.total == total)&&(identical(other.locationKnown, locationKnown) || other.locationKnown == locationKnown)&&const DeepCollectionEquality().equals(other.alternatives, _alternatives));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,city,const DeepCollectionEquality().hash(_places),total,locationKnown,const DeepCollectionEquality().hash(_alternatives));
}

@override
String toString() {
    return 'SearchAnswerDto(city: $city, places: $places, total: $total, locationKnown: $locationKnown, alternatives: $alternatives)';
}


}

/// @nodoc
abstract mixin class _$SearchAnswerDtoCopyWith<$Res> implements $SearchAnswerDtoCopyWith<$Res> {
  factory _$SearchAnswerDtoCopyWith(_SearchAnswerDto value, $Res Function(_SearchAnswerDto) _then) = __$SearchAnswerDtoCopyWithImpl;
@override @useResult
$Res call({
 CityDto city, List<PublicPlaceDto> places, int total, bool locationKnown, List<String> alternatives
});


@override $CityDtoCopyWith<$Res> get city;

}
/// @nodoc
class __$SearchAnswerDtoCopyWithImpl<$Res>
    implements _$SearchAnswerDtoCopyWith<$Res> {
  __$SearchAnswerDtoCopyWithImpl(this._self, this._then);

  final _SearchAnswerDto _self;
  final $Res Function(_SearchAnswerDto) _then;

/// Create a copy of SearchAnswerDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? city = null,Object? places = null,Object? total = null,Object? locationKnown = null,Object? alternatives = null,}) {
  return _then(_SearchAnswerDto(
city: null == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as CityDto,places: null == places ? _self._places : places // ignore: cast_nullable_to_non_nullable
as List<PublicPlaceDto>,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,locationKnown: null == locationKnown ? _self.locationKnown : locationKnown // ignore: cast_nullable_to_non_nullable
as bool,alternatives: null == alternatives ? _self._alternatives : alternatives // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

/// Create a copy of SearchAnswerDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CityDtoCopyWith<$Res> get city {
  
  return $CityDtoCopyWith<$Res>(_self.city, (value) {
    return _then(_self.copyWith(city: value));
  });
}
}


/// @nodoc
mixin _$SuggestedTypeDto {

 String get name; String get nicheName; int get placeCount; String? get nicheCode;
/// Create a copy of SuggestedTypeDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SuggestedTypeDtoCopyWith<SuggestedTypeDto> get copyWith => _$SuggestedTypeDtoCopyWithImpl<SuggestedTypeDto>(this as SuggestedTypeDto, _$identity);

  /// Serializes this SuggestedTypeDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SuggestedTypeDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SuggestedTypeDto&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.nicheName, _this.nicheName) || other.nicheName == _this.nicheName)&&(identical(other.placeCount, _this.placeCount) || other.placeCount == _this.placeCount)&&(identical(other.nicheCode, _this.nicheCode) || other.nicheCode == _this.nicheCode));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SuggestedTypeDto;
  return Object.hash(runtimeType,_this.name,_this.nicheName,_this.placeCount,_this.nicheCode);
}

@override
String toString() {
  final _this = this as SuggestedTypeDto;
  return 'SuggestedTypeDto(name: ${_this.name}, nicheName: ${_this.nicheName}, placeCount: ${_this.placeCount}, nicheCode: ${_this.nicheCode})';
}


}

/// @nodoc
abstract mixin class $SuggestedTypeDtoCopyWith<$Res>  {
  factory $SuggestedTypeDtoCopyWith(SuggestedTypeDto value, $Res Function(SuggestedTypeDto) _then) = _$SuggestedTypeDtoCopyWithImpl;
@useResult
$Res call({
 String name, String nicheName, int placeCount, String? nicheCode
});




}
/// @nodoc
class _$SuggestedTypeDtoCopyWithImpl<$Res>
    implements $SuggestedTypeDtoCopyWith<$Res> {
  _$SuggestedTypeDtoCopyWithImpl(this._self, this._then);

  final SuggestedTypeDto _self;
  final $Res Function(SuggestedTypeDto) _then;

/// Create a copy of SuggestedTypeDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? nicheName = null,Object? placeCount = null,Object? nicheCode = freezed,}) {
  return _then(SuggestedTypeDto(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,nicheName: null == nicheName ? _self.nicheName : nicheName // ignore: cast_nullable_to_non_nullable
as String,placeCount: null == placeCount ? _self.placeCount : placeCount // ignore: cast_nullable_to_non_nullable
as int,nicheCode: freezed == nicheCode ? _self.nicheCode : nicheCode // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [SuggestedTypeDto].
extension SuggestedTypeDtoPatterns on SuggestedTypeDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SuggestedTypeDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SuggestedTypeDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SuggestedTypeDto value)  $default,){
final _that = this;
switch (_that) {
case _SuggestedTypeDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SuggestedTypeDto value)?  $default,){
final _that = this;
switch (_that) {
case _SuggestedTypeDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  String nicheName,  int placeCount,  String? nicheCode)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SuggestedTypeDto() when $default != null:
return $default(_that.name,_that.nicheName,_that.placeCount,_that.nicheCode);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  String nicheName,  int placeCount,  String? nicheCode)  $default,) {final _that = this;
switch (_that) {
case _SuggestedTypeDto():
return $default(_that.name,_that.nicheName,_that.placeCount,_that.nicheCode);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  String nicheName,  int placeCount,  String? nicheCode)?  $default,) {final _that = this;
switch (_that) {
case _SuggestedTypeDto() when $default != null:
return $default(_that.name,_that.nicheName,_that.placeCount,_that.nicheCode);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SuggestedTypeDto implements SuggestedTypeDto {
  const _SuggestedTypeDto({required this.name, required this.nicheName, required this.placeCount, this.nicheCode});
  factory _SuggestedTypeDto.fromJson(Map<String, dynamic> json) => _$SuggestedTypeDtoFromJson(json);

@override final  String name;
@override final  String nicheName;
@override final  int placeCount;
@override final  String? nicheCode;

/// Create a copy of SuggestedTypeDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SuggestedTypeDtoCopyWith<_SuggestedTypeDto> get copyWith => __$SuggestedTypeDtoCopyWithImpl<_SuggestedTypeDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SuggestedTypeDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SuggestedTypeDto&&(identical(other.name, name) || other.name == name)&&(identical(other.nicheName, nicheName) || other.nicheName == nicheName)&&(identical(other.placeCount, placeCount) || other.placeCount == placeCount)&&(identical(other.nicheCode, nicheCode) || other.nicheCode == nicheCode));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,name,nicheName,placeCount,nicheCode);
}

@override
String toString() {
    return 'SuggestedTypeDto(name: $name, nicheName: $nicheName, placeCount: $placeCount, nicheCode: $nicheCode)';
}


}

/// @nodoc
abstract mixin class _$SuggestedTypeDtoCopyWith<$Res> implements $SuggestedTypeDtoCopyWith<$Res> {
  factory _$SuggestedTypeDtoCopyWith(_SuggestedTypeDto value, $Res Function(_SuggestedTypeDto) _then) = __$SuggestedTypeDtoCopyWithImpl;
@override @useResult
$Res call({
 String name, String nicheName, int placeCount, String? nicheCode
});




}
/// @nodoc
class __$SuggestedTypeDtoCopyWithImpl<$Res>
    implements _$SuggestedTypeDtoCopyWith<$Res> {
  __$SuggestedTypeDtoCopyWithImpl(this._self, this._then);

  final _SuggestedTypeDto _self;
  final $Res Function(_SuggestedTypeDto) _then;

/// Create a copy of SuggestedTypeDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? nicheName = null,Object? placeCount = null,Object? nicheCode = freezed,}) {
  return _then(_SuggestedTypeDto(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,nicheName: null == nicheName ? _self.nicheName : nicheName // ignore: cast_nullable_to_non_nullable
as String,placeCount: null == placeCount ? _self.placeCount : placeCount // ignore: cast_nullable_to_non_nullable
as int,nicheCode: freezed == nicheCode ? _self.nicheCode : nicheCode // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$SuggestAnswerDto {

 List<SuggestedTypeDto> get serviceTypes; List<PublicPlaceDto> get places;/// Up to 3 places near with a free time still today (spec 005, M13).
 List<PublicPlaceDto> get placesWithSlotToday;
/// Create a copy of SuggestAnswerDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SuggestAnswerDtoCopyWith<SuggestAnswerDto> get copyWith => _$SuggestAnswerDtoCopyWithImpl<SuggestAnswerDto>(this as SuggestAnswerDto, _$identity);

  /// Serializes this SuggestAnswerDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SuggestAnswerDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SuggestAnswerDto&&const DeepCollectionEquality().equals(other.serviceTypes, _this.serviceTypes)&&const DeepCollectionEquality().equals(other.places, _this.places)&&const DeepCollectionEquality().equals(other.placesWithSlotToday, _this.placesWithSlotToday));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SuggestAnswerDto;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.serviceTypes),const DeepCollectionEquality().hash(_this.places),const DeepCollectionEquality().hash(_this.placesWithSlotToday));
}

@override
String toString() {
  final _this = this as SuggestAnswerDto;
  return 'SuggestAnswerDto(serviceTypes: ${_this.serviceTypes}, places: ${_this.places}, placesWithSlotToday: ${_this.placesWithSlotToday})';
}


}

/// @nodoc
abstract mixin class $SuggestAnswerDtoCopyWith<$Res>  {
  factory $SuggestAnswerDtoCopyWith(SuggestAnswerDto value, $Res Function(SuggestAnswerDto) _then) = _$SuggestAnswerDtoCopyWithImpl;
@useResult
$Res call({
 List<SuggestedTypeDto> serviceTypes, List<PublicPlaceDto> places, List<PublicPlaceDto> placesWithSlotToday
});




}
/// @nodoc
class _$SuggestAnswerDtoCopyWithImpl<$Res>
    implements $SuggestAnswerDtoCopyWith<$Res> {
  _$SuggestAnswerDtoCopyWithImpl(this._self, this._then);

  final SuggestAnswerDto _self;
  final $Res Function(SuggestAnswerDto) _then;

/// Create a copy of SuggestAnswerDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? serviceTypes = null,Object? places = null,Object? placesWithSlotToday = null,}) {
  return _then(SuggestAnswerDto(
serviceTypes: null == serviceTypes ? _self.serviceTypes : serviceTypes // ignore: cast_nullable_to_non_nullable
as List<SuggestedTypeDto>,places: null == places ? _self.places : places // ignore: cast_nullable_to_non_nullable
as List<PublicPlaceDto>,placesWithSlotToday: null == placesWithSlotToday ? _self.placesWithSlotToday : placesWithSlotToday // ignore: cast_nullable_to_non_nullable
as List<PublicPlaceDto>,
  ));
}

}


/// Adds pattern-matching-related methods to [SuggestAnswerDto].
extension SuggestAnswerDtoPatterns on SuggestAnswerDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SuggestAnswerDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SuggestAnswerDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SuggestAnswerDto value)  $default,){
final _that = this;
switch (_that) {
case _SuggestAnswerDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SuggestAnswerDto value)?  $default,){
final _that = this;
switch (_that) {
case _SuggestAnswerDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<SuggestedTypeDto> serviceTypes,  List<PublicPlaceDto> places,  List<PublicPlaceDto> placesWithSlotToday)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SuggestAnswerDto() when $default != null:
return $default(_that.serviceTypes,_that.places,_that.placesWithSlotToday);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<SuggestedTypeDto> serviceTypes,  List<PublicPlaceDto> places,  List<PublicPlaceDto> placesWithSlotToday)  $default,) {final _that = this;
switch (_that) {
case _SuggestAnswerDto():
return $default(_that.serviceTypes,_that.places,_that.placesWithSlotToday);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<SuggestedTypeDto> serviceTypes,  List<PublicPlaceDto> places,  List<PublicPlaceDto> placesWithSlotToday)?  $default,) {final _that = this;
switch (_that) {
case _SuggestAnswerDto() when $default != null:
return $default(_that.serviceTypes,_that.places,_that.placesWithSlotToday);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SuggestAnswerDto implements SuggestAnswerDto {
  const _SuggestAnswerDto({ List<SuggestedTypeDto> serviceTypes = const <SuggestedTypeDto>[],  List<PublicPlaceDto> places = const <PublicPlaceDto>[],  List<PublicPlaceDto> placesWithSlotToday = const <PublicPlaceDto>[]}): _serviceTypes = serviceTypes,_places = places,_placesWithSlotToday = placesWithSlotToday;
  factory _SuggestAnswerDto.fromJson(Map<String, dynamic> json) => _$SuggestAnswerDtoFromJson(json);

 final  List<SuggestedTypeDto> _serviceTypes;
@override@JsonKey() List<SuggestedTypeDto> get serviceTypes {
  if (_serviceTypes is EqualUnmodifiableListView) return _serviceTypes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_serviceTypes);
}

 final  List<PublicPlaceDto> _places;
@override@JsonKey() List<PublicPlaceDto> get places {
  if (_places is EqualUnmodifiableListView) return _places;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_places);
}

/// Up to 3 places near with a free time still today (spec 005, M13).
 final  List<PublicPlaceDto> _placesWithSlotToday;
/// Up to 3 places near with a free time still today (spec 005, M13).
@override@JsonKey() List<PublicPlaceDto> get placesWithSlotToday {
  if (_placesWithSlotToday is EqualUnmodifiableListView) return _placesWithSlotToday;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_placesWithSlotToday);
}


/// Create a copy of SuggestAnswerDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SuggestAnswerDtoCopyWith<_SuggestAnswerDto> get copyWith => __$SuggestAnswerDtoCopyWithImpl<_SuggestAnswerDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SuggestAnswerDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SuggestAnswerDto&&const DeepCollectionEquality().equals(other.serviceTypes, _serviceTypes)&&const DeepCollectionEquality().equals(other.places, _places)&&const DeepCollectionEquality().equals(other.placesWithSlotToday, _placesWithSlotToday));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_serviceTypes),const DeepCollectionEquality().hash(_places),const DeepCollectionEquality().hash(_placesWithSlotToday));
}

@override
String toString() {
    return 'SuggestAnswerDto(serviceTypes: $serviceTypes, places: $places, placesWithSlotToday: $placesWithSlotToday)';
}


}

/// @nodoc
abstract mixin class _$SuggestAnswerDtoCopyWith<$Res> implements $SuggestAnswerDtoCopyWith<$Res> {
  factory _$SuggestAnswerDtoCopyWith(_SuggestAnswerDto value, $Res Function(_SuggestAnswerDto) _then) = __$SuggestAnswerDtoCopyWithImpl;
@override @useResult
$Res call({
 List<SuggestedTypeDto> serviceTypes, List<PublicPlaceDto> places, List<PublicPlaceDto> placesWithSlotToday
});




}
/// @nodoc
class __$SuggestAnswerDtoCopyWithImpl<$Res>
    implements _$SuggestAnswerDtoCopyWith<$Res> {
  __$SuggestAnswerDtoCopyWithImpl(this._self, this._then);

  final _SuggestAnswerDto _self;
  final $Res Function(_SuggestAnswerDto) _then;

/// Create a copy of SuggestAnswerDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? serviceTypes = null,Object? places = null,Object? placesWithSlotToday = null,}) {
  return _then(_SuggestAnswerDto(
serviceTypes: null == serviceTypes ? _self._serviceTypes : serviceTypes // ignore: cast_nullable_to_non_nullable
as List<SuggestedTypeDto>,places: null == places ? _self._places : places // ignore: cast_nullable_to_non_nullable
as List<PublicPlaceDto>,placesWithSlotToday: null == placesWithSlotToday ? _self._placesWithSlotToday : placesWithSlotToday // ignore: cast_nullable_to_non_nullable
as List<PublicPlaceDto>,
  ));
}


}

// dart format on
