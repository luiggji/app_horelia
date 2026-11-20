// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'filters_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$FiltersState {

 SearchFilters get filters;
/// Create a copy of FiltersState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FiltersStateCopyWith<FiltersState> get copyWith => _$FiltersStateCopyWithImpl<FiltersState>(this as FiltersState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as FiltersState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FiltersState&&(identical(other.filters, _this.filters) || other.filters == _this.filters));
}


@override
int get hashCode {
  final _this = this as FiltersState;
  return Object.hash(runtimeType,_this.filters);
}

@override
String toString() {
  final _this = this as FiltersState;
  return 'FiltersState(filters: ${_this.filters})';
}


}

/// @nodoc
abstract mixin class $FiltersStateCopyWith<$Res>  {
  factory $FiltersStateCopyWith(FiltersState value, $Res Function(FiltersState) _then) = _$FiltersStateCopyWithImpl;
@useResult
$Res call({
 SearchFilters filters
});


$SearchFiltersCopyWith<$Res> get filters;

}
/// @nodoc
class _$FiltersStateCopyWithImpl<$Res>
    implements $FiltersStateCopyWith<$Res> {
  _$FiltersStateCopyWithImpl(this._self, this._then);

  final FiltersState _self;
  final $Res Function(FiltersState) _then;

/// Create a copy of FiltersState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? filters = null,}) {
  return _then(_self.copyWith(
filters: null == filters ? _self.filters : filters // ignore: cast_nullable_to_non_nullable
as SearchFilters,
  ));
}
/// Create a copy of FiltersState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SearchFiltersCopyWith<$Res> get filters {
  
  return $SearchFiltersCopyWith<$Res>(_self.filters, (value) {
    return _then(_self.copyWith(filters: value));
  });
}
}


/// Adds pattern-matching-related methods to [FiltersState].
extension FiltersStatePatterns on FiltersState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( FiltersInitial value)?  initial,TResult Function( FiltersLoading value)?  loading,TResult Function( FiltersSuccess value)?  success,TResult Function( FiltersEmpty value)?  empty,TResult Function( FiltersFailure value)?  failure,required TResult orElse(),}){
final _that = this;
switch (_that) {
case FiltersInitial() when initial != null:
return initial(_that);case FiltersLoading() when loading != null:
return loading(_that);case FiltersSuccess() when success != null:
return success(_that);case FiltersEmpty() when empty != null:
return empty(_that);case FiltersFailure() when failure != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( FiltersInitial value)  initial,required TResult Function( FiltersLoading value)  loading,required TResult Function( FiltersSuccess value)  success,required TResult Function( FiltersEmpty value)  empty,required TResult Function( FiltersFailure value)  failure,}){
final _that = this;
switch (_that) {
case FiltersInitial():
return initial(_that);case FiltersLoading():
return loading(_that);case FiltersSuccess():
return success(_that);case FiltersEmpty():
return empty(_that);case FiltersFailure():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( FiltersInitial value)?  initial,TResult? Function( FiltersLoading value)?  loading,TResult? Function( FiltersSuccess value)?  success,TResult? Function( FiltersEmpty value)?  empty,TResult? Function( FiltersFailure value)?  failure,}){
final _that = this;
switch (_that) {
case FiltersInitial() when initial != null:
return initial(_that);case FiltersLoading() when loading != null:
return loading(_that);case FiltersSuccess() when success != null:
return success(_that);case FiltersEmpty() when empty != null:
return empty(_that);case FiltersFailure() when failure != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( SearchFilters filters)?  initial,TResult Function( SearchFilters filters)?  loading,TResult Function( SearchFilters filters,  int total)?  success,TResult Function( SearchFilters filters)?  empty,TResult Function( SearchFilters filters,  AppFailure failure)?  failure,required TResult orElse(),}) {final _that = this;
switch (_that) {
case FiltersInitial() when initial != null:
return initial(_that.filters);case FiltersLoading() when loading != null:
return loading(_that.filters);case FiltersSuccess() when success != null:
return success(_that.filters,_that.total);case FiltersEmpty() when empty != null:
return empty(_that.filters);case FiltersFailure() when failure != null:
return failure(_that.filters,_that.failure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( SearchFilters filters)  initial,required TResult Function( SearchFilters filters)  loading,required TResult Function( SearchFilters filters,  int total)  success,required TResult Function( SearchFilters filters)  empty,required TResult Function( SearchFilters filters,  AppFailure failure)  failure,}) {final _that = this;
switch (_that) {
case FiltersInitial():
return initial(_that.filters);case FiltersLoading():
return loading(_that.filters);case FiltersSuccess():
return success(_that.filters,_that.total);case FiltersEmpty():
return empty(_that.filters);case FiltersFailure():
return failure(_that.filters,_that.failure);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( SearchFilters filters)?  initial,TResult? Function( SearchFilters filters)?  loading,TResult? Function( SearchFilters filters,  int total)?  success,TResult? Function( SearchFilters filters)?  empty,TResult? Function( SearchFilters filters,  AppFailure failure)?  failure,}) {final _that = this;
switch (_that) {
case FiltersInitial() when initial != null:
return initial(_that.filters);case FiltersLoading() when loading != null:
return loading(_that.filters);case FiltersSuccess() when success != null:
return success(_that.filters,_that.total);case FiltersEmpty() when empty != null:
return empty(_that.filters);case FiltersFailure() when failure != null:
return failure(_that.filters,_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class FiltersInitial implements FiltersState {
  const FiltersInitial({required this.filters});
  

@override final  SearchFilters filters;

/// Create a copy of FiltersState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FiltersInitialCopyWith<FiltersInitial> get copyWith => _$FiltersInitialCopyWithImpl<FiltersInitial>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is FiltersInitial&&(identical(other.filters, filters) || other.filters == filters));
}


@override
int get hashCode {
    return Object.hash(runtimeType,filters);
}

@override
String toString() {
    return 'FiltersState.initial(filters: $filters)';
}


}

/// @nodoc
abstract mixin class $FiltersInitialCopyWith<$Res> implements $FiltersStateCopyWith<$Res> {
  factory $FiltersInitialCopyWith(FiltersInitial value, $Res Function(FiltersInitial) _then) = _$FiltersInitialCopyWithImpl;
@override @useResult
$Res call({
 SearchFilters filters
});


@override $SearchFiltersCopyWith<$Res> get filters;

}
/// @nodoc
class _$FiltersInitialCopyWithImpl<$Res>
    implements $FiltersInitialCopyWith<$Res> {
  _$FiltersInitialCopyWithImpl(this._self, this._then);

  final FiltersInitial _self;
  final $Res Function(FiltersInitial) _then;

/// Create a copy of FiltersState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? filters = null,}) {
  return _then(FiltersInitial(
filters: null == filters ? _self.filters : filters // ignore: cast_nullable_to_non_nullable
as SearchFilters,
  ));
}

/// Create a copy of FiltersState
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


class FiltersLoading implements FiltersState {
  const FiltersLoading({required this.filters});
  

@override final  SearchFilters filters;

/// Create a copy of FiltersState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FiltersLoadingCopyWith<FiltersLoading> get copyWith => _$FiltersLoadingCopyWithImpl<FiltersLoading>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is FiltersLoading&&(identical(other.filters, filters) || other.filters == filters));
}


@override
int get hashCode {
    return Object.hash(runtimeType,filters);
}

@override
String toString() {
    return 'FiltersState.loading(filters: $filters)';
}


}

/// @nodoc
abstract mixin class $FiltersLoadingCopyWith<$Res> implements $FiltersStateCopyWith<$Res> {
  factory $FiltersLoadingCopyWith(FiltersLoading value, $Res Function(FiltersLoading) _then) = _$FiltersLoadingCopyWithImpl;
@override @useResult
$Res call({
 SearchFilters filters
});


@override $SearchFiltersCopyWith<$Res> get filters;

}
/// @nodoc
class _$FiltersLoadingCopyWithImpl<$Res>
    implements $FiltersLoadingCopyWith<$Res> {
  _$FiltersLoadingCopyWithImpl(this._self, this._then);

  final FiltersLoading _self;
  final $Res Function(FiltersLoading) _then;

/// Create a copy of FiltersState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? filters = null,}) {
  return _then(FiltersLoading(
filters: null == filters ? _self.filters : filters // ignore: cast_nullable_to_non_nullable
as SearchFilters,
  ));
}

/// Create a copy of FiltersState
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


class FiltersSuccess implements FiltersState {
  const FiltersSuccess({required this.filters, required this.total});
  

@override final  SearchFilters filters;
 final  int total;

/// Create a copy of FiltersState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FiltersSuccessCopyWith<FiltersSuccess> get copyWith => _$FiltersSuccessCopyWithImpl<FiltersSuccess>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is FiltersSuccess&&(identical(other.filters, filters) || other.filters == filters)&&(identical(other.total, total) || other.total == total));
}


@override
int get hashCode {
    return Object.hash(runtimeType,filters,total);
}

@override
String toString() {
    return 'FiltersState.success(filters: $filters, total: $total)';
}


}

/// @nodoc
abstract mixin class $FiltersSuccessCopyWith<$Res> implements $FiltersStateCopyWith<$Res> {
  factory $FiltersSuccessCopyWith(FiltersSuccess value, $Res Function(FiltersSuccess) _then) = _$FiltersSuccessCopyWithImpl;
@override @useResult
$Res call({
 SearchFilters filters, int total
});


@override $SearchFiltersCopyWith<$Res> get filters;

}
/// @nodoc
class _$FiltersSuccessCopyWithImpl<$Res>
    implements $FiltersSuccessCopyWith<$Res> {
  _$FiltersSuccessCopyWithImpl(this._self, this._then);

  final FiltersSuccess _self;
  final $Res Function(FiltersSuccess) _then;

/// Create a copy of FiltersState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? filters = null,Object? total = null,}) {
  return _then(FiltersSuccess(
filters: null == filters ? _self.filters : filters // ignore: cast_nullable_to_non_nullable
as SearchFilters,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

/// Create a copy of FiltersState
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


class FiltersEmpty implements FiltersState {
  const FiltersEmpty({required this.filters});
  

@override final  SearchFilters filters;

/// Create a copy of FiltersState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FiltersEmptyCopyWith<FiltersEmpty> get copyWith => _$FiltersEmptyCopyWithImpl<FiltersEmpty>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is FiltersEmpty&&(identical(other.filters, filters) || other.filters == filters));
}


@override
int get hashCode {
    return Object.hash(runtimeType,filters);
}

@override
String toString() {
    return 'FiltersState.empty(filters: $filters)';
}


}

/// @nodoc
abstract mixin class $FiltersEmptyCopyWith<$Res> implements $FiltersStateCopyWith<$Res> {
  factory $FiltersEmptyCopyWith(FiltersEmpty value, $Res Function(FiltersEmpty) _then) = _$FiltersEmptyCopyWithImpl;
@override @useResult
$Res call({
 SearchFilters filters
});


@override $SearchFiltersCopyWith<$Res> get filters;

}
/// @nodoc
class _$FiltersEmptyCopyWithImpl<$Res>
    implements $FiltersEmptyCopyWith<$Res> {
  _$FiltersEmptyCopyWithImpl(this._self, this._then);

  final FiltersEmpty _self;
  final $Res Function(FiltersEmpty) _then;

/// Create a copy of FiltersState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? filters = null,}) {
  return _then(FiltersEmpty(
filters: null == filters ? _self.filters : filters // ignore: cast_nullable_to_non_nullable
as SearchFilters,
  ));
}

/// Create a copy of FiltersState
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


class FiltersFailure implements FiltersState {
  const FiltersFailure({required this.filters, required this.failure});
  

@override final  SearchFilters filters;
 final  AppFailure failure;

/// Create a copy of FiltersState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FiltersFailureCopyWith<FiltersFailure> get copyWith => _$FiltersFailureCopyWithImpl<FiltersFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is FiltersFailure&&(identical(other.filters, filters) || other.filters == filters)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,filters,failure);
}

@override
String toString() {
    return 'FiltersState.failure(filters: $filters, failure: $failure)';
}


}

/// @nodoc
abstract mixin class $FiltersFailureCopyWith<$Res> implements $FiltersStateCopyWith<$Res> {
  factory $FiltersFailureCopyWith(FiltersFailure value, $Res Function(FiltersFailure) _then) = _$FiltersFailureCopyWithImpl;
@override @useResult
$Res call({
 SearchFilters filters, AppFailure failure
});


@override $SearchFiltersCopyWith<$Res> get filters;

}
/// @nodoc
class _$FiltersFailureCopyWithImpl<$Res>
    implements $FiltersFailureCopyWith<$Res> {
  _$FiltersFailureCopyWithImpl(this._self, this._then);

  final FiltersFailure _self;
  final $Res Function(FiltersFailure) _then;

/// Create a copy of FiltersState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? filters = null,Object? failure = null,}) {
  return _then(FiltersFailure(
filters: null == filters ? _self.filters : filters // ignore: cast_nullable_to_non_nullable
as SearchFilters,failure: null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure,
  ));
}

/// Create a copy of FiltersState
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
