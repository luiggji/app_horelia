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
mixin _$DiscoverState {

 String get query; SearchFilters get filters; DiscoverLayout get layout;
/// Create a copy of DiscoverState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DiscoverStateCopyWith<DiscoverState> get copyWith => _$DiscoverStateCopyWithImpl<DiscoverState>(this as DiscoverState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as DiscoverState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DiscoverState&&(identical(other.query, _this.query) || other.query == _this.query)&&(identical(other.filters, _this.filters) || other.filters == _this.filters)&&(identical(other.layout, _this.layout) || other.layout == _this.layout));
}


@override
int get hashCode {
  final _this = this as DiscoverState;
  return Object.hash(runtimeType,_this.query,_this.filters,_this.layout);
}

@override
String toString() {
  final _this = this as DiscoverState;
  return 'DiscoverState(query: ${_this.query}, filters: ${_this.filters}, layout: ${_this.layout})';
}


}

/// @nodoc
abstract mixin class $DiscoverStateCopyWith<$Res>  {
  factory $DiscoverStateCopyWith(DiscoverState value, $Res Function(DiscoverState) _then) = _$DiscoverStateCopyWithImpl;
@useResult
$Res call({
 String query, SearchFilters filters, DiscoverLayout layout
});


$SearchFiltersCopyWith<$Res> get filters;

}
/// @nodoc
class _$DiscoverStateCopyWithImpl<$Res>
    implements $DiscoverStateCopyWith<$Res> {
  _$DiscoverStateCopyWithImpl(this._self, this._then);

  final DiscoverState _self;
  final $Res Function(DiscoverState) _then;

/// Create a copy of DiscoverState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? query = null,Object? filters = null,Object? layout = null,}) {
  return _then(_self.copyWith(
query: null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,filters: null == filters ? _self.filters : filters // ignore: cast_nullable_to_non_nullable
as SearchFilters,layout: null == layout ? _self.layout : layout // ignore: cast_nullable_to_non_nullable
as DiscoverLayout,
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( String query,  SearchFilters filters,  DiscoverLayout layout)?  initial,TResult Function( String query,  SearchFilters filters,  DiscoverLayout layout)?  loading,TResult Function( String query,  SearchFilters filters,  DiscoverLayout layout,  SearchResults results,  String? selectedPlaceId)?  success,TResult Function( String query,  SearchFilters filters,  DiscoverLayout layout,  SearchResults results)?  empty,TResult Function( String query,  SearchFilters filters,  DiscoverLayout layout,  AppFailure failure)?  failure,required TResult orElse(),}) {final _that = this;
switch (_that) {
case DiscoverInitial() when initial != null:
return initial(_that.query,_that.filters,_that.layout);case DiscoverLoading() when loading != null:
return loading(_that.query,_that.filters,_that.layout);case DiscoverSuccess() when success != null:
return success(_that.query,_that.filters,_that.layout,_that.results,_that.selectedPlaceId);case DiscoverEmpty() when empty != null:
return empty(_that.query,_that.filters,_that.layout,_that.results);case DiscoverFailure() when failure != null:
return failure(_that.query,_that.filters,_that.layout,_that.failure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( String query,  SearchFilters filters,  DiscoverLayout layout)  initial,required TResult Function( String query,  SearchFilters filters,  DiscoverLayout layout)  loading,required TResult Function( String query,  SearchFilters filters,  DiscoverLayout layout,  SearchResults results,  String? selectedPlaceId)  success,required TResult Function( String query,  SearchFilters filters,  DiscoverLayout layout,  SearchResults results)  empty,required TResult Function( String query,  SearchFilters filters,  DiscoverLayout layout,  AppFailure failure)  failure,}) {final _that = this;
switch (_that) {
case DiscoverInitial():
return initial(_that.query,_that.filters,_that.layout);case DiscoverLoading():
return loading(_that.query,_that.filters,_that.layout);case DiscoverSuccess():
return success(_that.query,_that.filters,_that.layout,_that.results,_that.selectedPlaceId);case DiscoverEmpty():
return empty(_that.query,_that.filters,_that.layout,_that.results);case DiscoverFailure():
return failure(_that.query,_that.filters,_that.layout,_that.failure);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( String query,  SearchFilters filters,  DiscoverLayout layout)?  initial,TResult? Function( String query,  SearchFilters filters,  DiscoverLayout layout)?  loading,TResult? Function( String query,  SearchFilters filters,  DiscoverLayout layout,  SearchResults results,  String? selectedPlaceId)?  success,TResult? Function( String query,  SearchFilters filters,  DiscoverLayout layout,  SearchResults results)?  empty,TResult? Function( String query,  SearchFilters filters,  DiscoverLayout layout,  AppFailure failure)?  failure,}) {final _that = this;
switch (_that) {
case DiscoverInitial() when initial != null:
return initial(_that.query,_that.filters,_that.layout);case DiscoverLoading() when loading != null:
return loading(_that.query,_that.filters,_that.layout);case DiscoverSuccess() when success != null:
return success(_that.query,_that.filters,_that.layout,_that.results,_that.selectedPlaceId);case DiscoverEmpty() when empty != null:
return empty(_that.query,_that.filters,_that.layout,_that.results);case DiscoverFailure() when failure != null:
return failure(_that.query,_that.filters,_that.layout,_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class DiscoverInitial extends DiscoverState {
  const DiscoverInitial({this.query = '', this.filters = const SearchFilters(), this.layout = DiscoverLayout.list}): super._();
  

@override@JsonKey() final  String query;
@override@JsonKey() final  SearchFilters filters;
@override@JsonKey() final  DiscoverLayout layout;

/// Create a copy of DiscoverState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DiscoverInitialCopyWith<DiscoverInitial> get copyWith => _$DiscoverInitialCopyWithImpl<DiscoverInitial>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is DiscoverInitial&&(identical(other.query, query) || other.query == query)&&(identical(other.filters, filters) || other.filters == filters)&&(identical(other.layout, layout) || other.layout == layout));
}


@override
int get hashCode {
    return Object.hash(runtimeType,query,filters,layout);
}

@override
String toString() {
    return 'DiscoverState.initial(query: $query, filters: $filters, layout: $layout)';
}


}

/// @nodoc
abstract mixin class $DiscoverInitialCopyWith<$Res> implements $DiscoverStateCopyWith<$Res> {
  factory $DiscoverInitialCopyWith(DiscoverInitial value, $Res Function(DiscoverInitial) _then) = _$DiscoverInitialCopyWithImpl;
@override @useResult
$Res call({
 String query, SearchFilters filters, DiscoverLayout layout
});


@override $SearchFiltersCopyWith<$Res> get filters;

}
/// @nodoc
class _$DiscoverInitialCopyWithImpl<$Res>
    implements $DiscoverInitialCopyWith<$Res> {
  _$DiscoverInitialCopyWithImpl(this._self, this._then);

  final DiscoverInitial _self;
  final $Res Function(DiscoverInitial) _then;

/// Create a copy of DiscoverState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? query = null,Object? filters = null,Object? layout = null,}) {
  return _then(DiscoverInitial(
query: null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,filters: null == filters ? _self.filters : filters // ignore: cast_nullable_to_non_nullable
as SearchFilters,layout: null == layout ? _self.layout : layout // ignore: cast_nullable_to_non_nullable
as DiscoverLayout,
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
}
}

/// @nodoc


class DiscoverLoading extends DiscoverState {
  const DiscoverLoading({required this.query, required this.filters, required this.layout}): super._();
  

@override final  String query;
@override final  SearchFilters filters;
@override final  DiscoverLayout layout;

/// Create a copy of DiscoverState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DiscoverLoadingCopyWith<DiscoverLoading> get copyWith => _$DiscoverLoadingCopyWithImpl<DiscoverLoading>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is DiscoverLoading&&(identical(other.query, query) || other.query == query)&&(identical(other.filters, filters) || other.filters == filters)&&(identical(other.layout, layout) || other.layout == layout));
}


@override
int get hashCode {
    return Object.hash(runtimeType,query,filters,layout);
}

@override
String toString() {
    return 'DiscoverState.loading(query: $query, filters: $filters, layout: $layout)';
}


}

/// @nodoc
abstract mixin class $DiscoverLoadingCopyWith<$Res> implements $DiscoverStateCopyWith<$Res> {
  factory $DiscoverLoadingCopyWith(DiscoverLoading value, $Res Function(DiscoverLoading) _then) = _$DiscoverLoadingCopyWithImpl;
@override @useResult
$Res call({
 String query, SearchFilters filters, DiscoverLayout layout
});


@override $SearchFiltersCopyWith<$Res> get filters;

}
/// @nodoc
class _$DiscoverLoadingCopyWithImpl<$Res>
    implements $DiscoverLoadingCopyWith<$Res> {
  _$DiscoverLoadingCopyWithImpl(this._self, this._then);

  final DiscoverLoading _self;
  final $Res Function(DiscoverLoading) _then;

/// Create a copy of DiscoverState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? query = null,Object? filters = null,Object? layout = null,}) {
  return _then(DiscoverLoading(
query: null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,filters: null == filters ? _self.filters : filters // ignore: cast_nullable_to_non_nullable
as SearchFilters,layout: null == layout ? _self.layout : layout // ignore: cast_nullable_to_non_nullable
as DiscoverLayout,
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
}
}

/// @nodoc


class DiscoverSuccess extends DiscoverState {
  const DiscoverSuccess({required this.query, required this.filters, required this.layout, required this.results, this.selectedPlaceId}): super._();
  

@override final  String query;
@override final  SearchFilters filters;
@override final  DiscoverLayout layout;
 final  SearchResults results;
 final  String? selectedPlaceId;

/// Create a copy of DiscoverState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DiscoverSuccessCopyWith<DiscoverSuccess> get copyWith => _$DiscoverSuccessCopyWithImpl<DiscoverSuccess>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is DiscoverSuccess&&(identical(other.query, query) || other.query == query)&&(identical(other.filters, filters) || other.filters == filters)&&(identical(other.layout, layout) || other.layout == layout)&&(identical(other.results, results) || other.results == results)&&(identical(other.selectedPlaceId, selectedPlaceId) || other.selectedPlaceId == selectedPlaceId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,query,filters,layout,results,selectedPlaceId);
}

@override
String toString() {
    return 'DiscoverState.success(query: $query, filters: $filters, layout: $layout, results: $results, selectedPlaceId: $selectedPlaceId)';
}


}

/// @nodoc
abstract mixin class $DiscoverSuccessCopyWith<$Res> implements $DiscoverStateCopyWith<$Res> {
  factory $DiscoverSuccessCopyWith(DiscoverSuccess value, $Res Function(DiscoverSuccess) _then) = _$DiscoverSuccessCopyWithImpl;
@override @useResult
$Res call({
 String query, SearchFilters filters, DiscoverLayout layout, SearchResults results, String? selectedPlaceId
});


@override $SearchFiltersCopyWith<$Res> get filters;$SearchResultsCopyWith<$Res> get results;

}
/// @nodoc
class _$DiscoverSuccessCopyWithImpl<$Res>
    implements $DiscoverSuccessCopyWith<$Res> {
  _$DiscoverSuccessCopyWithImpl(this._self, this._then);

  final DiscoverSuccess _self;
  final $Res Function(DiscoverSuccess) _then;

/// Create a copy of DiscoverState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? query = null,Object? filters = null,Object? layout = null,Object? results = null,Object? selectedPlaceId = freezed,}) {
  return _then(DiscoverSuccess(
query: null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,filters: null == filters ? _self.filters : filters // ignore: cast_nullable_to_non_nullable
as SearchFilters,layout: null == layout ? _self.layout : layout // ignore: cast_nullable_to_non_nullable
as DiscoverLayout,results: null == results ? _self.results : results // ignore: cast_nullable_to_non_nullable
as SearchResults,selectedPlaceId: freezed == selectedPlaceId ? _self.selectedPlaceId : selectedPlaceId // ignore: cast_nullable_to_non_nullable
as String?,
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
}
}

/// @nodoc


class DiscoverEmpty extends DiscoverState {
  const DiscoverEmpty({required this.query, required this.filters, required this.layout, required this.results}): super._();
  

@override final  String query;
@override final  SearchFilters filters;
@override final  DiscoverLayout layout;
 final  SearchResults results;

/// Create a copy of DiscoverState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DiscoverEmptyCopyWith<DiscoverEmpty> get copyWith => _$DiscoverEmptyCopyWithImpl<DiscoverEmpty>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is DiscoverEmpty&&(identical(other.query, query) || other.query == query)&&(identical(other.filters, filters) || other.filters == filters)&&(identical(other.layout, layout) || other.layout == layout)&&(identical(other.results, results) || other.results == results));
}


@override
int get hashCode {
    return Object.hash(runtimeType,query,filters,layout,results);
}

@override
String toString() {
    return 'DiscoverState.empty(query: $query, filters: $filters, layout: $layout, results: $results)';
}


}

/// @nodoc
abstract mixin class $DiscoverEmptyCopyWith<$Res> implements $DiscoverStateCopyWith<$Res> {
  factory $DiscoverEmptyCopyWith(DiscoverEmpty value, $Res Function(DiscoverEmpty) _then) = _$DiscoverEmptyCopyWithImpl;
@override @useResult
$Res call({
 String query, SearchFilters filters, DiscoverLayout layout, SearchResults results
});


@override $SearchFiltersCopyWith<$Res> get filters;$SearchResultsCopyWith<$Res> get results;

}
/// @nodoc
class _$DiscoverEmptyCopyWithImpl<$Res>
    implements $DiscoverEmptyCopyWith<$Res> {
  _$DiscoverEmptyCopyWithImpl(this._self, this._then);

  final DiscoverEmpty _self;
  final $Res Function(DiscoverEmpty) _then;

/// Create a copy of DiscoverState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? query = null,Object? filters = null,Object? layout = null,Object? results = null,}) {
  return _then(DiscoverEmpty(
query: null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,filters: null == filters ? _self.filters : filters // ignore: cast_nullable_to_non_nullable
as SearchFilters,layout: null == layout ? _self.layout : layout // ignore: cast_nullable_to_non_nullable
as DiscoverLayout,results: null == results ? _self.results : results // ignore: cast_nullable_to_non_nullable
as SearchResults,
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
}
}

/// @nodoc


class DiscoverFailure extends DiscoverState {
  const DiscoverFailure({required this.query, required this.filters, required this.layout, required this.failure}): super._();
  

@override final  String query;
@override final  SearchFilters filters;
@override final  DiscoverLayout layout;
 final  AppFailure failure;

/// Create a copy of DiscoverState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DiscoverFailureCopyWith<DiscoverFailure> get copyWith => _$DiscoverFailureCopyWithImpl<DiscoverFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is DiscoverFailure&&(identical(other.query, query) || other.query == query)&&(identical(other.filters, filters) || other.filters == filters)&&(identical(other.layout, layout) || other.layout == layout)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,query,filters,layout,failure);
}

@override
String toString() {
    return 'DiscoverState.failure(query: $query, filters: $filters, layout: $layout, failure: $failure)';
}


}

/// @nodoc
abstract mixin class $DiscoverFailureCopyWith<$Res> implements $DiscoverStateCopyWith<$Res> {
  factory $DiscoverFailureCopyWith(DiscoverFailure value, $Res Function(DiscoverFailure) _then) = _$DiscoverFailureCopyWithImpl;
@override @useResult
$Res call({
 String query, SearchFilters filters, DiscoverLayout layout, AppFailure failure
});


@override $SearchFiltersCopyWith<$Res> get filters;

}
/// @nodoc
class _$DiscoverFailureCopyWithImpl<$Res>
    implements $DiscoverFailureCopyWith<$Res> {
  _$DiscoverFailureCopyWithImpl(this._self, this._then);

  final DiscoverFailure _self;
  final $Res Function(DiscoverFailure) _then;

/// Create a copy of DiscoverState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? query = null,Object? filters = null,Object? layout = null,Object? failure = null,}) {
  return _then(DiscoverFailure(
query: null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,filters: null == filters ? _self.filters : filters // ignore: cast_nullable_to_non_nullable
as SearchFilters,layout: null == layout ? _self.layout : layout // ignore: cast_nullable_to_non_nullable
as DiscoverLayout,failure: null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure,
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
}
}

// dart format on
