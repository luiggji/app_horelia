// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'search_results.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SearchResults {

 List<PlaceSummary> get places;/// How many places match in all; the list may bring only the first.
 int get total;/// The city searched in.
 String get cityName;/// Where the client is (or the center of the city), for the map.
 double get latitude; double get longitude;/// Other searches with results, offered when this one has none.
 List<String> get alternatives;/// Whether the search knew where the client is. Without it, the
/// distances are not shown, and "Mais perto" and "Distância de você"
/// are off (Q10a).
 bool get locationKnown;
/// Create a copy of SearchResults
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SearchResultsCopyWith<SearchResults> get copyWith => _$SearchResultsCopyWithImpl<SearchResults>(this as SearchResults, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SearchResults;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SearchResults&&const DeepCollectionEquality().equals(other.places, _this.places)&&(identical(other.total, _this.total) || other.total == _this.total)&&(identical(other.cityName, _this.cityName) || other.cityName == _this.cityName)&&(identical(other.latitude, _this.latitude) || other.latitude == _this.latitude)&&(identical(other.longitude, _this.longitude) || other.longitude == _this.longitude)&&const DeepCollectionEquality().equals(other.alternatives, _this.alternatives)&&(identical(other.locationKnown, _this.locationKnown) || other.locationKnown == _this.locationKnown));
}


@override
int get hashCode {
  final _this = this as SearchResults;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.places),_this.total,_this.cityName,_this.latitude,_this.longitude,const DeepCollectionEquality().hash(_this.alternatives),_this.locationKnown);
}

@override
String toString() {
  final _this = this as SearchResults;
  return 'SearchResults(places: ${_this.places}, total: ${_this.total}, cityName: ${_this.cityName}, latitude: ${_this.latitude}, longitude: ${_this.longitude}, alternatives: ${_this.alternatives}, locationKnown: ${_this.locationKnown})';
}


}

/// @nodoc
abstract mixin class $SearchResultsCopyWith<$Res>  {
  factory $SearchResultsCopyWith(SearchResults value, $Res Function(SearchResults) _then) = _$SearchResultsCopyWithImpl;
@useResult
$Res call({
 List<PlaceSummary> places, int total, String cityName, double latitude, double longitude, List<String> alternatives, bool locationKnown
});




}
/// @nodoc
class _$SearchResultsCopyWithImpl<$Res>
    implements $SearchResultsCopyWith<$Res> {
  _$SearchResultsCopyWithImpl(this._self, this._then);

  final SearchResults _self;
  final $Res Function(SearchResults) _then;

/// Create a copy of SearchResults
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? places = null,Object? total = null,Object? cityName = null,Object? latitude = null,Object? longitude = null,Object? alternatives = null,Object? locationKnown = null,}) {
  return _then(SearchResults(
places: null == places ? _self.places : places // ignore: cast_nullable_to_non_nullable
as List<PlaceSummary>,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,cityName: null == cityName ? _self.cityName : cityName // ignore: cast_nullable_to_non_nullable
as String,latitude: null == latitude ? _self.latitude : latitude // ignore: cast_nullable_to_non_nullable
as double,longitude: null == longitude ? _self.longitude : longitude // ignore: cast_nullable_to_non_nullable
as double,alternatives: null == alternatives ? _self.alternatives : alternatives // ignore: cast_nullable_to_non_nullable
as List<String>,locationKnown: null == locationKnown ? _self.locationKnown : locationKnown // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [SearchResults].
extension SearchResultsPatterns on SearchResults {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SearchResults value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SearchResults() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SearchResults value)  $default,){
final _that = this;
switch (_that) {
case _SearchResults():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SearchResults value)?  $default,){
final _that = this;
switch (_that) {
case _SearchResults() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<PlaceSummary> places,  int total,  String cityName,  double latitude,  double longitude,  List<String> alternatives,  bool locationKnown)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SearchResults() when $default != null:
return $default(_that.places,_that.total,_that.cityName,_that.latitude,_that.longitude,_that.alternatives,_that.locationKnown);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<PlaceSummary> places,  int total,  String cityName,  double latitude,  double longitude,  List<String> alternatives,  bool locationKnown)  $default,) {final _that = this;
switch (_that) {
case _SearchResults():
return $default(_that.places,_that.total,_that.cityName,_that.latitude,_that.longitude,_that.alternatives,_that.locationKnown);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<PlaceSummary> places,  int total,  String cityName,  double latitude,  double longitude,  List<String> alternatives,  bool locationKnown)?  $default,) {final _that = this;
switch (_that) {
case _SearchResults() when $default != null:
return $default(_that.places,_that.total,_that.cityName,_that.latitude,_that.longitude,_that.alternatives,_that.locationKnown);case _:
  return null;

}
}

}

/// @nodoc


class _SearchResults extends SearchResults {
  const _SearchResults({required  List<PlaceSummary> places, required this.total, required this.cityName, required this.latitude, required this.longitude,  List<String> alternatives = const <String>[], this.locationKnown = true}): _places = places,_alternatives = alternatives,super._();
  

 final  List<PlaceSummary> _places;
@override List<PlaceSummary> get places {
  if (_places is EqualUnmodifiableListView) return _places;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_places);
}

/// How many places match in all; the list may bring only the first.
@override final  int total;
/// The city searched in.
@override final  String cityName;
/// Where the client is (or the center of the city), for the map.
@override final  double latitude;
@override final  double longitude;
/// Other searches with results, offered when this one has none.
 final  List<String> _alternatives;
/// Other searches with results, offered when this one has none.
@override@JsonKey() List<String> get alternatives {
  if (_alternatives is EqualUnmodifiableListView) return _alternatives;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_alternatives);
}

/// Whether the search knew where the client is. Without it, the
/// distances are not shown, and "Mais perto" and "Distância de você"
/// are off (Q10a).
@override@JsonKey() final  bool locationKnown;

/// Create a copy of SearchResults
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SearchResultsCopyWith<_SearchResults> get copyWith => __$SearchResultsCopyWithImpl<_SearchResults>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SearchResults&&const DeepCollectionEquality().equals(other.places, _places)&&(identical(other.total, total) || other.total == total)&&(identical(other.cityName, cityName) || other.cityName == cityName)&&(identical(other.latitude, latitude) || other.latitude == latitude)&&(identical(other.longitude, longitude) || other.longitude == longitude)&&const DeepCollectionEquality().equals(other.alternatives, _alternatives)&&(identical(other.locationKnown, locationKnown) || other.locationKnown == locationKnown));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_places),total,cityName,latitude,longitude,const DeepCollectionEquality().hash(_alternatives),locationKnown);
}

@override
String toString() {
    return 'SearchResults(places: $places, total: $total, cityName: $cityName, latitude: $latitude, longitude: $longitude, alternatives: $alternatives, locationKnown: $locationKnown)';
}


}

/// @nodoc
abstract mixin class _$SearchResultsCopyWith<$Res> implements $SearchResultsCopyWith<$Res> {
  factory _$SearchResultsCopyWith(_SearchResults value, $Res Function(_SearchResults) _then) = __$SearchResultsCopyWithImpl;
@override @useResult
$Res call({
 List<PlaceSummary> places, int total, String cityName, double latitude, double longitude, List<String> alternatives, bool locationKnown
});




}
/// @nodoc
class __$SearchResultsCopyWithImpl<$Res>
    implements _$SearchResultsCopyWith<$Res> {
  __$SearchResultsCopyWithImpl(this._self, this._then);

  final _SearchResults _self;
  final $Res Function(_SearchResults) _then;

/// Create a copy of SearchResults
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? places = null,Object? total = null,Object? cityName = null,Object? latitude = null,Object? longitude = null,Object? alternatives = null,Object? locationKnown = null,}) {
  return _then(_SearchResults(
places: null == places ? _self._places : places // ignore: cast_nullable_to_non_nullable
as List<PlaceSummary>,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,cityName: null == cityName ? _self.cityName : cityName // ignore: cast_nullable_to_non_nullable
as String,latitude: null == latitude ? _self.latitude : latitude // ignore: cast_nullable_to_non_nullable
as double,longitude: null == longitude ? _self.longitude : longitude // ignore: cast_nullable_to_non_nullable
as double,alternatives: null == alternatives ? _self._alternatives : alternatives // ignore: cast_nullable_to_non_nullable
as List<String>,locationKnown: null == locationKnown ? _self.locationKnown : locationKnown // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
mixin _$ServiceSuggestion {

 String get name; String get nicheName; int get placeCount;
/// Create a copy of ServiceSuggestion
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ServiceSuggestionCopyWith<ServiceSuggestion> get copyWith => _$ServiceSuggestionCopyWithImpl<ServiceSuggestion>(this as ServiceSuggestion, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ServiceSuggestion;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ServiceSuggestion&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.nicheName, _this.nicheName) || other.nicheName == _this.nicheName)&&(identical(other.placeCount, _this.placeCount) || other.placeCount == _this.placeCount));
}


@override
int get hashCode {
  final _this = this as ServiceSuggestion;
  return Object.hash(runtimeType,_this.name,_this.nicheName,_this.placeCount);
}

@override
String toString() {
  final _this = this as ServiceSuggestion;
  return 'ServiceSuggestion(name: ${_this.name}, nicheName: ${_this.nicheName}, placeCount: ${_this.placeCount})';
}


}

/// @nodoc
abstract mixin class $ServiceSuggestionCopyWith<$Res>  {
  factory $ServiceSuggestionCopyWith(ServiceSuggestion value, $Res Function(ServiceSuggestion) _then) = _$ServiceSuggestionCopyWithImpl;
@useResult
$Res call({
 String name, String nicheName, int placeCount
});




}
/// @nodoc
class _$ServiceSuggestionCopyWithImpl<$Res>
    implements $ServiceSuggestionCopyWith<$Res> {
  _$ServiceSuggestionCopyWithImpl(this._self, this._then);

  final ServiceSuggestion _self;
  final $Res Function(ServiceSuggestion) _then;

/// Create a copy of ServiceSuggestion
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? nicheName = null,Object? placeCount = null,}) {
  return _then(ServiceSuggestion(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,nicheName: null == nicheName ? _self.nicheName : nicheName // ignore: cast_nullable_to_non_nullable
as String,placeCount: null == placeCount ? _self.placeCount : placeCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [ServiceSuggestion].
extension ServiceSuggestionPatterns on ServiceSuggestion {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ServiceSuggestion value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ServiceSuggestion() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ServiceSuggestion value)  $default,){
final _that = this;
switch (_that) {
case _ServiceSuggestion():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ServiceSuggestion value)?  $default,){
final _that = this;
switch (_that) {
case _ServiceSuggestion() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  String nicheName,  int placeCount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ServiceSuggestion() when $default != null:
return $default(_that.name,_that.nicheName,_that.placeCount);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  String nicheName,  int placeCount)  $default,) {final _that = this;
switch (_that) {
case _ServiceSuggestion():
return $default(_that.name,_that.nicheName,_that.placeCount);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  String nicheName,  int placeCount)?  $default,) {final _that = this;
switch (_that) {
case _ServiceSuggestion() when $default != null:
return $default(_that.name,_that.nicheName,_that.placeCount);case _:
  return null;

}
}

}

/// @nodoc


class _ServiceSuggestion implements ServiceSuggestion {
  const _ServiceSuggestion({required this.name, required this.nicheName, required this.placeCount});
  

@override final  String name;
@override final  String nicheName;
@override final  int placeCount;

/// Create a copy of ServiceSuggestion
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ServiceSuggestionCopyWith<_ServiceSuggestion> get copyWith => __$ServiceSuggestionCopyWithImpl<_ServiceSuggestion>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ServiceSuggestion&&(identical(other.name, name) || other.name == name)&&(identical(other.nicheName, nicheName) || other.nicheName == nicheName)&&(identical(other.placeCount, placeCount) || other.placeCount == placeCount));
}


@override
int get hashCode {
    return Object.hash(runtimeType,name,nicheName,placeCount);
}

@override
String toString() {
    return 'ServiceSuggestion(name: $name, nicheName: $nicheName, placeCount: $placeCount)';
}


}

/// @nodoc
abstract mixin class _$ServiceSuggestionCopyWith<$Res> implements $ServiceSuggestionCopyWith<$Res> {
  factory _$ServiceSuggestionCopyWith(_ServiceSuggestion value, $Res Function(_ServiceSuggestion) _then) = __$ServiceSuggestionCopyWithImpl;
@override @useResult
$Res call({
 String name, String nicheName, int placeCount
});




}
/// @nodoc
class __$ServiceSuggestionCopyWithImpl<$Res>
    implements _$ServiceSuggestionCopyWith<$Res> {
  __$ServiceSuggestionCopyWithImpl(this._self, this._then);

  final _ServiceSuggestion _self;
  final $Res Function(_ServiceSuggestion) _then;

/// Create a copy of ServiceSuggestion
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? nicheName = null,Object? placeCount = null,}) {
  return _then(_ServiceSuggestion(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,nicheName: null == nicheName ? _self.nicheName : nicheName // ignore: cast_nullable_to_non_nullable
as String,placeCount: null == placeCount ? _self.placeCount : placeCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc
mixin _$SearchSuggestions {

 List<ServiceSuggestion> get services; List<PlaceSummary> get places;/// The client's last searches, newest first.
 List<String> get recent;
/// Create a copy of SearchSuggestions
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SearchSuggestionsCopyWith<SearchSuggestions> get copyWith => _$SearchSuggestionsCopyWithImpl<SearchSuggestions>(this as SearchSuggestions, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SearchSuggestions;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SearchSuggestions&&const DeepCollectionEquality().equals(other.services, _this.services)&&const DeepCollectionEquality().equals(other.places, _this.places)&&const DeepCollectionEquality().equals(other.recent, _this.recent));
}


@override
int get hashCode {
  final _this = this as SearchSuggestions;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.services),const DeepCollectionEquality().hash(_this.places),const DeepCollectionEquality().hash(_this.recent));
}

@override
String toString() {
  final _this = this as SearchSuggestions;
  return 'SearchSuggestions(services: ${_this.services}, places: ${_this.places}, recent: ${_this.recent})';
}


}

/// @nodoc
abstract mixin class $SearchSuggestionsCopyWith<$Res>  {
  factory $SearchSuggestionsCopyWith(SearchSuggestions value, $Res Function(SearchSuggestions) _then) = _$SearchSuggestionsCopyWithImpl;
@useResult
$Res call({
 List<ServiceSuggestion> services, List<PlaceSummary> places, List<String> recent
});




}
/// @nodoc
class _$SearchSuggestionsCopyWithImpl<$Res>
    implements $SearchSuggestionsCopyWith<$Res> {
  _$SearchSuggestionsCopyWithImpl(this._self, this._then);

  final SearchSuggestions _self;
  final $Res Function(SearchSuggestions) _then;

/// Create a copy of SearchSuggestions
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? services = null,Object? places = null,Object? recent = null,}) {
  return _then(SearchSuggestions(
services: null == services ? _self.services : services // ignore: cast_nullable_to_non_nullable
as List<ServiceSuggestion>,places: null == places ? _self.places : places // ignore: cast_nullable_to_non_nullable
as List<PlaceSummary>,recent: null == recent ? _self.recent : recent // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [SearchSuggestions].
extension SearchSuggestionsPatterns on SearchSuggestions {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SearchSuggestions value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SearchSuggestions() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SearchSuggestions value)  $default,){
final _that = this;
switch (_that) {
case _SearchSuggestions():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SearchSuggestions value)?  $default,){
final _that = this;
switch (_that) {
case _SearchSuggestions() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<ServiceSuggestion> services,  List<PlaceSummary> places,  List<String> recent)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SearchSuggestions() when $default != null:
return $default(_that.services,_that.places,_that.recent);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<ServiceSuggestion> services,  List<PlaceSummary> places,  List<String> recent)  $default,) {final _that = this;
switch (_that) {
case _SearchSuggestions():
return $default(_that.services,_that.places,_that.recent);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<ServiceSuggestion> services,  List<PlaceSummary> places,  List<String> recent)?  $default,) {final _that = this;
switch (_that) {
case _SearchSuggestions() when $default != null:
return $default(_that.services,_that.places,_that.recent);case _:
  return null;

}
}

}

/// @nodoc


class _SearchSuggestions extends SearchSuggestions {
  const _SearchSuggestions({ List<ServiceSuggestion> services = const <ServiceSuggestion>[],  List<PlaceSummary> places = const <PlaceSummary>[],  List<String> recent = const <String>[]}): _services = services,_places = places,_recent = recent,super._();
  

 final  List<ServiceSuggestion> _services;
@override@JsonKey() List<ServiceSuggestion> get services {
  if (_services is EqualUnmodifiableListView) return _services;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_services);
}

 final  List<PlaceSummary> _places;
@override@JsonKey() List<PlaceSummary> get places {
  if (_places is EqualUnmodifiableListView) return _places;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_places);
}

/// The client's last searches, newest first.
 final  List<String> _recent;
/// The client's last searches, newest first.
@override@JsonKey() List<String> get recent {
  if (_recent is EqualUnmodifiableListView) return _recent;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_recent);
}


/// Create a copy of SearchSuggestions
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SearchSuggestionsCopyWith<_SearchSuggestions> get copyWith => __$SearchSuggestionsCopyWithImpl<_SearchSuggestions>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SearchSuggestions&&const DeepCollectionEquality().equals(other.services, _services)&&const DeepCollectionEquality().equals(other.places, _places)&&const DeepCollectionEquality().equals(other.recent, _recent));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_services),const DeepCollectionEquality().hash(_places),const DeepCollectionEquality().hash(_recent));
}

@override
String toString() {
    return 'SearchSuggestions(services: $services, places: $places, recent: $recent)';
}


}

/// @nodoc
abstract mixin class _$SearchSuggestionsCopyWith<$Res> implements $SearchSuggestionsCopyWith<$Res> {
  factory _$SearchSuggestionsCopyWith(_SearchSuggestions value, $Res Function(_SearchSuggestions) _then) = __$SearchSuggestionsCopyWithImpl;
@override @useResult
$Res call({
 List<ServiceSuggestion> services, List<PlaceSummary> places, List<String> recent
});




}
/// @nodoc
class __$SearchSuggestionsCopyWithImpl<$Res>
    implements _$SearchSuggestionsCopyWith<$Res> {
  __$SearchSuggestionsCopyWithImpl(this._self, this._then);

  final _SearchSuggestions _self;
  final $Res Function(_SearchSuggestions) _then;

/// Create a copy of SearchSuggestions
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? services = null,Object? places = null,Object? recent = null,}) {
  return _then(_SearchSuggestions(
services: null == services ? _self._services : services // ignore: cast_nullable_to_non_nullable
as List<ServiceSuggestion>,places: null == places ? _self._places : places // ignore: cast_nullable_to_non_nullable
as List<PlaceSummary>,recent: null == recent ? _self._recent : recent // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}

// dart format on
