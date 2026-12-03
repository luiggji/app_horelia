// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'discover_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$DiscoverOptions {

/// "Horário hoje" and "Quando".
 bool get freeTime;/// The switch between the list and the map.
 bool get map;/// The map is the real one (Google Maps, US-030), not the illustrated
/// one of the demonstration.
 bool get realMap;
/// Create a copy of DiscoverOptions
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DiscoverOptionsCopyWith<DiscoverOptions> get copyWith => _$DiscoverOptionsCopyWithImpl<DiscoverOptions>(this as DiscoverOptions, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as DiscoverOptions;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DiscoverOptions&&(identical(other.freeTime, _this.freeTime) || other.freeTime == _this.freeTime)&&(identical(other.map, _this.map) || other.map == _this.map)&&(identical(other.realMap, _this.realMap) || other.realMap == _this.realMap));
}


@override
int get hashCode {
  final _this = this as DiscoverOptions;
  return Object.hash(runtimeType,_this.freeTime,_this.map,_this.realMap);
}

@override
String toString() {
  final _this = this as DiscoverOptions;
  return 'DiscoverOptions(freeTime: ${_this.freeTime}, map: ${_this.map}, realMap: ${_this.realMap})';
}


}

/// @nodoc
abstract mixin class $DiscoverOptionsCopyWith<$Res>  {
  factory $DiscoverOptionsCopyWith(DiscoverOptions value, $Res Function(DiscoverOptions) _then) = _$DiscoverOptionsCopyWithImpl;
@useResult
$Res call({
 bool freeTime, bool map, bool realMap
});




}
/// @nodoc
class _$DiscoverOptionsCopyWithImpl<$Res>
    implements $DiscoverOptionsCopyWith<$Res> {
  _$DiscoverOptionsCopyWithImpl(this._self, this._then);

  final DiscoverOptions _self;
  final $Res Function(DiscoverOptions) _then;

/// Create a copy of DiscoverOptions
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? freeTime = null,Object? map = null,Object? realMap = null,}) {
  return _then(DiscoverOptions(
freeTime: null == freeTime ? _self.freeTime : freeTime // ignore: cast_nullable_to_non_nullable
as bool,map: null == map ? _self.map : map // ignore: cast_nullable_to_non_nullable
as bool,realMap: null == realMap ? _self.realMap : realMap // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [DiscoverOptions].
extension DiscoverOptionsPatterns on DiscoverOptions {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DiscoverOptions value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DiscoverOptions() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DiscoverOptions value)  $default,){
final _that = this;
switch (_that) {
case _DiscoverOptions():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DiscoverOptions value)?  $default,){
final _that = this;
switch (_that) {
case _DiscoverOptions() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool freeTime,  bool map,  bool realMap)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DiscoverOptions() when $default != null:
return $default(_that.freeTime,_that.map,_that.realMap);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool freeTime,  bool map,  bool realMap)  $default,) {final _that = this;
switch (_that) {
case _DiscoverOptions():
return $default(_that.freeTime,_that.map,_that.realMap);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool freeTime,  bool map,  bool realMap)?  $default,) {final _that = this;
switch (_that) {
case _DiscoverOptions() when $default != null:
return $default(_that.freeTime,_that.map,_that.realMap);case _:
  return null;

}
}

}

/// @nodoc


class _DiscoverOptions implements DiscoverOptions {
  const _DiscoverOptions({this.freeTime = true, this.map = true, this.realMap = false});
  

/// "Horário hoje" and "Quando".
@override@JsonKey() final  bool freeTime;
/// The switch between the list and the map.
@override@JsonKey() final  bool map;
/// The map is the real one (Google Maps, US-030), not the illustrated
/// one of the demonstration.
@override@JsonKey() final  bool realMap;

/// Create a copy of DiscoverOptions
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DiscoverOptionsCopyWith<_DiscoverOptions> get copyWith => __$DiscoverOptionsCopyWithImpl<_DiscoverOptions>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DiscoverOptions&&(identical(other.freeTime, freeTime) || other.freeTime == freeTime)&&(identical(other.map, map) || other.map == map)&&(identical(other.realMap, realMap) || other.realMap == realMap));
}


@override
int get hashCode {
    return Object.hash(runtimeType,freeTime,map,realMap);
}

@override
String toString() {
    return 'DiscoverOptions(freeTime: $freeTime, map: $map, realMap: $realMap)';
}


}

/// @nodoc
abstract mixin class _$DiscoverOptionsCopyWith<$Res> implements $DiscoverOptionsCopyWith<$Res> {
  factory _$DiscoverOptionsCopyWith(_DiscoverOptions value, $Res Function(_DiscoverOptions) _then) = __$DiscoverOptionsCopyWithImpl;
@override @useResult
$Res call({
 bool freeTime, bool map, bool realMap
});




}
/// @nodoc
class __$DiscoverOptionsCopyWithImpl<$Res>
    implements _$DiscoverOptionsCopyWith<$Res> {
  __$DiscoverOptionsCopyWithImpl(this._self, this._then);

  final _DiscoverOptions _self;
  final $Res Function(_DiscoverOptions) _then;

/// Create a copy of DiscoverOptions
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? freeTime = null,Object? map = null,Object? realMap = null,}) {
  return _then(_DiscoverOptions(
freeTime: null == freeTime ? _self.freeTime : freeTime // ignore: cast_nullable_to_non_nullable
as bool,map: null == map ? _self.map : map // ignore: cast_nullable_to_non_nullable
as bool,realMap: null == realMap ? _self.realMap : realMap // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
mixin _$DiscoverState {

 String get query; SearchFilters get filters; DiscoverLayout get layout; DiscoverOptions get options;/// Whether the last search knew where the client is (Q10a).
 bool get locationKnown;
/// Create a copy of DiscoverState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DiscoverStateCopyWith<DiscoverState> get copyWith => _$DiscoverStateCopyWithImpl<DiscoverState>(this as DiscoverState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as DiscoverState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DiscoverState&&(identical(other.query, _this.query) || other.query == _this.query)&&(identical(other.filters, _this.filters) || other.filters == _this.filters)&&(identical(other.layout, _this.layout) || other.layout == _this.layout)&&(identical(other.options, _this.options) || other.options == _this.options)&&(identical(other.locationKnown, _this.locationKnown) || other.locationKnown == _this.locationKnown));
}


@override
int get hashCode {
  final _this = this as DiscoverState;
  return Object.hash(runtimeType,_this.query,_this.filters,_this.layout,_this.options,_this.locationKnown);
}

@override
String toString() {
  final _this = this as DiscoverState;
  return 'DiscoverState(query: ${_this.query}, filters: ${_this.filters}, layout: ${_this.layout}, options: ${_this.options}, locationKnown: ${_this.locationKnown})';
}


}

/// @nodoc
abstract mixin class $DiscoverStateCopyWith<$Res>  {
  factory $DiscoverStateCopyWith(DiscoverState value, $Res Function(DiscoverState) _then) = _$DiscoverStateCopyWithImpl;
@useResult
$Res call({
 String query, SearchFilters filters, DiscoverLayout layout, DiscoverOptions options, bool locationKnown
});


$SearchFiltersCopyWith<$Res> get filters;$DiscoverOptionsCopyWith<$Res> get options;

}
/// @nodoc
class _$DiscoverStateCopyWithImpl<$Res>
    implements $DiscoverStateCopyWith<$Res> {
  _$DiscoverStateCopyWithImpl(this._self, this._then);

  final DiscoverState _self;
  final $Res Function(DiscoverState) _then;

/// Create a copy of DiscoverState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? query = null,Object? filters = null,Object? layout = null,Object? options = null,Object? locationKnown = null,}) {
  return _then(_self.copyWith(
query: null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,filters: null == filters ? _self.filters : filters // ignore: cast_nullable_to_non_nullable
as SearchFilters,layout: null == layout ? _self.layout : layout // ignore: cast_nullable_to_non_nullable
as DiscoverLayout,options: null == options ? _self.options : options // ignore: cast_nullable_to_non_nullable
as DiscoverOptions,locationKnown: null == locationKnown ? _self.locationKnown : locationKnown // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of DiscoverState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SearchFiltersCopyWith<$Res> get filters {
  
  return $SearchFiltersCopyWith<$Res>(_self.filters, (value) {
    return _then(_self.copyWith(filters: value));
  });
}/// Create a copy of DiscoverState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DiscoverOptionsCopyWith<$Res> get options {
  
  return $DiscoverOptionsCopyWith<$Res>(_self.options, (value) {
    return _then(_self.copyWith(options: value));
  });
}
}


/// Adds pattern-matching-related methods to [DiscoverState].
extension DiscoverStatePatterns on DiscoverState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( DiscoverInitial value)?  initial,TResult Function( DiscoverLoading value)?  loading,TResult Function( DiscoverSuccess value)?  success,TResult Function( DiscoverEmpty value)?  empty,TResult Function( DiscoverFailure value)?  failure,required TResult orElse(),}){
final _that = this;
switch (_that) {
case DiscoverInitial() when initial != null:
return initial(_that);case DiscoverLoading() when loading != null:
return loading(_that);case DiscoverSuccess() when success != null:
return success(_that);case DiscoverEmpty() when empty != null:
return empty(_that);case DiscoverFailure() when failure != null:
return failure(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( DiscoverInitial value)  initial,required TResult Function( DiscoverLoading value)  loading,required TResult Function( DiscoverSuccess value)  success,required TResult Function( DiscoverEmpty value)  empty,required TResult Function( DiscoverFailure value)  failure,}){
final _that = this;
switch (_that) {
case DiscoverInitial():
return initial(_that);case DiscoverLoading():
return loading(_that);case DiscoverSuccess():
return success(_that);case DiscoverEmpty():
return empty(_that);case DiscoverFailure():
return failure(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( DiscoverInitial value)?  initial,TResult? Function( DiscoverLoading value)?  loading,TResult? Function( DiscoverSuccess value)?  success,TResult? Function( DiscoverEmpty value)?  empty,TResult? Function( DiscoverFailure value)?  failure,}){
final _that = this;
switch (_that) {
case DiscoverInitial() when initial != null:
return initial(_that);case DiscoverLoading() when loading != null:
return loading(_that);case DiscoverSuccess() when success != null:
return success(_that);case DiscoverEmpty() when empty != null:
return empty(_that);case DiscoverFailure() when failure != null:
return failure(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( String query,  SearchFilters filters,  DiscoverLayout layout,  DiscoverOptions options,  bool locationKnown)?  initial,TResult Function( String query,  SearchFilters filters,  DiscoverLayout layout,  DiscoverOptions options,  bool locationKnown)?  loading,TResult Function( String query,  SearchFilters filters,  DiscoverLayout layout,  SearchResults results,  String? selectedPlaceId,  DiscoverOptions options,  bool locationKnown)?  success,TResult Function( String query,  SearchFilters filters,  DiscoverLayout layout,  SearchResults results,  DiscoverOptions options,  bool locationKnown)?  empty,TResult Function( String query,  SearchFilters filters,  DiscoverLayout layout,  AppFailure failure,  DiscoverOptions options,  bool locationKnown)?  failure,required TResult orElse(),}) {final _that = this;
switch (_that) {
case DiscoverInitial() when initial != null:
return initial(_that.query,_that.filters,_that.layout,_that.options,_that.locationKnown);case DiscoverLoading() when loading != null:
return loading(_that.query,_that.filters,_that.layout,_that.options,_that.locationKnown);case DiscoverSuccess() when success != null:
return success(_that.query,_that.filters,_that.layout,_that.results,_that.selectedPlaceId,_that.options,_that.locationKnown);case DiscoverEmpty() when empty != null:
return empty(_that.query,_that.filters,_that.layout,_that.results,_that.options,_that.locationKnown);case DiscoverFailure() when failure != null:
return failure(_that.query,_that.filters,_that.layout,_that.failure,_that.options,_that.locationKnown);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( String query,  SearchFilters filters,  DiscoverLayout layout,  DiscoverOptions options,  bool locationKnown)  initial,required TResult Function( String query,  SearchFilters filters,  DiscoverLayout layout,  DiscoverOptions options,  bool locationKnown)  loading,required TResult Function( String query,  SearchFilters filters,  DiscoverLayout layout,  SearchResults results,  String? selectedPlaceId,  DiscoverOptions options,  bool locationKnown)  success,required TResult Function( String query,  SearchFilters filters,  DiscoverLayout layout,  SearchResults results,  DiscoverOptions options,  bool locationKnown)  empty,required TResult Function( String query,  SearchFilters filters,  DiscoverLayout layout,  AppFailure failure,  DiscoverOptions options,  bool locationKnown)  failure,}) {final _that = this;
switch (_that) {
case DiscoverInitial():
return initial(_that.query,_that.filters,_that.layout,_that.options,_that.locationKnown);case DiscoverLoading():
return loading(_that.query,_that.filters,_that.layout,_that.options,_that.locationKnown);case DiscoverSuccess():
return success(_that.query,_that.filters,_that.layout,_that.results,_that.selectedPlaceId,_that.options,_that.locationKnown);case DiscoverEmpty():
return empty(_that.query,_that.filters,_that.layout,_that.results,_that.options,_that.locationKnown);case DiscoverFailure():
return failure(_that.query,_that.filters,_that.layout,_that.failure,_that.options,_that.locationKnown);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( String query,  SearchFilters filters,  DiscoverLayout layout,  DiscoverOptions options,  bool locationKnown)?  initial,TResult? Function( String query,  SearchFilters filters,  DiscoverLayout layout,  DiscoverOptions options,  bool locationKnown)?  loading,TResult? Function( String query,  SearchFilters filters,  DiscoverLayout layout,  SearchResults results,  String? selectedPlaceId,  DiscoverOptions options,  bool locationKnown)?  success,TResult? Function( String query,  SearchFilters filters,  DiscoverLayout layout,  SearchResults results,  DiscoverOptions options,  bool locationKnown)?  empty,TResult? Function( String query,  SearchFilters filters,  DiscoverLayout layout,  AppFailure failure,  DiscoverOptions options,  bool locationKnown)?  failure,}) {final _that = this;
switch (_that) {
case DiscoverInitial() when initial != null:
return initial(_that.query,_that.filters,_that.layout,_that.options,_that.locationKnown);case DiscoverLoading() when loading != null:
return loading(_that.query,_that.filters,_that.layout,_that.options,_that.locationKnown);case DiscoverSuccess() when success != null:
return success(_that.query,_that.filters,_that.layout,_that.results,_that.selectedPlaceId,_that.options,_that.locationKnown);case DiscoverEmpty() when empty != null:
return empty(_that.query,_that.filters,_that.layout,_that.results,_that.options,_that.locationKnown);case DiscoverFailure() when failure != null:
return failure(_that.query,_that.filters,_that.layout,_that.failure,_that.options,_that.locationKnown);case _:
  return null;

}
}

}

/// @nodoc


class DiscoverInitial extends DiscoverState {
  const DiscoverInitial({this.query = '', this.filters = const SearchFilters(), this.layout = DiscoverLayout.list, this.options = const DiscoverOptions(), this.locationKnown = true}): super._();
  

@override@JsonKey() final  String query;
@override@JsonKey() final  SearchFilters filters;
@override@JsonKey() final  DiscoverLayout layout;
@override@JsonKey() final  DiscoverOptions options;
/// Whether the last search knew where the client is (Q10a).
@override@JsonKey() final  bool locationKnown;

/// Create a copy of DiscoverState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DiscoverInitialCopyWith<DiscoverInitial> get copyWith => _$DiscoverInitialCopyWithImpl<DiscoverInitial>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is DiscoverInitial&&(identical(other.query, query) || other.query == query)&&(identical(other.filters, filters) || other.filters == filters)&&(identical(other.layout, layout) || other.layout == layout)&&(identical(other.options, options) || other.options == options)&&(identical(other.locationKnown, locationKnown) || other.locationKnown == locationKnown));
}


@override
int get hashCode {
    return Object.hash(runtimeType,query,filters,layout,options,locationKnown);
}

@override
String toString() {
    return 'DiscoverState.initial(query: $query, filters: $filters, layout: $layout, options: $options, locationKnown: $locationKnown)';
}


}

/// @nodoc
abstract mixin class $DiscoverInitialCopyWith<$Res> implements $DiscoverStateCopyWith<$Res> {
  factory $DiscoverInitialCopyWith(DiscoverInitial value, $Res Function(DiscoverInitial) _then) = _$DiscoverInitialCopyWithImpl;
@override @useResult
$Res call({
 String query, SearchFilters filters, DiscoverLayout layout, DiscoverOptions options, bool locationKnown
});


@override $SearchFiltersCopyWith<$Res> get filters;@override $DiscoverOptionsCopyWith<$Res> get options;

}
/// @nodoc
class _$DiscoverInitialCopyWithImpl<$Res>
    implements $DiscoverInitialCopyWith<$Res> {
  _$DiscoverInitialCopyWithImpl(this._self, this._then);

  final DiscoverInitial _self;
  final $Res Function(DiscoverInitial) _then;

/// Create a copy of DiscoverState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? query = null,Object? filters = null,Object? layout = null,Object? options = null,Object? locationKnown = null,}) {
  return _then(DiscoverInitial(
query: null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,filters: null == filters ? _self.filters : filters // ignore: cast_nullable_to_non_nullable
as SearchFilters,layout: null == layout ? _self.layout : layout // ignore: cast_nullable_to_non_nullable
as DiscoverLayout,options: null == options ? _self.options : options // ignore: cast_nullable_to_non_nullable
as DiscoverOptions,locationKnown: null == locationKnown ? _self.locationKnown : locationKnown // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of DiscoverState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SearchFiltersCopyWith<$Res> get filters {
  
  return $SearchFiltersCopyWith<$Res>(_self.filters, (value) {
    return _then(_self.copyWith(filters: value));
  });
}/// Create a copy of DiscoverState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DiscoverOptionsCopyWith<$Res> get options {
  
  return $DiscoverOptionsCopyWith<$Res>(_self.options, (value) {
    return _then(_self.copyWith(options: value));
  });
}
}

/// @nodoc


class DiscoverLoading extends DiscoverState {
  const DiscoverLoading({required this.query, required this.filters, required this.layout, this.options = const DiscoverOptions(), this.locationKnown = true}): super._();
  

@override final  String query;
@override final  SearchFilters filters;
@override final  DiscoverLayout layout;
@override@JsonKey() final  DiscoverOptions options;
/// Whether the last search knew where the client is (Q10a).
@override@JsonKey() final  bool locationKnown;

/// Create a copy of DiscoverState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DiscoverLoadingCopyWith<DiscoverLoading> get copyWith => _$DiscoverLoadingCopyWithImpl<DiscoverLoading>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is DiscoverLoading&&(identical(other.query, query) || other.query == query)&&(identical(other.filters, filters) || other.filters == filters)&&(identical(other.layout, layout) || other.layout == layout)&&(identical(other.options, options) || other.options == options)&&(identical(other.locationKnown, locationKnown) || other.locationKnown == locationKnown));
}


@override
int get hashCode {
    return Object.hash(runtimeType,query,filters,layout,options,locationKnown);
}

@override
String toString() {
    return 'DiscoverState.loading(query: $query, filters: $filters, layout: $layout, options: $options, locationKnown: $locationKnown)';
}


}

/// @nodoc
abstract mixin class $DiscoverLoadingCopyWith<$Res> implements $DiscoverStateCopyWith<$Res> {
  factory $DiscoverLoadingCopyWith(DiscoverLoading value, $Res Function(DiscoverLoading) _then) = _$DiscoverLoadingCopyWithImpl;
@override @useResult
$Res call({
 String query, SearchFilters filters, DiscoverLayout layout, DiscoverOptions options, bool locationKnown
});


@override $SearchFiltersCopyWith<$Res> get filters;@override $DiscoverOptionsCopyWith<$Res> get options;

}
/// @nodoc
class _$DiscoverLoadingCopyWithImpl<$Res>
    implements $DiscoverLoadingCopyWith<$Res> {
  _$DiscoverLoadingCopyWithImpl(this._self, this._then);

  final DiscoverLoading _self;
  final $Res Function(DiscoverLoading) _then;

/// Create a copy of DiscoverState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? query = null,Object? filters = null,Object? layout = null,Object? options = null,Object? locationKnown = null,}) {
  return _then(DiscoverLoading(
query: null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,filters: null == filters ? _self.filters : filters // ignore: cast_nullable_to_non_nullable
as SearchFilters,layout: null == layout ? _self.layout : layout // ignore: cast_nullable_to_non_nullable
as DiscoverLayout,options: null == options ? _self.options : options // ignore: cast_nullable_to_non_nullable
as DiscoverOptions,locationKnown: null == locationKnown ? _self.locationKnown : locationKnown // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of DiscoverState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SearchFiltersCopyWith<$Res> get filters {
  
  return $SearchFiltersCopyWith<$Res>(_self.filters, (value) {
    return _then(_self.copyWith(filters: value));
  });
}/// Create a copy of DiscoverState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DiscoverOptionsCopyWith<$Res> get options {
  
  return $DiscoverOptionsCopyWith<$Res>(_self.options, (value) {
    return _then(_self.copyWith(options: value));
  });
}
}

/// @nodoc


class DiscoverSuccess extends DiscoverState {
  const DiscoverSuccess({required this.query, required this.filters, required this.layout, required this.results, this.selectedPlaceId, this.options = const DiscoverOptions(), this.locationKnown = true}): super._();
  

@override final  String query;
@override final  SearchFilters filters;
@override final  DiscoverLayout layout;
 final  SearchResults results;
 final  String? selectedPlaceId;
@override@JsonKey() final  DiscoverOptions options;
/// Whether the last search knew where the client is (Q10a).
@override@JsonKey() final  bool locationKnown;

/// Create a copy of DiscoverState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DiscoverSuccessCopyWith<DiscoverSuccess> get copyWith => _$DiscoverSuccessCopyWithImpl<DiscoverSuccess>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is DiscoverSuccess&&(identical(other.query, query) || other.query == query)&&(identical(other.filters, filters) || other.filters == filters)&&(identical(other.layout, layout) || other.layout == layout)&&(identical(other.results, results) || other.results == results)&&(identical(other.selectedPlaceId, selectedPlaceId) || other.selectedPlaceId == selectedPlaceId)&&(identical(other.options, options) || other.options == options)&&(identical(other.locationKnown, locationKnown) || other.locationKnown == locationKnown));
}


@override
int get hashCode {
    return Object.hash(runtimeType,query,filters,layout,results,selectedPlaceId,options,locationKnown);
}

@override
String toString() {
    return 'DiscoverState.success(query: $query, filters: $filters, layout: $layout, results: $results, selectedPlaceId: $selectedPlaceId, options: $options, locationKnown: $locationKnown)';
}


}

/// @nodoc
abstract mixin class $DiscoverSuccessCopyWith<$Res> implements $DiscoverStateCopyWith<$Res> {
  factory $DiscoverSuccessCopyWith(DiscoverSuccess value, $Res Function(DiscoverSuccess) _then) = _$DiscoverSuccessCopyWithImpl;
@override @useResult
$Res call({
 String query, SearchFilters filters, DiscoverLayout layout, SearchResults results, String? selectedPlaceId, DiscoverOptions options, bool locationKnown
});


@override $SearchFiltersCopyWith<$Res> get filters;$SearchResultsCopyWith<$Res> get results;@override $DiscoverOptionsCopyWith<$Res> get options;

}
/// @nodoc
class _$DiscoverSuccessCopyWithImpl<$Res>
    implements $DiscoverSuccessCopyWith<$Res> {
  _$DiscoverSuccessCopyWithImpl(this._self, this._then);

  final DiscoverSuccess _self;
  final $Res Function(DiscoverSuccess) _then;

/// Create a copy of DiscoverState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? query = null,Object? filters = null,Object? layout = null,Object? results = null,Object? selectedPlaceId = freezed,Object? options = null,Object? locationKnown = null,}) {
  return _then(DiscoverSuccess(
query: null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,filters: null == filters ? _self.filters : filters // ignore: cast_nullable_to_non_nullable
as SearchFilters,layout: null == layout ? _self.layout : layout // ignore: cast_nullable_to_non_nullable
as DiscoverLayout,results: null == results ? _self.results : results // ignore: cast_nullable_to_non_nullable
as SearchResults,selectedPlaceId: freezed == selectedPlaceId ? _self.selectedPlaceId : selectedPlaceId // ignore: cast_nullable_to_non_nullable
as String?,options: null == options ? _self.options : options // ignore: cast_nullable_to_non_nullable
as DiscoverOptions,locationKnown: null == locationKnown ? _self.locationKnown : locationKnown // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of DiscoverState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SearchFiltersCopyWith<$Res> get filters {
  
  return $SearchFiltersCopyWith<$Res>(_self.filters, (value) {
    return _then(_self.copyWith(filters: value));
  });
}/// Create a copy of DiscoverState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SearchResultsCopyWith<$Res> get results {
  
  return $SearchResultsCopyWith<$Res>(_self.results, (value) {
    return _then(_self.copyWith(results: value));
  });
}/// Create a copy of DiscoverState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DiscoverOptionsCopyWith<$Res> get options {
  
  return $DiscoverOptionsCopyWith<$Res>(_self.options, (value) {
    return _then(_self.copyWith(options: value));
  });
}
}

/// @nodoc


class DiscoverEmpty extends DiscoverState {
  const DiscoverEmpty({required this.query, required this.filters, required this.layout, required this.results, this.options = const DiscoverOptions(), this.locationKnown = true}): super._();
  

@override final  String query;
@override final  SearchFilters filters;
@override final  DiscoverLayout layout;
 final  SearchResults results;
@override@JsonKey() final  DiscoverOptions options;
/// Whether the last search knew where the client is (Q10a).
@override@JsonKey() final  bool locationKnown;

/// Create a copy of DiscoverState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DiscoverEmptyCopyWith<DiscoverEmpty> get copyWith => _$DiscoverEmptyCopyWithImpl<DiscoverEmpty>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is DiscoverEmpty&&(identical(other.query, query) || other.query == query)&&(identical(other.filters, filters) || other.filters == filters)&&(identical(other.layout, layout) || other.layout == layout)&&(identical(other.results, results) || other.results == results)&&(identical(other.options, options) || other.options == options)&&(identical(other.locationKnown, locationKnown) || other.locationKnown == locationKnown));
}


@override
int get hashCode {
    return Object.hash(runtimeType,query,filters,layout,results,options,locationKnown);
}

@override
String toString() {
    return 'DiscoverState.empty(query: $query, filters: $filters, layout: $layout, results: $results, options: $options, locationKnown: $locationKnown)';
}


}

/// @nodoc
abstract mixin class $DiscoverEmptyCopyWith<$Res> implements $DiscoverStateCopyWith<$Res> {
  factory $DiscoverEmptyCopyWith(DiscoverEmpty value, $Res Function(DiscoverEmpty) _then) = _$DiscoverEmptyCopyWithImpl;
@override @useResult
$Res call({
 String query, SearchFilters filters, DiscoverLayout layout, SearchResults results, DiscoverOptions options, bool locationKnown
});


@override $SearchFiltersCopyWith<$Res> get filters;$SearchResultsCopyWith<$Res> get results;@override $DiscoverOptionsCopyWith<$Res> get options;

}
/// @nodoc
class _$DiscoverEmptyCopyWithImpl<$Res>
    implements $DiscoverEmptyCopyWith<$Res> {
  _$DiscoverEmptyCopyWithImpl(this._self, this._then);

  final DiscoverEmpty _self;
  final $Res Function(DiscoverEmpty) _then;

/// Create a copy of DiscoverState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? query = null,Object? filters = null,Object? layout = null,Object? results = null,Object? options = null,Object? locationKnown = null,}) {
  return _then(DiscoverEmpty(
query: null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,filters: null == filters ? _self.filters : filters // ignore: cast_nullable_to_non_nullable
as SearchFilters,layout: null == layout ? _self.layout : layout // ignore: cast_nullable_to_non_nullable
as DiscoverLayout,results: null == results ? _self.results : results // ignore: cast_nullable_to_non_nullable
as SearchResults,options: null == options ? _self.options : options // ignore: cast_nullable_to_non_nullable
as DiscoverOptions,locationKnown: null == locationKnown ? _self.locationKnown : locationKnown // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of DiscoverState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SearchFiltersCopyWith<$Res> get filters {
  
  return $SearchFiltersCopyWith<$Res>(_self.filters, (value) {
    return _then(_self.copyWith(filters: value));
  });
}/// Create a copy of DiscoverState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SearchResultsCopyWith<$Res> get results {
  
  return $SearchResultsCopyWith<$Res>(_self.results, (value) {
    return _then(_self.copyWith(results: value));
  });
}/// Create a copy of DiscoverState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DiscoverOptionsCopyWith<$Res> get options {
  
  return $DiscoverOptionsCopyWith<$Res>(_self.options, (value) {
    return _then(_self.copyWith(options: value));
  });
}
}

/// @nodoc


class DiscoverFailure extends DiscoverState {
  const DiscoverFailure({required this.query, required this.filters, required this.layout, required this.failure, this.options = const DiscoverOptions(), this.locationKnown = true}): super._();
  

@override final  String query;
@override final  SearchFilters filters;
@override final  DiscoverLayout layout;
 final  AppFailure failure;
@override@JsonKey() final  DiscoverOptions options;
/// Whether the last search knew where the client is (Q10a).
@override@JsonKey() final  bool locationKnown;

/// Create a copy of DiscoverState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DiscoverFailureCopyWith<DiscoverFailure> get copyWith => _$DiscoverFailureCopyWithImpl<DiscoverFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is DiscoverFailure&&(identical(other.query, query) || other.query == query)&&(identical(other.filters, filters) || other.filters == filters)&&(identical(other.layout, layout) || other.layout == layout)&&(identical(other.failure, failure) || other.failure == failure)&&(identical(other.options, options) || other.options == options)&&(identical(other.locationKnown, locationKnown) || other.locationKnown == locationKnown));
}


@override
int get hashCode {
    return Object.hash(runtimeType,query,filters,layout,failure,options,locationKnown);
}

@override
String toString() {
    return 'DiscoverState.failure(query: $query, filters: $filters, layout: $layout, failure: $failure, options: $options, locationKnown: $locationKnown)';
}


}

/// @nodoc
abstract mixin class $DiscoverFailureCopyWith<$Res> implements $DiscoverStateCopyWith<$Res> {
  factory $DiscoverFailureCopyWith(DiscoverFailure value, $Res Function(DiscoverFailure) _then) = _$DiscoverFailureCopyWithImpl;
@override @useResult
$Res call({
 String query, SearchFilters filters, DiscoverLayout layout, AppFailure failure, DiscoverOptions options, bool locationKnown
});


@override $SearchFiltersCopyWith<$Res> get filters;@override $DiscoverOptionsCopyWith<$Res> get options;

}
/// @nodoc
class _$DiscoverFailureCopyWithImpl<$Res>
    implements $DiscoverFailureCopyWith<$Res> {
  _$DiscoverFailureCopyWithImpl(this._self, this._then);

  final DiscoverFailure _self;
  final $Res Function(DiscoverFailure) _then;

/// Create a copy of DiscoverState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? query = null,Object? filters = null,Object? layout = null,Object? failure = null,Object? options = null,Object? locationKnown = null,}) {
  return _then(DiscoverFailure(
query: null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,filters: null == filters ? _self.filters : filters // ignore: cast_nullable_to_non_nullable
as SearchFilters,layout: null == layout ? _self.layout : layout // ignore: cast_nullable_to_non_nullable
as DiscoverLayout,failure: null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure,options: null == options ? _self.options : options // ignore: cast_nullable_to_non_nullable
as DiscoverOptions,locationKnown: null == locationKnown ? _self.locationKnown : locationKnown // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of DiscoverState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SearchFiltersCopyWith<$Res> get filters {
  
  return $SearchFiltersCopyWith<$Res>(_self.filters, (value) {
    return _then(_self.copyWith(filters: value));
  });
}/// Create a copy of DiscoverState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DiscoverOptionsCopyWith<$Res> get options {
  
  return $DiscoverOptionsCopyWith<$Res>(_self.options, (value) {
    return _then(_self.copyWith(options: value));
  });
}
}

// dart format on
