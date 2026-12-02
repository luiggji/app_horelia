// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'place_review_stats.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$HighlightCount {

 ReviewHighlight get highlight; int get count;
/// Create a copy of HighlightCount
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HighlightCountCopyWith<HighlightCount> get copyWith => _$HighlightCountCopyWithImpl<HighlightCount>(this as HighlightCount, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as HighlightCount;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HighlightCount&&(identical(other.highlight, _this.highlight) || other.highlight == _this.highlight)&&(identical(other.count, _this.count) || other.count == _this.count));
}


@override
int get hashCode {
  final _this = this as HighlightCount;
  return Object.hash(runtimeType,_this.highlight,_this.count);
}

@override
String toString() {
  final _this = this as HighlightCount;
  return 'HighlightCount(highlight: ${_this.highlight}, count: ${_this.count})';
}


}

/// @nodoc
abstract mixin class $HighlightCountCopyWith<$Res>  {
  factory $HighlightCountCopyWith(HighlightCount value, $Res Function(HighlightCount) _then) = _$HighlightCountCopyWithImpl;
@useResult
$Res call({
 ReviewHighlight highlight, int count
});




}
/// @nodoc
class _$HighlightCountCopyWithImpl<$Res>
    implements $HighlightCountCopyWith<$Res> {
  _$HighlightCountCopyWithImpl(this._self, this._then);

  final HighlightCount _self;
  final $Res Function(HighlightCount) _then;

/// Create a copy of HighlightCount
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? highlight = null,Object? count = null,}) {
  return _then(HighlightCount(
highlight: null == highlight ? _self.highlight : highlight // ignore: cast_nullable_to_non_nullable
as ReviewHighlight,count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [HighlightCount].
extension HighlightCountPatterns on HighlightCount {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HighlightCount value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HighlightCount() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HighlightCount value)  $default,){
final _that = this;
switch (_that) {
case _HighlightCount():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HighlightCount value)?  $default,){
final _that = this;
switch (_that) {
case _HighlightCount() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ReviewHighlight highlight,  int count)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HighlightCount() when $default != null:
return $default(_that.highlight,_that.count);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ReviewHighlight highlight,  int count)  $default,) {final _that = this;
switch (_that) {
case _HighlightCount():
return $default(_that.highlight,_that.count);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ReviewHighlight highlight,  int count)?  $default,) {final _that = this;
switch (_that) {
case _HighlightCount() when $default != null:
return $default(_that.highlight,_that.count);case _:
  return null;

}
}

}

/// @nodoc


class _HighlightCount implements HighlightCount {
  const _HighlightCount({required this.highlight, required this.count});
  

@override final  ReviewHighlight highlight;
@override final  int count;

/// Create a copy of HighlightCount
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HighlightCountCopyWith<_HighlightCount> get copyWith => __$HighlightCountCopyWithImpl<_HighlightCount>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _HighlightCount&&(identical(other.highlight, highlight) || other.highlight == highlight)&&(identical(other.count, count) || other.count == count));
}


@override
int get hashCode {
    return Object.hash(runtimeType,highlight,count);
}

@override
String toString() {
    return 'HighlightCount(highlight: $highlight, count: $count)';
}


}

/// @nodoc
abstract mixin class _$HighlightCountCopyWith<$Res> implements $HighlightCountCopyWith<$Res> {
  factory _$HighlightCountCopyWith(_HighlightCount value, $Res Function(_HighlightCount) _then) = __$HighlightCountCopyWithImpl;
@override @useResult
$Res call({
 ReviewHighlight highlight, int count
});




}
/// @nodoc
class __$HighlightCountCopyWithImpl<$Res>
    implements _$HighlightCountCopyWith<$Res> {
  __$HighlightCountCopyWithImpl(this._self, this._then);

  final _HighlightCount _self;
  final $Res Function(_HighlightCount) _then;

/// Create a copy of HighlightCount
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? highlight = null,Object? count = null,}) {
  return _then(_HighlightCount(
highlight: null == highlight ? _self.highlight : highlight // ignore: cast_nullable_to_non_nullable
as ReviewHighlight,count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc
mixin _$PlaceReviewStats {

/// Reviews with 5, 4, 3, 2 and 1 stars; null below the threshold of 3.
 List<int>? get starCounts; List<HighlightCount> get topHighlights;/// The salon's zone, when the read brings one this app knows.
 EstablishmentTimeZone? get zone;
/// Create a copy of PlaceReviewStats
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlaceReviewStatsCopyWith<PlaceReviewStats> get copyWith => _$PlaceReviewStatsCopyWithImpl<PlaceReviewStats>(this as PlaceReviewStats, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PlaceReviewStats;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlaceReviewStats&&const DeepCollectionEquality().equals(other.starCounts, _this.starCounts)&&const DeepCollectionEquality().equals(other.topHighlights, _this.topHighlights)&&(identical(other.zone, _this.zone) || other.zone == _this.zone));
}


@override
int get hashCode {
  final _this = this as PlaceReviewStats;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.starCounts),const DeepCollectionEquality().hash(_this.topHighlights),_this.zone);
}

@override
String toString() {
  final _this = this as PlaceReviewStats;
  return 'PlaceReviewStats(starCounts: ${_this.starCounts}, topHighlights: ${_this.topHighlights}, zone: ${_this.zone})';
}


}

/// @nodoc
abstract mixin class $PlaceReviewStatsCopyWith<$Res>  {
  factory $PlaceReviewStatsCopyWith(PlaceReviewStats value, $Res Function(PlaceReviewStats) _then) = _$PlaceReviewStatsCopyWithImpl;
@useResult
$Res call({
 List<int>? starCounts, List<HighlightCount> topHighlights, EstablishmentTimeZone? zone
});




}
/// @nodoc
class _$PlaceReviewStatsCopyWithImpl<$Res>
    implements $PlaceReviewStatsCopyWith<$Res> {
  _$PlaceReviewStatsCopyWithImpl(this._self, this._then);

  final PlaceReviewStats _self;
  final $Res Function(PlaceReviewStats) _then;

/// Create a copy of PlaceReviewStats
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? starCounts = freezed,Object? topHighlights = null,Object? zone = freezed,}) {
  return _then(PlaceReviewStats(
starCounts: freezed == starCounts ? _self.starCounts : starCounts // ignore: cast_nullable_to_non_nullable
as List<int>?,topHighlights: null == topHighlights ? _self.topHighlights : topHighlights // ignore: cast_nullable_to_non_nullable
as List<HighlightCount>,zone: freezed == zone ? _self.zone : zone // ignore: cast_nullable_to_non_nullable
as EstablishmentTimeZone?,
  ));
}

}


/// Adds pattern-matching-related methods to [PlaceReviewStats].
extension PlaceReviewStatsPatterns on PlaceReviewStats {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PlaceReviewStats value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PlaceReviewStats() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PlaceReviewStats value)  $default,){
final _that = this;
switch (_that) {
case _PlaceReviewStats():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PlaceReviewStats value)?  $default,){
final _that = this;
switch (_that) {
case _PlaceReviewStats() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<int>? starCounts,  List<HighlightCount> topHighlights,  EstablishmentTimeZone? zone)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PlaceReviewStats() when $default != null:
return $default(_that.starCounts,_that.topHighlights,_that.zone);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<int>? starCounts,  List<HighlightCount> topHighlights,  EstablishmentTimeZone? zone)  $default,) {final _that = this;
switch (_that) {
case _PlaceReviewStats():
return $default(_that.starCounts,_that.topHighlights,_that.zone);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<int>? starCounts,  List<HighlightCount> topHighlights,  EstablishmentTimeZone? zone)?  $default,) {final _that = this;
switch (_that) {
case _PlaceReviewStats() when $default != null:
return $default(_that.starCounts,_that.topHighlights,_that.zone);case _:
  return null;

}
}

}

/// @nodoc


class _PlaceReviewStats extends PlaceReviewStats {
  const _PlaceReviewStats({ List<int>? starCounts,  List<HighlightCount> topHighlights = const <HighlightCount>[], this.zone}): _starCounts = starCounts,_topHighlights = topHighlights,super._();
  

/// Reviews with 5, 4, 3, 2 and 1 stars; null below the threshold of 3.
 final  List<int>? _starCounts;
/// Reviews with 5, 4, 3, 2 and 1 stars; null below the threshold of 3.
@override List<int>? get starCounts {
  final value = _starCounts;
  if (value == null) return null;
  if (_starCounts is EqualUnmodifiableListView) return _starCounts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

 final  List<HighlightCount> _topHighlights;
@override@JsonKey() List<HighlightCount> get topHighlights {
  if (_topHighlights is EqualUnmodifiableListView) return _topHighlights;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_topHighlights);
}

/// The salon's zone, when the read brings one this app knows.
@override final  EstablishmentTimeZone? zone;

/// Create a copy of PlaceReviewStats
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PlaceReviewStatsCopyWith<_PlaceReviewStats> get copyWith => __$PlaceReviewStatsCopyWithImpl<_PlaceReviewStats>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PlaceReviewStats&&const DeepCollectionEquality().equals(other.starCounts, _starCounts)&&const DeepCollectionEquality().equals(other.topHighlights, _topHighlights)&&(identical(other.zone, zone) || other.zone == zone));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_starCounts),const DeepCollectionEquality().hash(_topHighlights),zone);
}

@override
String toString() {
    return 'PlaceReviewStats(starCounts: $starCounts, topHighlights: $topHighlights, zone: $zone)';
}


}

/// @nodoc
abstract mixin class _$PlaceReviewStatsCopyWith<$Res> implements $PlaceReviewStatsCopyWith<$Res> {
  factory _$PlaceReviewStatsCopyWith(_PlaceReviewStats value, $Res Function(_PlaceReviewStats) _then) = __$PlaceReviewStatsCopyWithImpl;
@override @useResult
$Res call({
 List<int>? starCounts, List<HighlightCount> topHighlights, EstablishmentTimeZone? zone
});




}
/// @nodoc
class __$PlaceReviewStatsCopyWithImpl<$Res>
    implements _$PlaceReviewStatsCopyWith<$Res> {
  __$PlaceReviewStatsCopyWithImpl(this._self, this._then);

  final _PlaceReviewStats _self;
  final $Res Function(_PlaceReviewStats) _then;

/// Create a copy of PlaceReviewStats
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? starCounts = freezed,Object? topHighlights = null,Object? zone = freezed,}) {
  return _then(_PlaceReviewStats(
starCounts: freezed == starCounts ? _self._starCounts : starCounts // ignore: cast_nullable_to_non_nullable
as List<int>?,topHighlights: null == topHighlights ? _self._topHighlights : topHighlights // ignore: cast_nullable_to_non_nullable
as List<HighlightCount>,zone: freezed == zone ? _self.zone : zone // ignore: cast_nullable_to_non_nullable
as EstablishmentTimeZone?,
  ));
}


}

// dart format on
