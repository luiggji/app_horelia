// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'place_summary.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PlaceSummary {

 String get id;/// The address of its profile: `/places/<slug>`.
 String get slug; String get name;/// The types of service it offers, in the order shown on the card.
 List<String> get nicheNames; double get latitude; double get longitude;/// Where its cover photo is: an asset path or a URL.
 String get coverRef; int get reviewCount;/// How far it is from the client, in meters; null when her location is
/// not known (Q10a).
 int? get distanceMeters;/// From 1 to 5; null while it has no reviews.
 double? get rating;/// The next time it can attend, in its own time zone; null when the
/// agenda is full or closed.
 ZonedDateTime? get nextFreeSlot;/// Saved by this client.
 bool get isFavorite;
/// Create a copy of PlaceSummary
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlaceSummaryCopyWith<PlaceSummary> get copyWith => _$PlaceSummaryCopyWithImpl<PlaceSummary>(this as PlaceSummary, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PlaceSummary;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlaceSummary&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.slug, _this.slug) || other.slug == _this.slug)&&(identical(other.name, _this.name) || other.name == _this.name)&&const DeepCollectionEquality().equals(other.nicheNames, _this.nicheNames)&&(identical(other.latitude, _this.latitude) || other.latitude == _this.latitude)&&(identical(other.longitude, _this.longitude) || other.longitude == _this.longitude)&&(identical(other.coverRef, _this.coverRef) || other.coverRef == _this.coverRef)&&(identical(other.reviewCount, _this.reviewCount) || other.reviewCount == _this.reviewCount)&&(identical(other.distanceMeters, _this.distanceMeters) || other.distanceMeters == _this.distanceMeters)&&(identical(other.rating, _this.rating) || other.rating == _this.rating)&&(identical(other.nextFreeSlot, _this.nextFreeSlot) || other.nextFreeSlot == _this.nextFreeSlot)&&(identical(other.isFavorite, _this.isFavorite) || other.isFavorite == _this.isFavorite));
}


@override
int get hashCode {
  final _this = this as PlaceSummary;
  return Object.hash(runtimeType,_this.id,_this.slug,_this.name,const DeepCollectionEquality().hash(_this.nicheNames),_this.latitude,_this.longitude,_this.coverRef,_this.reviewCount,_this.distanceMeters,_this.rating,_this.nextFreeSlot,_this.isFavorite);
}

@override
String toString() {
  final _this = this as PlaceSummary;
  return 'PlaceSummary(id: ${_this.id}, slug: ${_this.slug}, name: ${_this.name}, nicheNames: ${_this.nicheNames}, latitude: ${_this.latitude}, longitude: ${_this.longitude}, coverRef: ${_this.coverRef}, reviewCount: ${_this.reviewCount}, distanceMeters: ${_this.distanceMeters}, rating: ${_this.rating}, nextFreeSlot: ${_this.nextFreeSlot}, isFavorite: ${_this.isFavorite})';
}


}

/// @nodoc
abstract mixin class $PlaceSummaryCopyWith<$Res>  {
  factory $PlaceSummaryCopyWith(PlaceSummary value, $Res Function(PlaceSummary) _then) = _$PlaceSummaryCopyWithImpl;
@useResult
$Res call({
 String id, String slug, String name, List<String> nicheNames, double latitude, double longitude, String coverRef, int reviewCount, int? distanceMeters, double? rating, ZonedDateTime? nextFreeSlot, bool isFavorite
});




}
/// @nodoc
class _$PlaceSummaryCopyWithImpl<$Res>
    implements $PlaceSummaryCopyWith<$Res> {
  _$PlaceSummaryCopyWithImpl(this._self, this._then);

  final PlaceSummary _self;
  final $Res Function(PlaceSummary) _then;

/// Create a copy of PlaceSummary
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? slug = null,Object? name = null,Object? nicheNames = null,Object? latitude = null,Object? longitude = null,Object? coverRef = null,Object? reviewCount = null,Object? distanceMeters = freezed,Object? rating = freezed,Object? nextFreeSlot = freezed,Object? isFavorite = null,}) {
  return _then(PlaceSummary(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,nicheNames: null == nicheNames ? _self.nicheNames : nicheNames // ignore: cast_nullable_to_non_nullable
as List<String>,latitude: null == latitude ? _self.latitude : latitude // ignore: cast_nullable_to_non_nullable
as double,longitude: null == longitude ? _self.longitude : longitude // ignore: cast_nullable_to_non_nullable
as double,coverRef: null == coverRef ? _self.coverRef : coverRef // ignore: cast_nullable_to_non_nullable
as String,reviewCount: null == reviewCount ? _self.reviewCount : reviewCount // ignore: cast_nullable_to_non_nullable
as int,distanceMeters: freezed == distanceMeters ? _self.distanceMeters : distanceMeters // ignore: cast_nullable_to_non_nullable
as int?,rating: freezed == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as double?,nextFreeSlot: freezed == nextFreeSlot ? _self.nextFreeSlot : nextFreeSlot // ignore: cast_nullable_to_non_nullable
as ZonedDateTime?,isFavorite: null == isFavorite ? _self.isFavorite : isFavorite // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [PlaceSummary].
extension PlaceSummaryPatterns on PlaceSummary {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PlaceSummary value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PlaceSummary() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PlaceSummary value)  $default,){
final _that = this;
switch (_that) {
case _PlaceSummary():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PlaceSummary value)?  $default,){
final _that = this;
switch (_that) {
case _PlaceSummary() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String slug,  String name,  List<String> nicheNames,  double latitude,  double longitude,  String coverRef,  int reviewCount,  int? distanceMeters,  double? rating,  ZonedDateTime? nextFreeSlot,  bool isFavorite)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PlaceSummary() when $default != null:
return $default(_that.id,_that.slug,_that.name,_that.nicheNames,_that.latitude,_that.longitude,_that.coverRef,_that.reviewCount,_that.distanceMeters,_that.rating,_that.nextFreeSlot,_that.isFavorite);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String slug,  String name,  List<String> nicheNames,  double latitude,  double longitude,  String coverRef,  int reviewCount,  int? distanceMeters,  double? rating,  ZonedDateTime? nextFreeSlot,  bool isFavorite)  $default,) {final _that = this;
switch (_that) {
case _PlaceSummary():
return $default(_that.id,_that.slug,_that.name,_that.nicheNames,_that.latitude,_that.longitude,_that.coverRef,_that.reviewCount,_that.distanceMeters,_that.rating,_that.nextFreeSlot,_that.isFavorite);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String slug,  String name,  List<String> nicheNames,  double latitude,  double longitude,  String coverRef,  int reviewCount,  int? distanceMeters,  double? rating,  ZonedDateTime? nextFreeSlot,  bool isFavorite)?  $default,) {final _that = this;
switch (_that) {
case _PlaceSummary() when $default != null:
return $default(_that.id,_that.slug,_that.name,_that.nicheNames,_that.latitude,_that.longitude,_that.coverRef,_that.reviewCount,_that.distanceMeters,_that.rating,_that.nextFreeSlot,_that.isFavorite);case _:
  return null;

}
}

}

/// @nodoc


class _PlaceSummary implements PlaceSummary {
  const _PlaceSummary({required this.id, required this.slug, required this.name, required  List<String> nicheNames, required this.latitude, required this.longitude, required this.coverRef, required this.reviewCount, this.distanceMeters, this.rating, this.nextFreeSlot, this.isFavorite = false}): _nicheNames = nicheNames;
  

@override final  String id;
/// The address of its profile: `/places/<slug>`.
@override final  String slug;
@override final  String name;
/// The types of service it offers, in the order shown on the card.
 final  List<String> _nicheNames;
/// The types of service it offers, in the order shown on the card.
@override List<String> get nicheNames {
  if (_nicheNames is EqualUnmodifiableListView) return _nicheNames;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_nicheNames);
}

@override final  double latitude;
@override final  double longitude;
/// Where its cover photo is: an asset path or a URL.
@override final  String coverRef;
@override final  int reviewCount;
/// How far it is from the client, in meters; null when her location is
/// not known (Q10a).
@override final  int? distanceMeters;
/// From 1 to 5; null while it has no reviews.
@override final  double? rating;
/// The next time it can attend, in its own time zone; null when the
/// agenda is full or closed.
@override final  ZonedDateTime? nextFreeSlot;
/// Saved by this client.
@override@JsonKey() final  bool isFavorite;

/// Create a copy of PlaceSummary
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PlaceSummaryCopyWith<_PlaceSummary> get copyWith => __$PlaceSummaryCopyWithImpl<_PlaceSummary>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PlaceSummary&&(identical(other.id, id) || other.id == id)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.name, name) || other.name == name)&&const DeepCollectionEquality().equals(other.nicheNames, _nicheNames)&&(identical(other.latitude, latitude) || other.latitude == latitude)&&(identical(other.longitude, longitude) || other.longitude == longitude)&&(identical(other.coverRef, coverRef) || other.coverRef == coverRef)&&(identical(other.reviewCount, reviewCount) || other.reviewCount == reviewCount)&&(identical(other.distanceMeters, distanceMeters) || other.distanceMeters == distanceMeters)&&(identical(other.rating, rating) || other.rating == rating)&&(identical(other.nextFreeSlot, nextFreeSlot) || other.nextFreeSlot == nextFreeSlot)&&(identical(other.isFavorite, isFavorite) || other.isFavorite == isFavorite));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,slug,name,const DeepCollectionEquality().hash(_nicheNames),latitude,longitude,coverRef,reviewCount,distanceMeters,rating,nextFreeSlot,isFavorite);
}

@override
String toString() {
    return 'PlaceSummary(id: $id, slug: $slug, name: $name, nicheNames: $nicheNames, latitude: $latitude, longitude: $longitude, coverRef: $coverRef, reviewCount: $reviewCount, distanceMeters: $distanceMeters, rating: $rating, nextFreeSlot: $nextFreeSlot, isFavorite: $isFavorite)';
}


}

/// @nodoc
abstract mixin class _$PlaceSummaryCopyWith<$Res> implements $PlaceSummaryCopyWith<$Res> {
  factory _$PlaceSummaryCopyWith(_PlaceSummary value, $Res Function(_PlaceSummary) _then) = __$PlaceSummaryCopyWithImpl;
@override @useResult
$Res call({
 String id, String slug, String name, List<String> nicheNames, double latitude, double longitude, String coverRef, int reviewCount, int? distanceMeters, double? rating, ZonedDateTime? nextFreeSlot, bool isFavorite
});




}
/// @nodoc
class __$PlaceSummaryCopyWithImpl<$Res>
    implements _$PlaceSummaryCopyWith<$Res> {
  __$PlaceSummaryCopyWithImpl(this._self, this._then);

  final _PlaceSummary _self;
  final $Res Function(_PlaceSummary) _then;

/// Create a copy of PlaceSummary
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? slug = null,Object? name = null,Object? nicheNames = null,Object? latitude = null,Object? longitude = null,Object? coverRef = null,Object? reviewCount = null,Object? distanceMeters = freezed,Object? rating = freezed,Object? nextFreeSlot = freezed,Object? isFavorite = null,}) {
  return _then(_PlaceSummary(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,nicheNames: null == nicheNames ? _self._nicheNames : nicheNames // ignore: cast_nullable_to_non_nullable
as List<String>,latitude: null == latitude ? _self.latitude : latitude // ignore: cast_nullable_to_non_nullable
as double,longitude: null == longitude ? _self.longitude : longitude // ignore: cast_nullable_to_non_nullable
as double,coverRef: null == coverRef ? _self.coverRef : coverRef // ignore: cast_nullable_to_non_nullable
as String,reviewCount: null == reviewCount ? _self.reviewCount : reviewCount // ignore: cast_nullable_to_non_nullable
as int,distanceMeters: freezed == distanceMeters ? _self.distanceMeters : distanceMeters // ignore: cast_nullable_to_non_nullable
as int?,rating: freezed == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as double?,nextFreeSlot: freezed == nextFreeSlot ? _self.nextFreeSlot : nextFreeSlot // ignore: cast_nullable_to_non_nullable
as ZonedDateTime?,isFavorite: null == isFavorite ? _self.isFavorite : isFavorite // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
