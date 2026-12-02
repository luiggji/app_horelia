// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'reviews_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ReviewsState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ReviewsState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ReviewsState()';
}


}

/// @nodoc
class $ReviewsStateCopyWith<$Res>  {
$ReviewsStateCopyWith(ReviewsState _, $Res Function(ReviewsState) __);
}


/// Adds pattern-matching-related methods to [ReviewsState].
extension ReviewsStatePatterns on ReviewsState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( ReviewsInitial value)?  initial,TResult Function( ReviewsLoading value)?  loading,TResult Function( ReviewsSuccess value)?  success,TResult Function( ReviewsEmpty value)?  empty,TResult Function( ReviewsFailure value)?  failure,required TResult orElse(),}){
final _that = this;
switch (_that) {
case ReviewsInitial() when initial != null:
return initial(_that);case ReviewsLoading() when loading != null:
return loading(_that);case ReviewsSuccess() when success != null:
return success(_that);case ReviewsEmpty() when empty != null:
return empty(_that);case ReviewsFailure() when failure != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( ReviewsInitial value)  initial,required TResult Function( ReviewsLoading value)  loading,required TResult Function( ReviewsSuccess value)  success,required TResult Function( ReviewsEmpty value)  empty,required TResult Function( ReviewsFailure value)  failure,}){
final _that = this;
switch (_that) {
case ReviewsInitial():
return initial(_that);case ReviewsLoading():
return loading(_that);case ReviewsSuccess():
return success(_that);case ReviewsEmpty():
return empty(_that);case ReviewsFailure():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( ReviewsInitial value)?  initial,TResult? Function( ReviewsLoading value)?  loading,TResult? Function( ReviewsSuccess value)?  success,TResult? Function( ReviewsEmpty value)?  empty,TResult? Function( ReviewsFailure value)?  failure,}){
final _that = this;
switch (_that) {
case ReviewsInitial() when initial != null:
return initial(_that);case ReviewsLoading() when loading != null:
return loading(_that);case ReviewsSuccess() when success != null:
return success(_that);case ReviewsEmpty() when empty != null:
return empty(_that);case ReviewsFailure() when failure != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function()?  loading,TResult Function( PlaceReviewsPage page,  List<PublicReview> reviews,  ReviewFilter filter,  String? filterName,  ReviewsListStatus status,  AppFailure? listFailure,  AppFailure? moreFailure)?  success,TResult Function()?  empty,TResult Function( AppFailure failure)?  failure,required TResult orElse(),}) {final _that = this;
switch (_that) {
case ReviewsInitial() when initial != null:
return initial();case ReviewsLoading() when loading != null:
return loading();case ReviewsSuccess() when success != null:
return success(_that.page,_that.reviews,_that.filter,_that.filterName,_that.status,_that.listFailure,_that.moreFailure);case ReviewsEmpty() when empty != null:
return empty();case ReviewsFailure() when failure != null:
return failure(_that.failure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function()  loading,required TResult Function( PlaceReviewsPage page,  List<PublicReview> reviews,  ReviewFilter filter,  String? filterName,  ReviewsListStatus status,  AppFailure? listFailure,  AppFailure? moreFailure)  success,required TResult Function()  empty,required TResult Function( AppFailure failure)  failure,}) {final _that = this;
switch (_that) {
case ReviewsInitial():
return initial();case ReviewsLoading():
return loading();case ReviewsSuccess():
return success(_that.page,_that.reviews,_that.filter,_that.filterName,_that.status,_that.listFailure,_that.moreFailure);case ReviewsEmpty():
return empty();case ReviewsFailure():
return failure(_that.failure);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function()?  loading,TResult? Function( PlaceReviewsPage page,  List<PublicReview> reviews,  ReviewFilter filter,  String? filterName,  ReviewsListStatus status,  AppFailure? listFailure,  AppFailure? moreFailure)?  success,TResult? Function()?  empty,TResult? Function( AppFailure failure)?  failure,}) {final _that = this;
switch (_that) {
case ReviewsInitial() when initial != null:
return initial();case ReviewsLoading() when loading != null:
return loading();case ReviewsSuccess() when success != null:
return success(_that.page,_that.reviews,_that.filter,_that.filterName,_that.status,_that.listFailure,_that.moreFailure);case ReviewsEmpty() when empty != null:
return empty();case ReviewsFailure() when failure != null:
return failure(_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class ReviewsInitial implements ReviewsState {
  const ReviewsInitial();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ReviewsInitial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ReviewsState.initial()';
}


}




/// @nodoc


class ReviewsLoading implements ReviewsState {
  const ReviewsLoading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ReviewsLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ReviewsState.loading()';
}


}




/// @nodoc


class ReviewsSuccess implements ReviewsState {
  const ReviewsSuccess({required this.page, required  List<PublicReview> reviews, this.filter = ReviewFilter.all, this.filterName, this.status = ReviewsListStatus.ready, this.listFailure, this.moreFailure}): _reviews = reviews;
  

 final  PlaceReviewsPage page;
 final  List<PublicReview> _reviews;
 List<PublicReview> get reviews {
  if (_reviews is EqualUnmodifiableListView) return _reviews;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_reviews);
}

@JsonKey() final  ReviewFilter filter;
/// The name of the chosen niche ("Tranças") as it was offered, so its
/// chip keeps it when a new answer no longer offers that filter.
 final  String? filterName;
@JsonKey() final  ReviewsListStatus status;
/// The first page of the chosen filter could not be read: the list
/// shows the failure with "Tentar de novo" under the filters.
 final  AppFailure? listFailure;
/// The next page could not be read: the reviews stay, with a way to
/// try again below them.
 final  AppFailure? moreFailure;

/// Create a copy of ReviewsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReviewsSuccessCopyWith<ReviewsSuccess> get copyWith => _$ReviewsSuccessCopyWithImpl<ReviewsSuccess>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ReviewsSuccess&&(identical(other.page, page) || other.page == page)&&const DeepCollectionEquality().equals(other.reviews, _reviews)&&(identical(other.filter, filter) || other.filter == filter)&&(identical(other.filterName, filterName) || other.filterName == filterName)&&(identical(other.status, status) || other.status == status)&&(identical(other.listFailure, listFailure) || other.listFailure == listFailure)&&(identical(other.moreFailure, moreFailure) || other.moreFailure == moreFailure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,page,const DeepCollectionEquality().hash(_reviews),filter,filterName,status,listFailure,moreFailure);
}

@override
String toString() {
    return 'ReviewsState.success(page: $page, reviews: $reviews, filter: $filter, filterName: $filterName, status: $status, listFailure: $listFailure, moreFailure: $moreFailure)';
}


}

/// @nodoc
abstract mixin class $ReviewsSuccessCopyWith<$Res> implements $ReviewsStateCopyWith<$Res> {
  factory $ReviewsSuccessCopyWith(ReviewsSuccess value, $Res Function(ReviewsSuccess) _then) = _$ReviewsSuccessCopyWithImpl;
@useResult
$Res call({
 PlaceReviewsPage page, List<PublicReview> reviews, ReviewFilter filter, String? filterName, ReviewsListStatus status, AppFailure? listFailure, AppFailure? moreFailure
});


$PlaceReviewsPageCopyWith<$Res> get page;$ReviewFilterCopyWith<$Res> get filter;

}
/// @nodoc
class _$ReviewsSuccessCopyWithImpl<$Res>
    implements $ReviewsSuccessCopyWith<$Res> {
  _$ReviewsSuccessCopyWithImpl(this._self, this._then);

  final ReviewsSuccess _self;
  final $Res Function(ReviewsSuccess) _then;

/// Create a copy of ReviewsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? page = null,Object? reviews = null,Object? filter = null,Object? filterName = freezed,Object? status = null,Object? listFailure = freezed,Object? moreFailure = freezed,}) {
  return _then(ReviewsSuccess(
page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as PlaceReviewsPage,reviews: null == reviews ? _self._reviews : reviews // ignore: cast_nullable_to_non_nullable
as List<PublicReview>,filter: null == filter ? _self.filter : filter // ignore: cast_nullable_to_non_nullable
as ReviewFilter,filterName: freezed == filterName ? _self.filterName : filterName // ignore: cast_nullable_to_non_nullable
as String?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ReviewsListStatus,listFailure: freezed == listFailure ? _self.listFailure : listFailure // ignore: cast_nullable_to_non_nullable
as AppFailure?,moreFailure: freezed == moreFailure ? _self.moreFailure : moreFailure // ignore: cast_nullable_to_non_nullable
as AppFailure?,
  ));
}

/// Create a copy of ReviewsState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PlaceReviewsPageCopyWith<$Res> get page {
  
  return $PlaceReviewsPageCopyWith<$Res>(_self.page, (value) {
    return _then(_self.copyWith(page: value));
  });
}/// Create a copy of ReviewsState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ReviewFilterCopyWith<$Res> get filter {
  
  return $ReviewFilterCopyWith<$Res>(_self.filter, (value) {
    return _then(_self.copyWith(filter: value));
  });
}
}

/// @nodoc


class ReviewsEmpty implements ReviewsState {
  const ReviewsEmpty();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ReviewsEmpty);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ReviewsState.empty()';
}


}




/// @nodoc


class ReviewsFailure implements ReviewsState {
  const ReviewsFailure(this.failure);
  

 final  AppFailure failure;

/// Create a copy of ReviewsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReviewsFailureCopyWith<ReviewsFailure> get copyWith => _$ReviewsFailureCopyWithImpl<ReviewsFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ReviewsFailure&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failure);
}

@override
String toString() {
    return 'ReviewsState.failure(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $ReviewsFailureCopyWith<$Res> implements $ReviewsStateCopyWith<$Res> {
  factory $ReviewsFailureCopyWith(ReviewsFailure value, $Res Function(ReviewsFailure) _then) = _$ReviewsFailureCopyWithImpl;
@useResult
$Res call({
 AppFailure failure
});




}
/// @nodoc
class _$ReviewsFailureCopyWithImpl<$Res>
    implements $ReviewsFailureCopyWith<$Res> {
  _$ReviewsFailureCopyWithImpl(this._self, this._then);

  final ReviewsFailure _self;
  final $Res Function(ReviewsFailure) _then;

/// Create a copy of ReviewsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(ReviewsFailure(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure,
  ));
}


}

// dart format on
