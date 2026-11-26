// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'availability_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AvailabilityDayDto {

/// The day of the calendar of the place, as midnight UTC of that date.
 DateTime get date;/// `available`, `few`, `full` or `closed`.
 String get level;
/// Create a copy of AvailabilityDayDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AvailabilityDayDtoCopyWith<AvailabilityDayDto> get copyWith => _$AvailabilityDayDtoCopyWithImpl<AvailabilityDayDto>(this as AvailabilityDayDto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AvailabilityDayDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AvailabilityDayDto&&(identical(other.date, _this.date) || other.date == _this.date)&&(identical(other.level, _this.level) || other.level == _this.level));
}


@override
int get hashCode {
  final _this = this as AvailabilityDayDto;
  return Object.hash(runtimeType,_this.date,_this.level);
}

@override
String toString() {
  final _this = this as AvailabilityDayDto;
  return 'AvailabilityDayDto(date: ${_this.date}, level: ${_this.level})';
}


}

/// @nodoc
abstract mixin class $AvailabilityDayDtoCopyWith<$Res>  {
  factory $AvailabilityDayDtoCopyWith(AvailabilityDayDto value, $Res Function(AvailabilityDayDto) _then) = _$AvailabilityDayDtoCopyWithImpl;
@useResult
$Res call({
 DateTime date, String level
});




}
/// @nodoc
class _$AvailabilityDayDtoCopyWithImpl<$Res>
    implements $AvailabilityDayDtoCopyWith<$Res> {
  _$AvailabilityDayDtoCopyWithImpl(this._self, this._then);

  final AvailabilityDayDto _self;
  final $Res Function(AvailabilityDayDto) _then;

/// Create a copy of AvailabilityDayDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? date = null,Object? level = null,}) {
  return _then(AvailabilityDayDto(
date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,level: null == level ? _self.level : level // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [AvailabilityDayDto].
extension AvailabilityDayDtoPatterns on AvailabilityDayDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AvailabilityDayDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AvailabilityDayDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AvailabilityDayDto value)  $default,){
final _that = this;
switch (_that) {
case _AvailabilityDayDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AvailabilityDayDto value)?  $default,){
final _that = this;
switch (_that) {
case _AvailabilityDayDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DateTime date,  String level)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AvailabilityDayDto() when $default != null:
return $default(_that.date,_that.level);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DateTime date,  String level)  $default,) {final _that = this;
switch (_that) {
case _AvailabilityDayDto():
return $default(_that.date,_that.level);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DateTime date,  String level)?  $default,) {final _that = this;
switch (_that) {
case _AvailabilityDayDto() when $default != null:
return $default(_that.date,_that.level);case _:
  return null;

}
}

}

/// @nodoc


class _AvailabilityDayDto implements AvailabilityDayDto {
  const _AvailabilityDayDto({required this.date, required this.level});
  

/// The day of the calendar of the place, as midnight UTC of that date.
@override final  DateTime date;
/// `available`, `few`, `full` or `closed`.
@override final  String level;

/// Create a copy of AvailabilityDayDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AvailabilityDayDtoCopyWith<_AvailabilityDayDto> get copyWith => __$AvailabilityDayDtoCopyWithImpl<_AvailabilityDayDto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AvailabilityDayDto&&(identical(other.date, date) || other.date == date)&&(identical(other.level, level) || other.level == level));
}


@override
int get hashCode {
    return Object.hash(runtimeType,date,level);
}

@override
String toString() {
    return 'AvailabilityDayDto(date: $date, level: $level)';
}


}

/// @nodoc
abstract mixin class _$AvailabilityDayDtoCopyWith<$Res> implements $AvailabilityDayDtoCopyWith<$Res> {
  factory _$AvailabilityDayDtoCopyWith(_AvailabilityDayDto value, $Res Function(_AvailabilityDayDto) _then) = __$AvailabilityDayDtoCopyWithImpl;
@override @useResult
$Res call({
 DateTime date, String level
});




}
/// @nodoc
class __$AvailabilityDayDtoCopyWithImpl<$Res>
    implements _$AvailabilityDayDtoCopyWith<$Res> {
  __$AvailabilityDayDtoCopyWithImpl(this._self, this._then);

  final _AvailabilityDayDto _self;
  final $Res Function(_AvailabilityDayDto) _then;

/// Create a copy of AvailabilityDayDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? date = null,Object? level = null,}) {
  return _then(_AvailabilityDayDto(
date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,level: null == level ? _self.level : level // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$AvailabilityMonthDto {

 int get year; int get month;/// Today in the place, as midnight UTC of that date.
 DateTime get today; bool get hasPrevious; bool get hasNext; List<AvailabilityDayDto> get days;/// The IANA zone of the place, when the answer brings it (the
/// functions of a move do).
 String? get timezone;
/// Create a copy of AvailabilityMonthDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AvailabilityMonthDtoCopyWith<AvailabilityMonthDto> get copyWith => _$AvailabilityMonthDtoCopyWithImpl<AvailabilityMonthDto>(this as AvailabilityMonthDto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AvailabilityMonthDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AvailabilityMonthDto&&(identical(other.year, _this.year) || other.year == _this.year)&&(identical(other.month, _this.month) || other.month == _this.month)&&(identical(other.today, _this.today) || other.today == _this.today)&&(identical(other.hasPrevious, _this.hasPrevious) || other.hasPrevious == _this.hasPrevious)&&(identical(other.hasNext, _this.hasNext) || other.hasNext == _this.hasNext)&&const DeepCollectionEquality().equals(other.days, _this.days)&&(identical(other.timezone, _this.timezone) || other.timezone == _this.timezone));
}


@override
int get hashCode {
  final _this = this as AvailabilityMonthDto;
  return Object.hash(runtimeType,_this.year,_this.month,_this.today,_this.hasPrevious,_this.hasNext,const DeepCollectionEquality().hash(_this.days),_this.timezone);
}

@override
String toString() {
  final _this = this as AvailabilityMonthDto;
  return 'AvailabilityMonthDto(year: ${_this.year}, month: ${_this.month}, today: ${_this.today}, hasPrevious: ${_this.hasPrevious}, hasNext: ${_this.hasNext}, days: ${_this.days}, timezone: ${_this.timezone})';
}


}

/// @nodoc
abstract mixin class $AvailabilityMonthDtoCopyWith<$Res>  {
  factory $AvailabilityMonthDtoCopyWith(AvailabilityMonthDto value, $Res Function(AvailabilityMonthDto) _then) = _$AvailabilityMonthDtoCopyWithImpl;
@useResult
$Res call({
 int year, int month, DateTime today, bool hasPrevious, bool hasNext, List<AvailabilityDayDto> days, String? timezone
});




}
/// @nodoc
class _$AvailabilityMonthDtoCopyWithImpl<$Res>
    implements $AvailabilityMonthDtoCopyWith<$Res> {
  _$AvailabilityMonthDtoCopyWithImpl(this._self, this._then);

  final AvailabilityMonthDto _self;
  final $Res Function(AvailabilityMonthDto) _then;

/// Create a copy of AvailabilityMonthDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? year = null,Object? month = null,Object? today = null,Object? hasPrevious = null,Object? hasNext = null,Object? days = null,Object? timezone = freezed,}) {
  return _then(AvailabilityMonthDto(
year: null == year ? _self.year : year // ignore: cast_nullable_to_non_nullable
as int,month: null == month ? _self.month : month // ignore: cast_nullable_to_non_nullable
as int,today: null == today ? _self.today : today // ignore: cast_nullable_to_non_nullable
as DateTime,hasPrevious: null == hasPrevious ? _self.hasPrevious : hasPrevious // ignore: cast_nullable_to_non_nullable
as bool,hasNext: null == hasNext ? _self.hasNext : hasNext // ignore: cast_nullable_to_non_nullable
as bool,days: null == days ? _self.days : days // ignore: cast_nullable_to_non_nullable
as List<AvailabilityDayDto>,timezone: freezed == timezone ? _self.timezone : timezone // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [AvailabilityMonthDto].
extension AvailabilityMonthDtoPatterns on AvailabilityMonthDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AvailabilityMonthDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AvailabilityMonthDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AvailabilityMonthDto value)  $default,){
final _that = this;
switch (_that) {
case _AvailabilityMonthDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AvailabilityMonthDto value)?  $default,){
final _that = this;
switch (_that) {
case _AvailabilityMonthDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int year,  int month,  DateTime today,  bool hasPrevious,  bool hasNext,  List<AvailabilityDayDto> days,  String? timezone)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AvailabilityMonthDto() when $default != null:
return $default(_that.year,_that.month,_that.today,_that.hasPrevious,_that.hasNext,_that.days,_that.timezone);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int year,  int month,  DateTime today,  bool hasPrevious,  bool hasNext,  List<AvailabilityDayDto> days,  String? timezone)  $default,) {final _that = this;
switch (_that) {
case _AvailabilityMonthDto():
return $default(_that.year,_that.month,_that.today,_that.hasPrevious,_that.hasNext,_that.days,_that.timezone);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int year,  int month,  DateTime today,  bool hasPrevious,  bool hasNext,  List<AvailabilityDayDto> days,  String? timezone)?  $default,) {final _that = this;
switch (_that) {
case _AvailabilityMonthDto() when $default != null:
return $default(_that.year,_that.month,_that.today,_that.hasPrevious,_that.hasNext,_that.days,_that.timezone);case _:
  return null;

}
}

}

/// @nodoc


class _AvailabilityMonthDto implements AvailabilityMonthDto {
  const _AvailabilityMonthDto({required this.year, required this.month, required this.today, required this.hasPrevious, required this.hasNext, required  List<AvailabilityDayDto> days, this.timezone}): _days = days;
  

@override final  int year;
@override final  int month;
/// Today in the place, as midnight UTC of that date.
@override final  DateTime today;
@override final  bool hasPrevious;
@override final  bool hasNext;
 final  List<AvailabilityDayDto> _days;
@override List<AvailabilityDayDto> get days {
  if (_days is EqualUnmodifiableListView) return _days;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_days);
}

/// The IANA zone of the place, when the answer brings it (the
/// functions of a move do).
@override final  String? timezone;

/// Create a copy of AvailabilityMonthDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AvailabilityMonthDtoCopyWith<_AvailabilityMonthDto> get copyWith => __$AvailabilityMonthDtoCopyWithImpl<_AvailabilityMonthDto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AvailabilityMonthDto&&(identical(other.year, year) || other.year == year)&&(identical(other.month, month) || other.month == month)&&(identical(other.today, today) || other.today == today)&&(identical(other.hasPrevious, hasPrevious) || other.hasPrevious == hasPrevious)&&(identical(other.hasNext, hasNext) || other.hasNext == hasNext)&&const DeepCollectionEquality().equals(other.days, _days)&&(identical(other.timezone, timezone) || other.timezone == timezone));
}


@override
int get hashCode {
    return Object.hash(runtimeType,year,month,today,hasPrevious,hasNext,const DeepCollectionEquality().hash(_days),timezone);
}

@override
String toString() {
    return 'AvailabilityMonthDto(year: $year, month: $month, today: $today, hasPrevious: $hasPrevious, hasNext: $hasNext, days: $days, timezone: $timezone)';
}


}

/// @nodoc
abstract mixin class _$AvailabilityMonthDtoCopyWith<$Res> implements $AvailabilityMonthDtoCopyWith<$Res> {
  factory _$AvailabilityMonthDtoCopyWith(_AvailabilityMonthDto value, $Res Function(_AvailabilityMonthDto) _then) = __$AvailabilityMonthDtoCopyWithImpl;
@override @useResult
$Res call({
 int year, int month, DateTime today, bool hasPrevious, bool hasNext, List<AvailabilityDayDto> days, String? timezone
});




}
/// @nodoc
class __$AvailabilityMonthDtoCopyWithImpl<$Res>
    implements _$AvailabilityMonthDtoCopyWith<$Res> {
  __$AvailabilityMonthDtoCopyWithImpl(this._self, this._then);

  final _AvailabilityMonthDto _self;
  final $Res Function(_AvailabilityMonthDto) _then;

/// Create a copy of AvailabilityMonthDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? year = null,Object? month = null,Object? today = null,Object? hasPrevious = null,Object? hasNext = null,Object? days = null,Object? timezone = freezed,}) {
  return _then(_AvailabilityMonthDto(
year: null == year ? _self.year : year // ignore: cast_nullable_to_non_nullable
as int,month: null == month ? _self.month : month // ignore: cast_nullable_to_non_nullable
as int,today: null == today ? _self.today : today // ignore: cast_nullable_to_non_nullable
as DateTime,hasPrevious: null == hasPrevious ? _self.hasPrevious : hasPrevious // ignore: cast_nullable_to_non_nullable
as bool,hasNext: null == hasNext ? _self.hasNext : hasNext // ignore: cast_nullable_to_non_nullable
as bool,days: null == days ? _self._days : days // ignore: cast_nullable_to_non_nullable
as List<AvailabilityDayDto>,timezone: freezed == timezone ? _self.timezone : timezone // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$SlotsDto {

 List<DateTime> get slots;/// The IANA zone of the place, when the answer brings it.
 String? get timezone;
/// Create a copy of SlotsDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SlotsDtoCopyWith<SlotsDto> get copyWith => _$SlotsDtoCopyWithImpl<SlotsDto>(this as SlotsDto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SlotsDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SlotsDto&&const DeepCollectionEquality().equals(other.slots, _this.slots)&&(identical(other.timezone, _this.timezone) || other.timezone == _this.timezone));
}


@override
int get hashCode {
  final _this = this as SlotsDto;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.slots),_this.timezone);
}

@override
String toString() {
  final _this = this as SlotsDto;
  return 'SlotsDto(slots: ${_this.slots}, timezone: ${_this.timezone})';
}


}

/// @nodoc
abstract mixin class $SlotsDtoCopyWith<$Res>  {
  factory $SlotsDtoCopyWith(SlotsDto value, $Res Function(SlotsDto) _then) = _$SlotsDtoCopyWithImpl;
@useResult
$Res call({
 List<DateTime> slots, String? timezone
});




}
/// @nodoc
class _$SlotsDtoCopyWithImpl<$Res>
    implements $SlotsDtoCopyWith<$Res> {
  _$SlotsDtoCopyWithImpl(this._self, this._then);

  final SlotsDto _self;
  final $Res Function(SlotsDto) _then;

/// Create a copy of SlotsDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? slots = null,Object? timezone = freezed,}) {
  return _then(SlotsDto(
slots: null == slots ? _self.slots : slots // ignore: cast_nullable_to_non_nullable
as List<DateTime>,timezone: freezed == timezone ? _self.timezone : timezone // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [SlotsDto].
extension SlotsDtoPatterns on SlotsDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SlotsDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SlotsDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SlotsDto value)  $default,){
final _that = this;
switch (_that) {
case _SlotsDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SlotsDto value)?  $default,){
final _that = this;
switch (_that) {
case _SlotsDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<DateTime> slots,  String? timezone)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SlotsDto() when $default != null:
return $default(_that.slots,_that.timezone);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<DateTime> slots,  String? timezone)  $default,) {final _that = this;
switch (_that) {
case _SlotsDto():
return $default(_that.slots,_that.timezone);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<DateTime> slots,  String? timezone)?  $default,) {final _that = this;
switch (_that) {
case _SlotsDto() when $default != null:
return $default(_that.slots,_that.timezone);case _:
  return null;

}
}

}

/// @nodoc


class _SlotsDto implements SlotsDto {
  const _SlotsDto({required  List<DateTime> slots, this.timezone}): _slots = slots;
  

 final  List<DateTime> _slots;
@override List<DateTime> get slots {
  if (_slots is EqualUnmodifiableListView) return _slots;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_slots);
}

/// The IANA zone of the place, when the answer brings it.
@override final  String? timezone;

/// Create a copy of SlotsDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SlotsDtoCopyWith<_SlotsDto> get copyWith => __$SlotsDtoCopyWithImpl<_SlotsDto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SlotsDto&&const DeepCollectionEquality().equals(other.slots, _slots)&&(identical(other.timezone, timezone) || other.timezone == timezone));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_slots),timezone);
}

@override
String toString() {
    return 'SlotsDto(slots: $slots, timezone: $timezone)';
}


}

/// @nodoc
abstract mixin class _$SlotsDtoCopyWith<$Res> implements $SlotsDtoCopyWith<$Res> {
  factory _$SlotsDtoCopyWith(_SlotsDto value, $Res Function(_SlotsDto) _then) = __$SlotsDtoCopyWithImpl;
@override @useResult
$Res call({
 List<DateTime> slots, String? timezone
});




}
/// @nodoc
class __$SlotsDtoCopyWithImpl<$Res>
    implements _$SlotsDtoCopyWith<$Res> {
  __$SlotsDtoCopyWithImpl(this._self, this._then);

  final _SlotsDto _self;
  final $Res Function(_SlotsDto) _then;

/// Create a copy of SlotsDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? slots = null,Object? timezone = freezed,}) {
  return _then(_SlotsDto(
slots: null == slots ? _self._slots : slots // ignore: cast_nullable_to_non_nullable
as List<DateTime>,timezone: freezed == timezone ? _self.timezone : timezone // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
