// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'search_filters.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SearchArea {

 double get latitude; double get longitude; int get radiusMeters;
/// Create a copy of SearchArea
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SearchAreaCopyWith<SearchArea> get copyWith => _$SearchAreaCopyWithImpl<SearchArea>(this as SearchArea, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SearchArea;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SearchArea&&(identical(other.latitude, _this.latitude) || other.latitude == _this.latitude)&&(identical(other.longitude, _this.longitude) || other.longitude == _this.longitude)&&(identical(other.radiusMeters, _this.radiusMeters) || other.radiusMeters == _this.radiusMeters));
}


@override
int get hashCode {
  final _this = this as SearchArea;
  return Object.hash(runtimeType,_this.latitude,_this.longitude,_this.radiusMeters);
}

@override
String toString() {
  final _this = this as SearchArea;
  return 'SearchArea(latitude: ${_this.latitude}, longitude: ${_this.longitude}, radiusMeters: ${_this.radiusMeters})';
}


}

/// @nodoc
abstract mixin class $SearchAreaCopyWith<$Res>  {
  factory $SearchAreaCopyWith(SearchArea value, $Res Function(SearchArea) _then) = _$SearchAreaCopyWithImpl;
@useResult
$Res call({
 double latitude, double longitude, int radiusMeters
});




}
/// @nodoc
class _$SearchAreaCopyWithImpl<$Res>
    implements $SearchAreaCopyWith<$Res> {
  _$SearchAreaCopyWithImpl(this._self, this._then);

  final SearchArea _self;
  final $Res Function(SearchArea) _then;

/// Create a copy of SearchArea
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? latitude = null,Object? longitude = null,Object? radiusMeters = null,}) {
  return _then(SearchArea(
latitude: null == latitude ? _self.latitude : latitude // ignore: cast_nullable_to_non_nullable
as double,longitude: null == longitude ? _self.longitude : longitude // ignore: cast_nullable_to_non_nullable
as double,radiusMeters: null == radiusMeters ? _self.radiusMeters : radiusMeters // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [SearchArea].
extension SearchAreaPatterns on SearchArea {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SearchArea value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SearchArea() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SearchArea value)  $default,){
final _that = this;
switch (_that) {
case _SearchArea():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SearchArea value)?  $default,){
final _that = this;
switch (_that) {
case _SearchArea() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( double latitude,  double longitude,  int radiusMeters)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SearchArea() when $default != null:
return $default(_that.latitude,_that.longitude,_that.radiusMeters);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( double latitude,  double longitude,  int radiusMeters)  $default,) {final _that = this;
switch (_that) {
case _SearchArea():
return $default(_that.latitude,_that.longitude,_that.radiusMeters);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( double latitude,  double longitude,  int radiusMeters)?  $default,) {final _that = this;
switch (_that) {
case _SearchArea() when $default != null:
return $default(_that.latitude,_that.longitude,_that.radiusMeters);case _:
  return null;

}
}

}

/// @nodoc


class _SearchArea extends SearchArea {
  const _SearchArea({required this.latitude, required this.longitude, required this.radiusMeters}): super._();
  

@override final  double latitude;
@override final  double longitude;
@override final  int radiusMeters;

/// Create a copy of SearchArea
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SearchAreaCopyWith<_SearchArea> get copyWith => __$SearchAreaCopyWithImpl<_SearchArea>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SearchArea&&(identical(other.latitude, latitude) || other.latitude == latitude)&&(identical(other.longitude, longitude) || other.longitude == longitude)&&(identical(other.radiusMeters, radiusMeters) || other.radiusMeters == radiusMeters));
}


@override
int get hashCode {
    return Object.hash(runtimeType,latitude,longitude,radiusMeters);
}

@override
String toString() {
    return 'SearchArea(latitude: $latitude, longitude: $longitude, radiusMeters: $radiusMeters)';
}


}

/// @nodoc
abstract mixin class _$SearchAreaCopyWith<$Res> implements $SearchAreaCopyWith<$Res> {
  factory _$SearchAreaCopyWith(_SearchArea value, $Res Function(_SearchArea) _then) = __$SearchAreaCopyWithImpl;
@override @useResult
$Res call({
 double latitude, double longitude, int radiusMeters
});




}
/// @nodoc
class __$SearchAreaCopyWithImpl<$Res>
    implements _$SearchAreaCopyWith<$Res> {
  __$SearchAreaCopyWithImpl(this._self, this._then);

  final _SearchArea _self;
  final $Res Function(_SearchArea) _then;

/// Create a copy of SearchArea
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? latitude = null,Object? longitude = null,Object? radiusMeters = null,}) {
  return _then(_SearchArea(
latitude: null == latitude ? _self.latitude : latitude // ignore: cast_nullable_to_non_nullable
as double,longitude: null == longitude ? _self.longitude : longitude // ignore: cast_nullable_to_non_nullable
as double,radiusMeters: null == radiusMeters ? _self.radiusMeters : radiusMeters // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc
mixin _$SearchFilters {

 SearchSort get sort; SearchWhen get when;/// Only places up to this far; null is any distance.
 int? get maxDistanceKm;/// Only places with a service from this price; null is no lower limit.
 Money? get minPrice;/// Only places with a service up to this price; null is no upper limit.
 Money? get maxPrice;/// Only places that go to the client's home.
 bool get homeService;/// Only places a wheelchair gets into.
 bool get wheelchairAccessible;/// Only places open at this moment.
 bool get openNow;/// Only places in this part of the map (the real map, US-030).
 SearchArea? get area;/// Only places with at least this rating: null, 4.0 or 4.5 (spec 007,
/// answer P1). A place without a rating never passes.
 double? get minRating;
/// Create a copy of SearchFilters
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SearchFiltersCopyWith<SearchFilters> get copyWith => _$SearchFiltersCopyWithImpl<SearchFilters>(this as SearchFilters, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SearchFilters;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SearchFilters&&(identical(other.sort, _this.sort) || other.sort == _this.sort)&&(identical(other.when, _this.when) || other.when == _this.when)&&(identical(other.maxDistanceKm, _this.maxDistanceKm) || other.maxDistanceKm == _this.maxDistanceKm)&&(identical(other.minPrice, _this.minPrice) || other.minPrice == _this.minPrice)&&(identical(other.maxPrice, _this.maxPrice) || other.maxPrice == _this.maxPrice)&&(identical(other.homeService, _this.homeService) || other.homeService == _this.homeService)&&(identical(other.wheelchairAccessible, _this.wheelchairAccessible) || other.wheelchairAccessible == _this.wheelchairAccessible)&&(identical(other.openNow, _this.openNow) || other.openNow == _this.openNow)&&(identical(other.area, _this.area) || other.area == _this.area)&&(identical(other.minRating, _this.minRating) || other.minRating == _this.minRating));
}


@override
int get hashCode {
  final _this = this as SearchFilters;
  return Object.hash(runtimeType,_this.sort,_this.when,_this.maxDistanceKm,_this.minPrice,_this.maxPrice,_this.homeService,_this.wheelchairAccessible,_this.openNow,_this.area,_this.minRating);
}

@override
String toString() {
  final _this = this as SearchFilters;
  return 'SearchFilters(sort: ${_this.sort}, when: ${_this.when}, maxDistanceKm: ${_this.maxDistanceKm}, minPrice: ${_this.minPrice}, maxPrice: ${_this.maxPrice}, homeService: ${_this.homeService}, wheelchairAccessible: ${_this.wheelchairAccessible}, openNow: ${_this.openNow}, area: ${_this.area}, minRating: ${_this.minRating})';
}


}

/// @nodoc
abstract mixin class $SearchFiltersCopyWith<$Res>  {
  factory $SearchFiltersCopyWith(SearchFilters value, $Res Function(SearchFilters) _then) = _$SearchFiltersCopyWithImpl;
@useResult
$Res call({
 SearchSort sort, SearchWhen when, int? maxDistanceKm, Money? minPrice, Money? maxPrice, bool homeService, bool wheelchairAccessible, bool openNow, SearchArea? area, double? minRating
});


$SearchAreaCopyWith<$Res>? get area;

}
/// @nodoc
class _$SearchFiltersCopyWithImpl<$Res>
    implements $SearchFiltersCopyWith<$Res> {
  _$SearchFiltersCopyWithImpl(this._self, this._then);

  final SearchFilters _self;
  final $Res Function(SearchFilters) _then;

/// Create a copy of SearchFilters
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? sort = null,Object? when = null,Object? maxDistanceKm = freezed,Object? minPrice = freezed,Object? maxPrice = freezed,Object? homeService = null,Object? wheelchairAccessible = null,Object? openNow = null,Object? area = freezed,Object? minRating = freezed,}) {
  return _then(SearchFilters(
sort: null == sort ? _self.sort : sort // ignore: cast_nullable_to_non_nullable
as SearchSort,when: null == when ? _self.when : when // ignore: cast_nullable_to_non_nullable
as SearchWhen,maxDistanceKm: freezed == maxDistanceKm ? _self.maxDistanceKm : maxDistanceKm // ignore: cast_nullable_to_non_nullable
as int?,minPrice: freezed == minPrice ? _self.minPrice : minPrice // ignore: cast_nullable_to_non_nullable
as Money?,maxPrice: freezed == maxPrice ? _self.maxPrice : maxPrice // ignore: cast_nullable_to_non_nullable
as Money?,homeService: null == homeService ? _self.homeService : homeService // ignore: cast_nullable_to_non_nullable
as bool,wheelchairAccessible: null == wheelchairAccessible ? _self.wheelchairAccessible : wheelchairAccessible // ignore: cast_nullable_to_non_nullable
as bool,openNow: null == openNow ? _self.openNow : openNow // ignore: cast_nullable_to_non_nullable
as bool,area: freezed == area ? _self.area : area // ignore: cast_nullable_to_non_nullable
as SearchArea?,minRating: freezed == minRating ? _self.minRating : minRating // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}
/// Create a copy of SearchFilters
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SearchAreaCopyWith<$Res>? get area {
    if (_self.area == null) {
    return null;
  }

  return $SearchAreaCopyWith<$Res>(_self.area!, (value) {
    return _then(_self.copyWith(area: value));
  });
}
}


/// Adds pattern-matching-related methods to [SearchFilters].
extension SearchFiltersPatterns on SearchFilters {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SearchFilters value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SearchFilters() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SearchFilters value)  $default,){
final _that = this;
switch (_that) {
case _SearchFilters():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SearchFilters value)?  $default,){
final _that = this;
switch (_that) {
case _SearchFilters() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( SearchSort sort,  SearchWhen when,  int? maxDistanceKm,  Money? minPrice,  Money? maxPrice,  bool homeService,  bool wheelchairAccessible,  bool openNow,  SearchArea? area,  double? minRating)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SearchFilters() when $default != null:
return $default(_that.sort,_that.when,_that.maxDistanceKm,_that.minPrice,_that.maxPrice,_that.homeService,_that.wheelchairAccessible,_that.openNow,_that.area,_that.minRating);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( SearchSort sort,  SearchWhen when,  int? maxDistanceKm,  Money? minPrice,  Money? maxPrice,  bool homeService,  bool wheelchairAccessible,  bool openNow,  SearchArea? area,  double? minRating)  $default,) {final _that = this;
switch (_that) {
case _SearchFilters():
return $default(_that.sort,_that.when,_that.maxDistanceKm,_that.minPrice,_that.maxPrice,_that.homeService,_that.wheelchairAccessible,_that.openNow,_that.area,_that.minRating);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( SearchSort sort,  SearchWhen when,  int? maxDistanceKm,  Money? minPrice,  Money? maxPrice,  bool homeService,  bool wheelchairAccessible,  bool openNow,  SearchArea? area,  double? minRating)?  $default,) {final _that = this;
switch (_that) {
case _SearchFilters() when $default != null:
return $default(_that.sort,_that.when,_that.maxDistanceKm,_that.minPrice,_that.maxPrice,_that.homeService,_that.wheelchairAccessible,_that.openNow,_that.area,_that.minRating);case _:
  return null;

}
}

}

/// @nodoc


class _SearchFilters extends SearchFilters {
  const _SearchFilters({this.sort = SearchSort.relevance, this.when = SearchWhen.any, this.maxDistanceKm, this.minPrice, this.maxPrice, this.homeService = false, this.wheelchairAccessible = false, this.openNow = false, this.area, this.minRating}): super._();
  

@override@JsonKey() final  SearchSort sort;
@override@JsonKey() final  SearchWhen when;
/// Only places up to this far; null is any distance.
@override final  int? maxDistanceKm;
/// Only places with a service from this price; null is no lower limit.
@override final  Money? minPrice;
/// Only places with a service up to this price; null is no upper limit.
@override final  Money? maxPrice;
/// Only places that go to the client's home.
@override@JsonKey() final  bool homeService;
/// Only places a wheelchair gets into.
@override@JsonKey() final  bool wheelchairAccessible;
/// Only places open at this moment.
@override@JsonKey() final  bool openNow;
/// Only places in this part of the map (the real map, US-030).
@override final  SearchArea? area;
/// Only places with at least this rating: null, 4.0 or 4.5 (spec 007,
/// answer P1). A place without a rating never passes.
@override final  double? minRating;

/// Create a copy of SearchFilters
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SearchFiltersCopyWith<_SearchFilters> get copyWith => __$SearchFiltersCopyWithImpl<_SearchFilters>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SearchFilters&&(identical(other.sort, sort) || other.sort == sort)&&(identical(other.when, when) || other.when == when)&&(identical(other.maxDistanceKm, maxDistanceKm) || other.maxDistanceKm == maxDistanceKm)&&(identical(other.minPrice, minPrice) || other.minPrice == minPrice)&&(identical(other.maxPrice, maxPrice) || other.maxPrice == maxPrice)&&(identical(other.homeService, homeService) || other.homeService == homeService)&&(identical(other.wheelchairAccessible, wheelchairAccessible) || other.wheelchairAccessible == wheelchairAccessible)&&(identical(other.openNow, openNow) || other.openNow == openNow)&&(identical(other.area, area) || other.area == area)&&(identical(other.minRating, minRating) || other.minRating == minRating));
}


@override
int get hashCode {
    return Object.hash(runtimeType,sort,when,maxDistanceKm,minPrice,maxPrice,homeService,wheelchairAccessible,openNow,area,minRating);
}

@override
String toString() {
    return 'SearchFilters(sort: $sort, when: $when, maxDistanceKm: $maxDistanceKm, minPrice: $minPrice, maxPrice: $maxPrice, homeService: $homeService, wheelchairAccessible: $wheelchairAccessible, openNow: $openNow, area: $area, minRating: $minRating)';
}


}

/// @nodoc
abstract mixin class _$SearchFiltersCopyWith<$Res> implements $SearchFiltersCopyWith<$Res> {
  factory _$SearchFiltersCopyWith(_SearchFilters value, $Res Function(_SearchFilters) _then) = __$SearchFiltersCopyWithImpl;
@override @useResult
$Res call({
 SearchSort sort, SearchWhen when, int? maxDistanceKm, Money? minPrice, Money? maxPrice, bool homeService, bool wheelchairAccessible, bool openNow, SearchArea? area, double? minRating
});


@override $SearchAreaCopyWith<$Res>? get area;

}
/// @nodoc
class __$SearchFiltersCopyWithImpl<$Res>
    implements _$SearchFiltersCopyWith<$Res> {
  __$SearchFiltersCopyWithImpl(this._self, this._then);

  final _SearchFilters _self;
  final $Res Function(_SearchFilters) _then;

/// Create a copy of SearchFilters
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? sort = null,Object? when = null,Object? maxDistanceKm = freezed,Object? minPrice = freezed,Object? maxPrice = freezed,Object? homeService = null,Object? wheelchairAccessible = null,Object? openNow = null,Object? area = freezed,Object? minRating = freezed,}) {
  return _then(_SearchFilters(
sort: null == sort ? _self.sort : sort // ignore: cast_nullable_to_non_nullable
as SearchSort,when: null == when ? _self.when : when // ignore: cast_nullable_to_non_nullable
as SearchWhen,maxDistanceKm: freezed == maxDistanceKm ? _self.maxDistanceKm : maxDistanceKm // ignore: cast_nullable_to_non_nullable
as int?,minPrice: freezed == minPrice ? _self.minPrice : minPrice // ignore: cast_nullable_to_non_nullable
as Money?,maxPrice: freezed == maxPrice ? _self.maxPrice : maxPrice // ignore: cast_nullable_to_non_nullable
as Money?,homeService: null == homeService ? _self.homeService : homeService // ignore: cast_nullable_to_non_nullable
as bool,wheelchairAccessible: null == wheelchairAccessible ? _self.wheelchairAccessible : wheelchairAccessible // ignore: cast_nullable_to_non_nullable
as bool,openNow: null == openNow ? _self.openNow : openNow // ignore: cast_nullable_to_non_nullable
as bool,area: freezed == area ? _self.area : area // ignore: cast_nullable_to_non_nullable
as SearchArea?,minRating: freezed == minRating ? _self.minRating : minRating // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}

/// Create a copy of SearchFilters
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SearchAreaCopyWith<$Res>? get area {
    if (_self.area == null) {
    return null;
  }

  return $SearchAreaCopyWith<$Res>(_self.area!, (value) {
    return _then(_self.copyWith(area: value));
  });
}
}

// dart format on
