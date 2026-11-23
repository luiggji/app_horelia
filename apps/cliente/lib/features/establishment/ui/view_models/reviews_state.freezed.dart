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
mixin _$ReviewFilter {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ReviewFilter);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ReviewFilter()';
}


}

/// @nodoc
class $ReviewFilterCopyWith<$Res>  {
$ReviewFilterCopyWith(ReviewFilter _, $Res Function(ReviewFilter) __);
}


/// Adds pattern-matching-related methods to [ReviewFilter].
extension ReviewFilterPatterns on ReviewFilter {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( ReviewFilterAll value)?  all,TResult Function( ReviewFilterWithPhotos value)?  withPhotos,TResult Function( ReviewFilterCategory value)?  category,required TResult orElse(),}){
final _that = this;
switch (_that) {
case ReviewFilterAll() when all != null:
return all(_that);case ReviewFilterWithPhotos() when withPhotos != null:
return withPhotos(_that);case ReviewFilterCategory() when category != null:
return category(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( ReviewFilterAll value)  all,required TResult Function( ReviewFilterWithPhotos value)  withPhotos,required TResult Function( ReviewFilterCategory value)  category,}){
final _that = this;
switch (_that) {
case ReviewFilterAll():
return all(_that);case ReviewFilterWithPhotos():
return withPhotos(_that);case ReviewFilterCategory():
return category(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( ReviewFilterAll value)?  all,TResult? Function( ReviewFilterWithPhotos value)?  withPhotos,TResult? Function( ReviewFilterCategory value)?  category,}){
final _that = this;
switch (_that) {
case ReviewFilterAll() when all != null:
return all(_that);case ReviewFilterWithPhotos() when withPhotos != null:
return withPhotos(_that);case ReviewFilterCategory() when category != null:
return category(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  all,TResult Function()?  withPhotos,TResult Function( String name)?  category,required TResult orElse(),}) {final _that = this;
switch (_that) {
case ReviewFilterAll() when all != null:
return all();case ReviewFilterWithPhotos() when withPhotos != null:
return withPhotos();case ReviewFilterCategory() when category != null:
return category(_that.name);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  all,required TResult Function()  withPhotos,required TResult Function( String name)  category,}) {final _that = this;
switch (_that) {
case ReviewFilterAll():
return all();case ReviewFilterWithPhotos():
return withPhotos();case ReviewFilterCategory():
return category(_that.name);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  all,TResult? Function()?  withPhotos,TResult? Function( String name)?  category,}) {final _that = this;
switch (_that) {
case ReviewFilterAll() when all != null:
return all();case ReviewFilterWithPhotos() when withPhotos != null:
return withPhotos();case ReviewFilterCategory() when category != null:
return category(_that.name);case _:
  return null;

}
}

}

/// @nodoc


class ReviewFilterAll implements ReviewFilter {
  const ReviewFilterAll();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ReviewFilterAll);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ReviewFilter.all()';
}


}




/// @nodoc


class ReviewFilterWithPhotos implements ReviewFilter {
  const ReviewFilterWithPhotos();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ReviewFilterWithPhotos);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ReviewFilter.withPhotos()';
}


}




/// @nodoc


class ReviewFilterCategory implements ReviewFilter {
  const ReviewFilterCategory(this.name);
  

 final  String name;

/// Create a copy of ReviewFilter
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReviewFilterCategoryCopyWith<ReviewFilterCategory> get copyWith => _$ReviewFilterCategoryCopyWithImpl<ReviewFilterCategory>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ReviewFilterCategory&&(identical(other.name, name) || other.name == name));
}


@override
int get hashCode {
    return Object.hash(runtimeType,name);
}

@override
String toString() {
    return 'ReviewFilter.category(name: $name)';
}


}

/// @nodoc
abstract mixin class $ReviewFilterCategoryCopyWith<$Res> implements $ReviewFilterCopyWith<$Res> {
  factory $ReviewFilterCategoryCopyWith(ReviewFilterCategory value, $Res Function(ReviewFilterCategory) _then) = _$ReviewFilterCategoryCopyWithImpl;
@useResult
$Res call({
 String name
});




}
/// @nodoc
class _$ReviewFilterCategoryCopyWithImpl<$Res>
    implements $ReviewFilterCategoryCopyWith<$Res> {
  _$ReviewFilterCategoryCopyWithImpl(this._self, this._then);

  final ReviewFilterCategory _self;
  final $Res Function(ReviewFilterCategory) _then;

/// Create a copy of ReviewFilter
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? name = null,}) {
  return _then(ReviewFilterCategory(
null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function()?  loading,TResult Function( PlaceReviews reviews,  ReviewFilter filter)?  success,TResult Function()?  empty,TResult Function( AppFailure failure)?  failure,required TResult orElse(),}) {final _that = this;
switch (_that) {
case ReviewsInitial() when initial != null:
return initial();case ReviewsLoading() when loading != null:
return loading();case ReviewsSuccess() when success != null:
return success(_that.reviews,_that.filter);case ReviewsEmpty() when empty != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function()  loading,required TResult Function( PlaceReviews reviews,  ReviewFilter filter)  success,required TResult Function()  empty,required TResult Function( AppFailure failure)  failure,}) {final _that = this;
switch (_that) {
case ReviewsInitial():
return initial();case ReviewsLoading():
return loading();case ReviewsSuccess():
return success(_that.reviews,_that.filter);case ReviewsEmpty():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function()?  loading,TResult? Function( PlaceReviews reviews,  ReviewFilter filter)?  success,TResult? Function()?  empty,TResult? Function( AppFailure failure)?  failure,}) {final _that = this;
switch (_that) {
case ReviewsInitial() when initial != null:
return initial();case ReviewsLoading() when loading != null:
return loading();case ReviewsSuccess() when success != null:
return success(_that.reviews,_that.filter);case ReviewsEmpty() when empty != null:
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
  const ReviewsSuccess({required this.reviews, this.filter = const ReviewFilter.all()});
  

 final  PlaceReviews reviews;
@JsonKey() final  ReviewFilter filter;

/// Create a copy of ReviewsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReviewsSuccessCopyWith<ReviewsSuccess> get copyWith => _$ReviewsSuccessCopyWithImpl<ReviewsSuccess>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ReviewsSuccess&&(identical(other.reviews, reviews) || other.reviews == reviews)&&(identical(other.filter, filter) || other.filter == filter));
}


@override
int get hashCode {
    return Object.hash(runtimeType,reviews,filter);
}

@override
String toString() {
    return 'ReviewsState.success(reviews: $reviews, filter: $filter)';
}


}

/// @nodoc
abstract mixin class $ReviewsSuccessCopyWith<$Res> implements $ReviewsStateCopyWith<$Res> {
  factory $ReviewsSuccessCopyWith(ReviewsSuccess value, $Res Function(ReviewsSuccess) _then) = _$ReviewsSuccessCopyWithImpl;
@useResult
$Res call({
 PlaceReviews reviews, ReviewFilter filter
});


$PlaceReviewsCopyWith<$Res> get reviews;$ReviewFilterCopyWith<$Res> get filter;

}
/// @nodoc
class _$ReviewsSuccessCopyWithImpl<$Res>
    implements $ReviewsSuccessCopyWith<$Res> {
  _$ReviewsSuccessCopyWithImpl(this._self, this._then);

  final ReviewsSuccess _self;
  final $Res Function(ReviewsSuccess) _then;

/// Create a copy of ReviewsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? reviews = null,Object? filter = null,}) {
  return _then(ReviewsSuccess(
reviews: null == reviews ? _self.reviews : reviews // ignore: cast_nullable_to_non_nullable
as PlaceReviews,filter: null == filter ? _self.filter : filter // ignore: cast_nullable_to_non_nullable
as ReviewFilter,
  ));
}

/// Create a copy of ReviewsState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PlaceReviewsCopyWith<$Res> get reviews {
  
  return $PlaceReviewsCopyWith<$Res>(_self.reviews, (value) {
    return _then(_self.copyWith(reviews: value));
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
