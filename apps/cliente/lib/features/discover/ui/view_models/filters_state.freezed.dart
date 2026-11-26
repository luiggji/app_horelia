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

 SearchFilters get filters; bool get freeTime; bool get locationKnown;
/// Create a copy of FiltersState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FiltersStateCopyWith<FiltersState> get copyWith => _$FiltersStateCopyWithImpl<FiltersState>(this as FiltersState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as FiltersState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FiltersState&&(identical(other.filters, _this.filters) || other.filters == _this.filters)&&(identical(other.freeTime, _this.freeTime) || other.freeTime == _this.freeTime)&&(identical(other.locationKnown, _this.locationKnown) || other.locationKnown == _this.locationKnown));
}


@override
int get hashCode {
  final _this = this as FiltersState;
  return Object.hash(runtimeType,_this.filters,_this.freeTime,_this.locationKnown);
}

@override
String toString() {
  final _this = this as FiltersState;
  return 'FiltersState(filters: ${_this.filters}, freeTime: ${_this.freeTime}, locationKnown: ${_this.locationKnown})';
}


}

/// @nodoc
abstract mixin class $FiltersStateCopyWith<$Res>  {
  factory $FiltersStateCopyWith(FiltersState value, $Res Function(FiltersState) _then) = _$FiltersStateCopyWithImpl;
@useResult
$Res call({
 SearchFilters filters, bool freeTime, bool locationKnown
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
@pragma('vm:prefer-inline') @override $Res call({Object? filters = null,Object? freeTime = null,Object? locationKnown = null,}) {
  return _then(_self.copyWith(
filters: null == filters ? _self.filters : filters // ignore: cast_nullable_to_non_nullable
as SearchFilters,freeTime: null == freeTime ? _self.freeTime : freeTime // ignore: cast_nullable_to_non_nullable
as bool,locationKnown: null == locationKnown ? _self.locationKnown : locationKnown // ignore: cast_nullable_to_non_nullable
as bool,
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( SearchFilters filters,  bool freeTime,  bool locationKnown)?  initial,TResult Function( SearchFilters filters,  bool freeTime,  bool locationKnown)?  loading,TResult Function( SearchFilters filters,  int total,  bool freeTime,  bool locationKnown)?  success,TResult Function( SearchFilters filters,  bool freeTime,  bool locationKnown)?  empty,TResult Function( SearchFilters filters,  AppFailure failure,  bool freeTime,  bool locationKnown)?  failure,required TResult orElse(),}) {final _that = this;
switch (_that) {
case FiltersInitial() when initial != null:
return initial(_that.filters,_that.freeTime,_that.locationKnown);case FiltersLoading() when loading != null:
return loading(_that.filters,_that.freeTime,_that.locationKnown);case FiltersSuccess() when success != null:
return success(_that.filters,_that.total,_that.freeTime,_that.locationKnown);case FiltersEmpty() when empty != null:
return empty(_that.filters,_that.freeTime,_that.locationKnown);case FiltersFailure() when failure != null:
return failure(_that.filters,_that.failure,_that.freeTime,_that.locationKnown);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( SearchFilters filters,  bool freeTime,  bool locationKnown)  initial,required TResult Function( SearchFilters filters,  bool freeTime,  bool locationKnown)  loading,required TResult Function( SearchFilters filters,  int total,  bool freeTime,  bool locationKnown)  success,required TResult Function( SearchFilters filters,  bool freeTime,  bool locationKnown)  empty,required TResult Function( SearchFilters filters,  AppFailure failure,  bool freeTime,  bool locationKnown)  failure,}) {final _that = this;
switch (_that) {
case FiltersInitial():
return initial(_that.filters,_that.freeTime,_that.locationKnown);case FiltersLoading():
return loading(_that.filters,_that.freeTime,_that.locationKnown);case FiltersSuccess():
return success(_that.filters,_that.total,_that.freeTime,_that.locationKnown);case FiltersEmpty():
return empty(_that.filters,_that.freeTime,_that.locationKnown);case FiltersFailure():
return failure(_that.filters,_that.failure,_that.freeTime,_that.locationKnown);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( SearchFilters filters,  bool freeTime,  bool locationKnown)?  initial,TResult? Function( SearchFilters filters,  bool freeTime,  bool locationKnown)?  loading,TResult? Function( SearchFilters filters,  int total,  bool freeTime,  bool locationKnown)?  success,TResult? Function( SearchFilters filters,  bool freeTime,  bool locationKnown)?  empty,TResult? Function( SearchFilters filters,  AppFailure failure,  bool freeTime,  bool locationKnown)?  failure,}) {final _that = this;
switch (_that) {
case FiltersInitial() when initial != null:
return initial(_that.filters,_that.freeTime,_that.locationKnown);case FiltersLoading() when loading != null:
return loading(_that.filters,_that.freeTime,_that.locationKnown);case FiltersSuccess() when success != null:
return success(_that.filters,_that.total,_that.freeTime,_that.locationKnown);case FiltersEmpty() when empty != null:
return empty(_that.filters,_that.freeTime,_that.locationKnown);case FiltersFailure() when failure != null:
return failure(_that.filters,_that.failure,_that.freeTime,_that.locationKnown);case _:
  return null;

}
}

}

/// @nodoc


class FiltersInitial implements FiltersState {
  const FiltersInitial({required this.filters, this.freeTime = true, this.locationKnown = true});
  

@override final  SearchFilters filters;
@override@JsonKey() final  bool freeTime;
@override@JsonKey() final  bool locationKnown;

/// Create a copy of FiltersState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FiltersInitialCopyWith<FiltersInitial> get copyWith => _$FiltersInitialCopyWithImpl<FiltersInitial>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is FiltersInitial&&(identical(other.filters, filters) || other.filters == filters)&&(identical(other.freeTime, freeTime) || other.freeTime == freeTime)&&(identical(other.locationKnown, locationKnown) || other.locationKnown == locationKnown));
}


@override
int get hashCode {
    return Object.hash(runtimeType,filters,freeTime,locationKnown);
}

@override
String toString() {
    return 'FiltersState.initial(filters: $filters, freeTime: $freeTime, locationKnown: $locationKnown)';
}


}

/// @nodoc
abstract mixin class $FiltersInitialCopyWith<$Res> implements $FiltersStateCopyWith<$Res> {
  factory $FiltersInitialCopyWith(FiltersInitial value, $Res Function(FiltersInitial) _then) = _$FiltersInitialCopyWithImpl;
@override @useResult
$Res call({
 SearchFilters filters, bool freeTime, bool locationKnown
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
@override @pragma('vm:prefer-inline') $Res call({Object? filters = null,Object? freeTime = null,Object? locationKnown = null,}) {
  return _then(FiltersInitial(
filters: null == filters ? _self.filters : filters // ignore: cast_nullable_to_non_nullable
as SearchFilters,freeTime: null == freeTime ? _self.freeTime : freeTime // ignore: cast_nullable_to_non_nullable
as bool,locationKnown: null == locationKnown ? _self.locationKnown : locationKnown // ignore: cast_nullable_to_non_nullable
as bool,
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
  const FiltersLoading({required this.filters, this.freeTime = true, this.locationKnown = true});
  

@override final  SearchFilters filters;
@override@JsonKey() final  bool freeTime;
@override@JsonKey() final  bool locationKnown;

/// Create a copy of FiltersState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FiltersLoadingCopyWith<FiltersLoading> get copyWith => _$FiltersLoadingCopyWithImpl<FiltersLoading>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is FiltersLoading&&(identical(other.filters, filters) || other.filters == filters)&&(identical(other.freeTime, freeTime) || other.freeTime == freeTime)&&(identical(other.locationKnown, locationKnown) || other.locationKnown == locationKnown));
}


@override
int get hashCode {
    return Object.hash(runtimeType,filters,freeTime,locationKnown);
}

@override
String toString() {
    return 'FiltersState.loading(filters: $filters, freeTime: $freeTime, locationKnown: $locationKnown)';
}


}

/// @nodoc
abstract mixin class $FiltersLoadingCopyWith<$Res> implements $FiltersStateCopyWith<$Res> {
  factory $FiltersLoadingCopyWith(FiltersLoading value, $Res Function(FiltersLoading) _then) = _$FiltersLoadingCopyWithImpl;
@override @useResult
$Res call({
 SearchFilters filters, bool freeTime, bool locationKnown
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
@override @pragma('vm:prefer-inline') $Res call({Object? filters = null,Object? freeTime = null,Object? locationKnown = null,}) {
  return _then(FiltersLoading(
filters: null == filters ? _self.filters : filters // ignore: cast_nullable_to_non_nullable
as SearchFilters,freeTime: null == freeTime ? _self.freeTime : freeTime // ignore: cast_nullable_to_non_nullable
as bool,locationKnown: null == locationKnown ? _self.locationKnown : locationKnown // ignore: cast_nullable_to_non_nullable
as bool,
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
  const FiltersSuccess({required this.filters, required this.total, this.freeTime = true, this.locationKnown = true});
  

@override final  SearchFilters filters;
 final  int total;
@override@JsonKey() final  bool freeTime;
@override@JsonKey() final  bool locationKnown;

/// Create a copy of FiltersState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FiltersSuccessCopyWith<FiltersSuccess> get copyWith => _$FiltersSuccessCopyWithImpl<FiltersSuccess>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is FiltersSuccess&&(identical(other.filters, filters) || other.filters == filters)&&(identical(other.total, total) || other.total == total)&&(identical(other.freeTime, freeTime) || other.freeTime == freeTime)&&(identical(other.locationKnown, locationKnown) || other.locationKnown == locationKnown));
}


@override
int get hashCode {
    return Object.hash(runtimeType,filters,total,freeTime,locationKnown);
}

@override
String toString() {
    return 'FiltersState.success(filters: $filters, total: $total, freeTime: $freeTime, locationKnown: $locationKnown)';
}


}

/// @nodoc
abstract mixin class $FiltersSuccessCopyWith<$Res> implements $FiltersStateCopyWith<$Res> {
  factory $FiltersSuccessCopyWith(FiltersSuccess value, $Res Function(FiltersSuccess) _then) = _$FiltersSuccessCopyWithImpl;
@override @useResult
$Res call({
 SearchFilters filters, int total, bool freeTime, bool locationKnown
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
@override @pragma('vm:prefer-inline') $Res call({Object? filters = null,Object? total = null,Object? freeTime = null,Object? locationKnown = null,}) {
  return _then(FiltersSuccess(
filters: null == filters ? _self.filters : filters // ignore: cast_nullable_to_non_nullable
as SearchFilters,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,freeTime: null == freeTime ? _self.freeTime : freeTime // ignore: cast_nullable_to_non_nullable
as bool,locationKnown: null == locationKnown ? _self.locationKnown : locationKnown // ignore: cast_nullable_to_non_nullable
as bool,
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
  const FiltersEmpty({required this.filters, this.freeTime = true, this.locationKnown = true});
  

@override final  SearchFilters filters;
@override@JsonKey() final  bool freeTime;
@override@JsonKey() final  bool locationKnown;

/// Create a copy of FiltersState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FiltersEmptyCopyWith<FiltersEmpty> get copyWith => _$FiltersEmptyCopyWithImpl<FiltersEmpty>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is FiltersEmpty&&(identical(other.filters, filters) || other.filters == filters)&&(identical(other.freeTime, freeTime) || other.freeTime == freeTime)&&(identical(other.locationKnown, locationKnown) || other.locationKnown == locationKnown));
}


@override
int get hashCode {
    return Object.hash(runtimeType,filters,freeTime,locationKnown);
}

@override
String toString() {
    return 'FiltersState.empty(filters: $filters, freeTime: $freeTime, locationKnown: $locationKnown)';
}


}

/// @nodoc
abstract mixin class $FiltersEmptyCopyWith<$Res> implements $FiltersStateCopyWith<$Res> {
  factory $FiltersEmptyCopyWith(FiltersEmpty value, $Res Function(FiltersEmpty) _then) = _$FiltersEmptyCopyWithImpl;
@override @useResult
$Res call({
 SearchFilters filters, bool freeTime, bool locationKnown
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
@override @pragma('vm:prefer-inline') $Res call({Object? filters = null,Object? freeTime = null,Object? locationKnown = null,}) {
  return _then(FiltersEmpty(
filters: null == filters ? _self.filters : filters // ignore: cast_nullable_to_non_nullable
as SearchFilters,freeTime: null == freeTime ? _self.freeTime : freeTime // ignore: cast_nullable_to_non_nullable
as bool,locationKnown: null == locationKnown ? _self.locationKnown : locationKnown // ignore: cast_nullable_to_non_nullable
as bool,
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
  const FiltersFailure({required this.filters, required this.failure, this.freeTime = true, this.locationKnown = true});
  

@override final  SearchFilters filters;
 final  AppFailure failure;
@override@JsonKey() final  bool freeTime;
@override@JsonKey() final  bool locationKnown;

/// Create a copy of FiltersState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FiltersFailureCopyWith<FiltersFailure> get copyWith => _$FiltersFailureCopyWithImpl<FiltersFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is FiltersFailure&&(identical(other.filters, filters) || other.filters == filters)&&(identical(other.failure, failure) || other.failure == failure)&&(identical(other.freeTime, freeTime) || other.freeTime == freeTime)&&(identical(other.locationKnown, locationKnown) || other.locationKnown == locationKnown));
}


@override
int get hashCode {
    return Object.hash(runtimeType,filters,failure,freeTime,locationKnown);
}

@override
String toString() {
    return 'FiltersState.failure(filters: $filters, failure: $failure, freeTime: $freeTime, locationKnown: $locationKnown)';
}


}

/// @nodoc
abstract mixin class $FiltersFailureCopyWith<$Res> implements $FiltersStateCopyWith<$Res> {
  factory $FiltersFailureCopyWith(FiltersFailure value, $Res Function(FiltersFailure) _then) = _$FiltersFailureCopyWithImpl;
@override @useResult
$Res call({
 SearchFilters filters, AppFailure failure, bool freeTime, bool locationKnown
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
@override @pragma('vm:prefer-inline') $Res call({Object? filters = null,Object? failure = null,Object? freeTime = null,Object? locationKnown = null,}) {
  return _then(FiltersFailure(
filters: null == filters ? _self.filters : filters // ignore: cast_nullable_to_non_nullable
as SearchFilters,failure: null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure,freeTime: null == freeTime ? _self.freeTime : freeTime // ignore: cast_nullable_to_non_nullable
as bool,locationKnown: null == locationKnown ? _self.locationKnown : locationKnown // ignore: cast_nullable_to_non_nullable
as bool,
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
