// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'day_availability.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$DayAvailability {

/// The first instant of the day, in the time zone of the place.
 ZonedDateTime get day; AvailabilityLevel get level;
/// Create a copy of DayAvailability
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DayAvailabilityCopyWith<DayAvailability> get copyWith => _$DayAvailabilityCopyWithImpl<DayAvailability>(this as DayAvailability, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as DayAvailability;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DayAvailability&&(identical(other.day, _this.day) || other.day == _this.day)&&(identical(other.level, _this.level) || other.level == _this.level));
}


@override
int get hashCode {
  final _this = this as DayAvailability;
  return Object.hash(runtimeType,_this.day,_this.level);
}

@override
String toString() {
  final _this = this as DayAvailability;
  return 'DayAvailability(day: ${_this.day}, level: ${_this.level})';
}


}

/// @nodoc
abstract mixin class $DayAvailabilityCopyWith<$Res>  {
  factory $DayAvailabilityCopyWith(DayAvailability value, $Res Function(DayAvailability) _then) = _$DayAvailabilityCopyWithImpl;
@useResult
$Res call({
 ZonedDateTime day, AvailabilityLevel level
});




}
/// @nodoc
class _$DayAvailabilityCopyWithImpl<$Res>
    implements $DayAvailabilityCopyWith<$Res> {
  _$DayAvailabilityCopyWithImpl(this._self, this._then);

  final DayAvailability _self;
  final $Res Function(DayAvailability) _then;

/// Create a copy of DayAvailability
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? day = null,Object? level = null,}) {
  return _then(DayAvailability(
day: null == day ? _self.day : day // ignore: cast_nullable_to_non_nullable
as ZonedDateTime,level: null == level ? _self.level : level // ignore: cast_nullable_to_non_nullable
as AvailabilityLevel,
  ));
}

}


/// Adds pattern-matching-related methods to [DayAvailability].
extension DayAvailabilityPatterns on DayAvailability {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DayAvailability value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DayAvailability() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DayAvailability value)  $default,){
final _that = this;
switch (_that) {
case _DayAvailability():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DayAvailability value)?  $default,){
final _that = this;
switch (_that) {
case _DayAvailability() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ZonedDateTime day,  AvailabilityLevel level)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DayAvailability() when $default != null:
return $default(_that.day,_that.level);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ZonedDateTime day,  AvailabilityLevel level)  $default,) {final _that = this;
switch (_that) {
case _DayAvailability():
return $default(_that.day,_that.level);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ZonedDateTime day,  AvailabilityLevel level)?  $default,) {final _that = this;
switch (_that) {
case _DayAvailability() when $default != null:
return $default(_that.day,_that.level);case _:
  return null;

}
}

}

/// @nodoc


class _DayAvailability implements DayAvailability {
  const _DayAvailability({required this.day, required this.level});
  

/// The first instant of the day, in the time zone of the place.
@override final  ZonedDateTime day;
@override final  AvailabilityLevel level;

/// Create a copy of DayAvailability
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DayAvailabilityCopyWith<_DayAvailability> get copyWith => __$DayAvailabilityCopyWithImpl<_DayAvailability>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DayAvailability&&(identical(other.day, day) || other.day == day)&&(identical(other.level, level) || other.level == level));
}


@override
int get hashCode {
    return Object.hash(runtimeType,day,level);
}

@override
String toString() {
    return 'DayAvailability(day: $day, level: $level)';
}


}

/// @nodoc
abstract mixin class _$DayAvailabilityCopyWith<$Res> implements $DayAvailabilityCopyWith<$Res> {
  factory _$DayAvailabilityCopyWith(_DayAvailability value, $Res Function(_DayAvailability) _then) = __$DayAvailabilityCopyWithImpl;
@override @useResult
$Res call({
 ZonedDateTime day, AvailabilityLevel level
});




}
/// @nodoc
class __$DayAvailabilityCopyWithImpl<$Res>
    implements _$DayAvailabilityCopyWith<$Res> {
  __$DayAvailabilityCopyWithImpl(this._self, this._then);

  final _DayAvailability _self;
  final $Res Function(_DayAvailability) _then;

/// Create a copy of DayAvailability
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? day = null,Object? level = null,}) {
  return _then(_DayAvailability(
day: null == day ? _self.day : day // ignore: cast_nullable_to_non_nullable
as ZonedDateTime,level: null == level ? _self.level : level // ignore: cast_nullable_to_non_nullable
as AvailabilityLevel,
  ));
}


}

/// @nodoc
mixin _$MonthAvailability {

 int get year;/// From 1 to 12.
 int get month;/// One entry per day of the month, in order.
 List<DayAvailability> get days;/// Today, in the time zone of the place.
 ZonedDateTime get today;/// Whether the month before still has days to book.
 bool get hasPrevious;/// Whether the month after is within the booking horizon.
 bool get hasNext;
/// Create a copy of MonthAvailability
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MonthAvailabilityCopyWith<MonthAvailability> get copyWith => _$MonthAvailabilityCopyWithImpl<MonthAvailability>(this as MonthAvailability, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as MonthAvailability;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MonthAvailability&&(identical(other.year, _this.year) || other.year == _this.year)&&(identical(other.month, _this.month) || other.month == _this.month)&&const DeepCollectionEquality().equals(other.days, _this.days)&&(identical(other.today, _this.today) || other.today == _this.today)&&(identical(other.hasPrevious, _this.hasPrevious) || other.hasPrevious == _this.hasPrevious)&&(identical(other.hasNext, _this.hasNext) || other.hasNext == _this.hasNext));
}


@override
int get hashCode {
  final _this = this as MonthAvailability;
  return Object.hash(runtimeType,_this.year,_this.month,const DeepCollectionEquality().hash(_this.days),_this.today,_this.hasPrevious,_this.hasNext);
}

@override
String toString() {
  final _this = this as MonthAvailability;
  return 'MonthAvailability(year: ${_this.year}, month: ${_this.month}, days: ${_this.days}, today: ${_this.today}, hasPrevious: ${_this.hasPrevious}, hasNext: ${_this.hasNext})';
}


}

/// @nodoc
abstract mixin class $MonthAvailabilityCopyWith<$Res>  {
  factory $MonthAvailabilityCopyWith(MonthAvailability value, $Res Function(MonthAvailability) _then) = _$MonthAvailabilityCopyWithImpl;
@useResult
$Res call({
 int year, int month, List<DayAvailability> days, ZonedDateTime today, bool hasPrevious, bool hasNext
});




}
/// @nodoc
class _$MonthAvailabilityCopyWithImpl<$Res>
    implements $MonthAvailabilityCopyWith<$Res> {
  _$MonthAvailabilityCopyWithImpl(this._self, this._then);

  final MonthAvailability _self;
  final $Res Function(MonthAvailability) _then;

/// Create a copy of MonthAvailability
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? year = null,Object? month = null,Object? days = null,Object? today = null,Object? hasPrevious = null,Object? hasNext = null,}) {
  return _then(MonthAvailability(
year: null == year ? _self.year : year // ignore: cast_nullable_to_non_nullable
as int,month: null == month ? _self.month : month // ignore: cast_nullable_to_non_nullable
as int,days: null == days ? _self.days : days // ignore: cast_nullable_to_non_nullable
as List<DayAvailability>,today: null == today ? _self.today : today // ignore: cast_nullable_to_non_nullable
as ZonedDateTime,hasPrevious: null == hasPrevious ? _self.hasPrevious : hasPrevious // ignore: cast_nullable_to_non_nullable
as bool,hasNext: null == hasNext ? _self.hasNext : hasNext // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [MonthAvailability].
extension MonthAvailabilityPatterns on MonthAvailability {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MonthAvailability value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MonthAvailability() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MonthAvailability value)  $default,){
final _that = this;
switch (_that) {
case _MonthAvailability():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MonthAvailability value)?  $default,){
final _that = this;
switch (_that) {
case _MonthAvailability() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int year,  int month,  List<DayAvailability> days,  ZonedDateTime today,  bool hasPrevious,  bool hasNext)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MonthAvailability() when $default != null:
return $default(_that.year,_that.month,_that.days,_that.today,_that.hasPrevious,_that.hasNext);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int year,  int month,  List<DayAvailability> days,  ZonedDateTime today,  bool hasPrevious,  bool hasNext)  $default,) {final _that = this;
switch (_that) {
case _MonthAvailability():
return $default(_that.year,_that.month,_that.days,_that.today,_that.hasPrevious,_that.hasNext);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int year,  int month,  List<DayAvailability> days,  ZonedDateTime today,  bool hasPrevious,  bool hasNext)?  $default,) {final _that = this;
switch (_that) {
case _MonthAvailability() when $default != null:
return $default(_that.year,_that.month,_that.days,_that.today,_that.hasPrevious,_that.hasNext);case _:
  return null;

}
}

}

/// @nodoc


class _MonthAvailability extends MonthAvailability {
  const _MonthAvailability({required this.year, required this.month, required  List<DayAvailability> days, required this.today, required this.hasPrevious, required this.hasNext}): _days = days,super._();
  

@override final  int year;
/// From 1 to 12.
@override final  int month;
/// One entry per day of the month, in order.
 final  List<DayAvailability> _days;
/// One entry per day of the month, in order.
@override List<DayAvailability> get days {
  if (_days is EqualUnmodifiableListView) return _days;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_days);
}

/// Today, in the time zone of the place.
@override final  ZonedDateTime today;
/// Whether the month before still has days to book.
@override final  bool hasPrevious;
/// Whether the month after is within the booking horizon.
@override final  bool hasNext;

/// Create a copy of MonthAvailability
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MonthAvailabilityCopyWith<_MonthAvailability> get copyWith => __$MonthAvailabilityCopyWithImpl<_MonthAvailability>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MonthAvailability&&(identical(other.year, year) || other.year == year)&&(identical(other.month, month) || other.month == month)&&const DeepCollectionEquality().equals(other.days, _days)&&(identical(other.today, today) || other.today == today)&&(identical(other.hasPrevious, hasPrevious) || other.hasPrevious == hasPrevious)&&(identical(other.hasNext, hasNext) || other.hasNext == hasNext));
}


@override
int get hashCode {
    return Object.hash(runtimeType,year,month,const DeepCollectionEquality().hash(_days),today,hasPrevious,hasNext);
}

@override
String toString() {
    return 'MonthAvailability(year: $year, month: $month, days: $days, today: $today, hasPrevious: $hasPrevious, hasNext: $hasNext)';
}


}

/// @nodoc
abstract mixin class _$MonthAvailabilityCopyWith<$Res> implements $MonthAvailabilityCopyWith<$Res> {
  factory _$MonthAvailabilityCopyWith(_MonthAvailability value, $Res Function(_MonthAvailability) _then) = __$MonthAvailabilityCopyWithImpl;
@override @useResult
$Res call({
 int year, int month, List<DayAvailability> days, ZonedDateTime today, bool hasPrevious, bool hasNext
});




}
/// @nodoc
class __$MonthAvailabilityCopyWithImpl<$Res>
    implements _$MonthAvailabilityCopyWith<$Res> {
  __$MonthAvailabilityCopyWithImpl(this._self, this._then);

  final _MonthAvailability _self;
  final $Res Function(_MonthAvailability) _then;

/// Create a copy of MonthAvailability
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? year = null,Object? month = null,Object? days = null,Object? today = null,Object? hasPrevious = null,Object? hasNext = null,}) {
  return _then(_MonthAvailability(
year: null == year ? _self.year : year // ignore: cast_nullable_to_non_nullable
as int,month: null == month ? _self.month : month // ignore: cast_nullable_to_non_nullable
as int,days: null == days ? _self._days : days // ignore: cast_nullable_to_non_nullable
as List<DayAvailability>,today: null == today ? _self.today : today // ignore: cast_nullable_to_non_nullable
as ZonedDateTime,hasPrevious: null == hasPrevious ? _self.hasPrevious : hasPrevious // ignore: cast_nullable_to_non_nullable
as bool,hasNext: null == hasNext ? _self.hasNext : hasNext // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
