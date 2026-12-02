// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'salon_reviews_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SalonReviewsState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SalonReviewsState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SalonReviewsState()';
}


}

/// @nodoc
class $SalonReviewsStateCopyWith<$Res>  {
$SalonReviewsStateCopyWith(SalonReviewsState _, $Res Function(SalonReviewsState) __);
}


/// Adds pattern-matching-related methods to [SalonReviewsState].
extension SalonReviewsStatePatterns on SalonReviewsState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( SalonReviewsInitial value)?  initial,TResult Function( SalonReviewsLoading value)?  loading,TResult Function( SalonReviewsSuccess value)?  success,TResult Function( SalonReviewsEmpty value)?  empty,TResult Function( SalonReviewsFailure value)?  failure,required TResult orElse(),}){
final _that = this;
switch (_that) {
case SalonReviewsInitial() when initial != null:
return initial(_that);case SalonReviewsLoading() when loading != null:
return loading(_that);case SalonReviewsSuccess() when success != null:
return success(_that);case SalonReviewsEmpty() when empty != null:
return empty(_that);case SalonReviewsFailure() when failure != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( SalonReviewsInitial value)  initial,required TResult Function( SalonReviewsLoading value)  loading,required TResult Function( SalonReviewsSuccess value)  success,required TResult Function( SalonReviewsEmpty value)  empty,required TResult Function( SalonReviewsFailure value)  failure,}){
final _that = this;
switch (_that) {
case SalonReviewsInitial():
return initial(_that);case SalonReviewsLoading():
return loading(_that);case SalonReviewsSuccess():
return success(_that);case SalonReviewsEmpty():
return empty(_that);case SalonReviewsFailure():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( SalonReviewsInitial value)?  initial,TResult? Function( SalonReviewsLoading value)?  loading,TResult? Function( SalonReviewsSuccess value)?  success,TResult? Function( SalonReviewsEmpty value)?  empty,TResult? Function( SalonReviewsFailure value)?  failure,}){
final _that = this;
switch (_that) {
case SalonReviewsInitial() when initial != null:
return initial(_that);case SalonReviewsLoading() when loading != null:
return loading(_that);case SalonReviewsSuccess() when success != null:
return success(_that);case SalonReviewsEmpty() when empty != null:
return empty(_that);case SalonReviewsFailure() when failure != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function( ReviewFilter filter)?  loading,TResult Function( ReviewFilter filter,  SalonReviewsPage page,  bool loadingMore,  AppFailure? moreFailure)?  success,TResult Function( ReviewFilter filter,  SalonReviewsPage page)?  empty,TResult Function( ReviewFilter filter,  AppFailure failure)?  failure,required TResult orElse(),}) {final _that = this;
switch (_that) {
case SalonReviewsInitial() when initial != null:
return initial();case SalonReviewsLoading() when loading != null:
return loading(_that.filter);case SalonReviewsSuccess() when success != null:
return success(_that.filter,_that.page,_that.loadingMore,_that.moreFailure);case SalonReviewsEmpty() when empty != null:
return empty(_that.filter,_that.page);case SalonReviewsFailure() when failure != null:
return failure(_that.filter,_that.failure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function( ReviewFilter filter)  loading,required TResult Function( ReviewFilter filter,  SalonReviewsPage page,  bool loadingMore,  AppFailure? moreFailure)  success,required TResult Function( ReviewFilter filter,  SalonReviewsPage page)  empty,required TResult Function( ReviewFilter filter,  AppFailure failure)  failure,}) {final _that = this;
switch (_that) {
case SalonReviewsInitial():
return initial();case SalonReviewsLoading():
return loading(_that.filter);case SalonReviewsSuccess():
return success(_that.filter,_that.page,_that.loadingMore,_that.moreFailure);case SalonReviewsEmpty():
return empty(_that.filter,_that.page);case SalonReviewsFailure():
return failure(_that.filter,_that.failure);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function( ReviewFilter filter)?  loading,TResult? Function( ReviewFilter filter,  SalonReviewsPage page,  bool loadingMore,  AppFailure? moreFailure)?  success,TResult? Function( ReviewFilter filter,  SalonReviewsPage page)?  empty,TResult? Function( ReviewFilter filter,  AppFailure failure)?  failure,}) {final _that = this;
switch (_that) {
case SalonReviewsInitial() when initial != null:
return initial();case SalonReviewsLoading() when loading != null:
return loading(_that.filter);case SalonReviewsSuccess() when success != null:
return success(_that.filter,_that.page,_that.loadingMore,_that.moreFailure);case SalonReviewsEmpty() when empty != null:
return empty(_that.filter,_that.page);case SalonReviewsFailure() when failure != null:
return failure(_that.filter,_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class SalonReviewsInitial implements SalonReviewsState {
  const SalonReviewsInitial();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SalonReviewsInitial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SalonReviewsState.initial()';
}


}




/// @nodoc


class SalonReviewsLoading implements SalonReviewsState {
  const SalonReviewsLoading({required this.filter});
  

 final  ReviewFilter filter;

/// Create a copy of SalonReviewsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SalonReviewsLoadingCopyWith<SalonReviewsLoading> get copyWith => _$SalonReviewsLoadingCopyWithImpl<SalonReviewsLoading>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SalonReviewsLoading&&(identical(other.filter, filter) || other.filter == filter));
}


@override
int get hashCode {
    return Object.hash(runtimeType,filter);
}

@override
String toString() {
    return 'SalonReviewsState.loading(filter: $filter)';
}


}

/// @nodoc
abstract mixin class $SalonReviewsLoadingCopyWith<$Res> implements $SalonReviewsStateCopyWith<$Res> {
  factory $SalonReviewsLoadingCopyWith(SalonReviewsLoading value, $Res Function(SalonReviewsLoading) _then) = _$SalonReviewsLoadingCopyWithImpl;
@useResult
$Res call({
 ReviewFilter filter
});




}
/// @nodoc
class _$SalonReviewsLoadingCopyWithImpl<$Res>
    implements $SalonReviewsLoadingCopyWith<$Res> {
  _$SalonReviewsLoadingCopyWithImpl(this._self, this._then);

  final SalonReviewsLoading _self;
  final $Res Function(SalonReviewsLoading) _then;

/// Create a copy of SalonReviewsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? filter = null,}) {
  return _then(SalonReviewsLoading(
filter: null == filter ? _self.filter : filter // ignore: cast_nullable_to_non_nullable
as ReviewFilter,
  ));
}


}

/// @nodoc


class SalonReviewsSuccess implements SalonReviewsState {
  const SalonReviewsSuccess({required this.filter, required this.page, this.loadingMore = false, this.moreFailure});
  

 final  ReviewFilter filter;
 final  SalonReviewsPage page;
@JsonKey() final  bool loadingMore;
 final  AppFailure? moreFailure;

/// Create a copy of SalonReviewsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SalonReviewsSuccessCopyWith<SalonReviewsSuccess> get copyWith => _$SalonReviewsSuccessCopyWithImpl<SalonReviewsSuccess>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SalonReviewsSuccess&&(identical(other.filter, filter) || other.filter == filter)&&(identical(other.page, page) || other.page == page)&&(identical(other.loadingMore, loadingMore) || other.loadingMore == loadingMore)&&(identical(other.moreFailure, moreFailure) || other.moreFailure == moreFailure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,filter,page,loadingMore,moreFailure);
}

@override
String toString() {
    return 'SalonReviewsState.success(filter: $filter, page: $page, loadingMore: $loadingMore, moreFailure: $moreFailure)';
}


}

/// @nodoc
abstract mixin class $SalonReviewsSuccessCopyWith<$Res> implements $SalonReviewsStateCopyWith<$Res> {
  factory $SalonReviewsSuccessCopyWith(SalonReviewsSuccess value, $Res Function(SalonReviewsSuccess) _then) = _$SalonReviewsSuccessCopyWithImpl;
@useResult
$Res call({
 ReviewFilter filter, SalonReviewsPage page, bool loadingMore, AppFailure? moreFailure
});


$SalonReviewsPageCopyWith<$Res> get page;

}
/// @nodoc
class _$SalonReviewsSuccessCopyWithImpl<$Res>
    implements $SalonReviewsSuccessCopyWith<$Res> {
  _$SalonReviewsSuccessCopyWithImpl(this._self, this._then);

  final SalonReviewsSuccess _self;
  final $Res Function(SalonReviewsSuccess) _then;

/// Create a copy of SalonReviewsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? filter = null,Object? page = null,Object? loadingMore = null,Object? moreFailure = freezed,}) {
  return _then(SalonReviewsSuccess(
filter: null == filter ? _self.filter : filter // ignore: cast_nullable_to_non_nullable
as ReviewFilter,page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as SalonReviewsPage,loadingMore: null == loadingMore ? _self.loadingMore : loadingMore // ignore: cast_nullable_to_non_nullable
as bool,moreFailure: freezed == moreFailure ? _self.moreFailure : moreFailure // ignore: cast_nullable_to_non_nullable
as AppFailure?,
  ));
}

/// Create a copy of SalonReviewsState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SalonReviewsPageCopyWith<$Res> get page {
  
  return $SalonReviewsPageCopyWith<$Res>(_self.page, (value) {
    return _then(_self.copyWith(page: value));
  });
}
}

/// @nodoc


class SalonReviewsEmpty implements SalonReviewsState {
  const SalonReviewsEmpty({required this.filter, required this.page});
  

 final  ReviewFilter filter;
 final  SalonReviewsPage page;

/// Create a copy of SalonReviewsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SalonReviewsEmptyCopyWith<SalonReviewsEmpty> get copyWith => _$SalonReviewsEmptyCopyWithImpl<SalonReviewsEmpty>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SalonReviewsEmpty&&(identical(other.filter, filter) || other.filter == filter)&&(identical(other.page, page) || other.page == page));
}


@override
int get hashCode {
    return Object.hash(runtimeType,filter,page);
}

@override
String toString() {
    return 'SalonReviewsState.empty(filter: $filter, page: $page)';
}


}

/// @nodoc
abstract mixin class $SalonReviewsEmptyCopyWith<$Res> implements $SalonReviewsStateCopyWith<$Res> {
  factory $SalonReviewsEmptyCopyWith(SalonReviewsEmpty value, $Res Function(SalonReviewsEmpty) _then) = _$SalonReviewsEmptyCopyWithImpl;
@useResult
$Res call({
 ReviewFilter filter, SalonReviewsPage page
});


$SalonReviewsPageCopyWith<$Res> get page;

}
/// @nodoc
class _$SalonReviewsEmptyCopyWithImpl<$Res>
    implements $SalonReviewsEmptyCopyWith<$Res> {
  _$SalonReviewsEmptyCopyWithImpl(this._self, this._then);

  final SalonReviewsEmpty _self;
  final $Res Function(SalonReviewsEmpty) _then;

/// Create a copy of SalonReviewsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? filter = null,Object? page = null,}) {
  return _then(SalonReviewsEmpty(
filter: null == filter ? _self.filter : filter // ignore: cast_nullable_to_non_nullable
as ReviewFilter,page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as SalonReviewsPage,
  ));
}

/// Create a copy of SalonReviewsState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SalonReviewsPageCopyWith<$Res> get page {
  
  return $SalonReviewsPageCopyWith<$Res>(_self.page, (value) {
    return _then(_self.copyWith(page: value));
  });
}
}

/// @nodoc


class SalonReviewsFailure implements SalonReviewsState {
  const SalonReviewsFailure({required this.filter, required this.failure});
  

 final  ReviewFilter filter;
 final  AppFailure failure;

/// Create a copy of SalonReviewsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SalonReviewsFailureCopyWith<SalonReviewsFailure> get copyWith => _$SalonReviewsFailureCopyWithImpl<SalonReviewsFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SalonReviewsFailure&&(identical(other.filter, filter) || other.filter == filter)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,filter,failure);
}

@override
String toString() {
    return 'SalonReviewsState.failure(filter: $filter, failure: $failure)';
}


}

/// @nodoc
abstract mixin class $SalonReviewsFailureCopyWith<$Res> implements $SalonReviewsStateCopyWith<$Res> {
  factory $SalonReviewsFailureCopyWith(SalonReviewsFailure value, $Res Function(SalonReviewsFailure) _then) = _$SalonReviewsFailureCopyWithImpl;
@useResult
$Res call({
 ReviewFilter filter, AppFailure failure
});




}
/// @nodoc
class _$SalonReviewsFailureCopyWithImpl<$Res>
    implements $SalonReviewsFailureCopyWith<$Res> {
  _$SalonReviewsFailureCopyWithImpl(this._self, this._then);

  final SalonReviewsFailure _self;
  final $Res Function(SalonReviewsFailure) _then;

/// Create a copy of SalonReviewsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? filter = null,Object? failure = null,}) {
  return _then(SalonReviewsFailure(
filter: null == filter ? _self.filter : filter // ignore: cast_nullable_to_non_nullable
as ReviewFilter,failure: null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure,
  ));
}


}

// dart format on
