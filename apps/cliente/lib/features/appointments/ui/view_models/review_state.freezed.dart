// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'review_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ReviewState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ReviewState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ReviewState()';
}


}

/// @nodoc
class $ReviewStateCopyWith<$Res>  {
$ReviewStateCopyWith(ReviewState _, $Res Function(ReviewState) __);
}


/// Adds pattern-matching-related methods to [ReviewState].
extension ReviewStatePatterns on ReviewState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( ReviewInitial value)?  initial,TResult Function( ReviewLoading value)?  loading,TResult Function( ReviewGuest value)?  guest,TResult Function( ReviewSuccess value)?  success,TResult Function( ReviewReviewed value)?  reviewed,TResult Function( ReviewUnavailable value)?  unavailable,TResult Function( ReviewDone value)?  done,TResult Function( ReviewFailure value)?  failure,required TResult orElse(),}){
final _that = this;
switch (_that) {
case ReviewInitial() when initial != null:
return initial(_that);case ReviewLoading() when loading != null:
return loading(_that);case ReviewGuest() when guest != null:
return guest(_that);case ReviewSuccess() when success != null:
return success(_that);case ReviewReviewed() when reviewed != null:
return reviewed(_that);case ReviewUnavailable() when unavailable != null:
return unavailable(_that);case ReviewDone() when done != null:
return done(_that);case ReviewFailure() when failure != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( ReviewInitial value)  initial,required TResult Function( ReviewLoading value)  loading,required TResult Function( ReviewGuest value)  guest,required TResult Function( ReviewSuccess value)  success,required TResult Function( ReviewReviewed value)  reviewed,required TResult Function( ReviewUnavailable value)  unavailable,required TResult Function( ReviewDone value)  done,required TResult Function( ReviewFailure value)  failure,}){
final _that = this;
switch (_that) {
case ReviewInitial():
return initial(_that);case ReviewLoading():
return loading(_that);case ReviewGuest():
return guest(_that);case ReviewSuccess():
return success(_that);case ReviewReviewed():
return reviewed(_that);case ReviewUnavailable():
return unavailable(_that);case ReviewDone():
return done(_that);case ReviewFailure():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( ReviewInitial value)?  initial,TResult? Function( ReviewLoading value)?  loading,TResult? Function( ReviewGuest value)?  guest,TResult? Function( ReviewSuccess value)?  success,TResult? Function( ReviewReviewed value)?  reviewed,TResult? Function( ReviewUnavailable value)?  unavailable,TResult? Function( ReviewDone value)?  done,TResult? Function( ReviewFailure value)?  failure,}){
final _that = this;
switch (_that) {
case ReviewInitial() when initial != null:
return initial(_that);case ReviewLoading() when loading != null:
return loading(_that);case ReviewGuest() when guest != null:
return guest(_that);case ReviewSuccess() when success != null:
return success(_that);case ReviewReviewed() when reviewed != null:
return reviewed(_that);case ReviewUnavailable() when unavailable != null:
return unavailable(_that);case ReviewDone() when done != null:
return done(_that);case ReviewFailure() when failure != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function()?  loading,TResult Function()?  guest,TResult Function( ReviewContext context,  ReviewDraft draft,  bool submitting,  Map<String, PhotoUploadStep> photos,  AppFailure? failure)?  success,TResult Function( ReviewContext context,  MyReview review,  bool deleting,  AppFailure? failure)?  reviewed,TResult Function( ReviewUnavailableReason reason,  ReviewContext? context)?  unavailable,TResult Function( MyReview review)?  done,TResult Function( AppFailure failure)?  failure,required TResult orElse(),}) {final _that = this;
switch (_that) {
case ReviewInitial() when initial != null:
return initial();case ReviewLoading() when loading != null:
return loading();case ReviewGuest() when guest != null:
return guest();case ReviewSuccess() when success != null:
return success(_that.context,_that.draft,_that.submitting,_that.photos,_that.failure);case ReviewReviewed() when reviewed != null:
return reviewed(_that.context,_that.review,_that.deleting,_that.failure);case ReviewUnavailable() when unavailable != null:
return unavailable(_that.reason,_that.context);case ReviewDone() when done != null:
return done(_that.review);case ReviewFailure() when failure != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function()  loading,required TResult Function()  guest,required TResult Function( ReviewContext context,  ReviewDraft draft,  bool submitting,  Map<String, PhotoUploadStep> photos,  AppFailure? failure)  success,required TResult Function( ReviewContext context,  MyReview review,  bool deleting,  AppFailure? failure)  reviewed,required TResult Function( ReviewUnavailableReason reason,  ReviewContext? context)  unavailable,required TResult Function( MyReview review)  done,required TResult Function( AppFailure failure)  failure,}) {final _that = this;
switch (_that) {
case ReviewInitial():
return initial();case ReviewLoading():
return loading();case ReviewGuest():
return guest();case ReviewSuccess():
return success(_that.context,_that.draft,_that.submitting,_that.photos,_that.failure);case ReviewReviewed():
return reviewed(_that.context,_that.review,_that.deleting,_that.failure);case ReviewUnavailable():
return unavailable(_that.reason,_that.context);case ReviewDone():
return done(_that.review);case ReviewFailure():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function()?  loading,TResult? Function()?  guest,TResult? Function( ReviewContext context,  ReviewDraft draft,  bool submitting,  Map<String, PhotoUploadStep> photos,  AppFailure? failure)?  success,TResult? Function( ReviewContext context,  MyReview review,  bool deleting,  AppFailure? failure)?  reviewed,TResult? Function( ReviewUnavailableReason reason,  ReviewContext? context)?  unavailable,TResult? Function( MyReview review)?  done,TResult? Function( AppFailure failure)?  failure,}) {final _that = this;
switch (_that) {
case ReviewInitial() when initial != null:
return initial();case ReviewLoading() when loading != null:
return loading();case ReviewGuest() when guest != null:
return guest();case ReviewSuccess() when success != null:
return success(_that.context,_that.draft,_that.submitting,_that.photos,_that.failure);case ReviewReviewed() when reviewed != null:
return reviewed(_that.context,_that.review,_that.deleting,_that.failure);case ReviewUnavailable() when unavailable != null:
return unavailable(_that.reason,_that.context);case ReviewDone() when done != null:
return done(_that.review);case ReviewFailure() when failure != null:
return failure(_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class ReviewInitial implements ReviewState {
  const ReviewInitial();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ReviewInitial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ReviewState.initial()';
}


}




/// @nodoc


class ReviewLoading implements ReviewState {
  const ReviewLoading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ReviewLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ReviewState.loading()';
}


}




/// @nodoc


class ReviewGuest implements ReviewState {
  const ReviewGuest();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ReviewGuest);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ReviewState.guest()';
}


}




/// @nodoc


class ReviewSuccess implements ReviewState {
  const ReviewSuccess({required this.context, required this.draft, this.submitting = false,  Map<String, PhotoUploadStep> photos = const <String, PhotoUploadStep>{}, this.failure}): _photos = photos;
  

 final  ReviewContext context;
 final  ReviewDraft draft;
/// Sending: everything is locked until the answer (rule 13).
@JsonKey() final  bool submitting;
/// Where each photo stands while it goes up, by its id.
 final  Map<String, PhotoUploadStep> _photos;
/// Where each photo stands while it goes up, by its id.
@JsonKey() Map<String, PhotoUploadStep> get photos {
  if (_photos is EqualUnmodifiableMapView) return _photos;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_photos);
}

/// Why sending did not work; what she did stays.
 final  AppFailure? failure;

/// Create a copy of ReviewState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReviewSuccessCopyWith<ReviewSuccess> get copyWith => _$ReviewSuccessCopyWithImpl<ReviewSuccess>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ReviewSuccess&&(identical(other.context, context) || other.context == context)&&(identical(other.draft, draft) || other.draft == draft)&&(identical(other.submitting, submitting) || other.submitting == submitting)&&const DeepCollectionEquality().equals(other.photos, _photos)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,context,draft,submitting,const DeepCollectionEquality().hash(_photos),failure);
}

@override
String toString() {
    return 'ReviewState.success(context: $context, draft: $draft, submitting: $submitting, photos: $photos, failure: $failure)';
}


}

/// @nodoc
abstract mixin class $ReviewSuccessCopyWith<$Res> implements $ReviewStateCopyWith<$Res> {
  factory $ReviewSuccessCopyWith(ReviewSuccess value, $Res Function(ReviewSuccess) _then) = _$ReviewSuccessCopyWithImpl;
@useResult
$Res call({
 ReviewContext context, ReviewDraft draft, bool submitting, Map<String, PhotoUploadStep> photos, AppFailure? failure
});


$ReviewContextCopyWith<$Res> get context;$ReviewDraftCopyWith<$Res> get draft;

}
/// @nodoc
class _$ReviewSuccessCopyWithImpl<$Res>
    implements $ReviewSuccessCopyWith<$Res> {
  _$ReviewSuccessCopyWithImpl(this._self, this._then);

  final ReviewSuccess _self;
  final $Res Function(ReviewSuccess) _then;

/// Create a copy of ReviewState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? context = null,Object? draft = null,Object? submitting = null,Object? photos = null,Object? failure = freezed,}) {
  return _then(ReviewSuccess(
context: null == context ? _self.context : context // ignore: cast_nullable_to_non_nullable
as ReviewContext,draft: null == draft ? _self.draft : draft // ignore: cast_nullable_to_non_nullable
as ReviewDraft,submitting: null == submitting ? _self.submitting : submitting // ignore: cast_nullable_to_non_nullable
as bool,photos: null == photos ? _self._photos : photos // ignore: cast_nullable_to_non_nullable
as Map<String, PhotoUploadStep>,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure?,
  ));
}

/// Create a copy of ReviewState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ReviewContextCopyWith<$Res> get context {
  
  return $ReviewContextCopyWith<$Res>(_self.context, (value) {
    return _then(_self.copyWith(context: value));
  });
}/// Create a copy of ReviewState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ReviewDraftCopyWith<$Res> get draft {
  
  return $ReviewDraftCopyWith<$Res>(_self.draft, (value) {
    return _then(_self.copyWith(draft: value));
  });
}
}

/// @nodoc


class ReviewReviewed implements ReviewState {
  const ReviewReviewed({required this.context, required this.review, this.deleting = false, this.failure});
  

 final  ReviewContext context;
 final  MyReview review;
/// Deleting: locked until the answer.
@JsonKey() final  bool deleting;
/// Why deleting did not work.
 final  AppFailure? failure;

/// Create a copy of ReviewState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReviewReviewedCopyWith<ReviewReviewed> get copyWith => _$ReviewReviewedCopyWithImpl<ReviewReviewed>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ReviewReviewed&&(identical(other.context, context) || other.context == context)&&(identical(other.review, review) || other.review == review)&&(identical(other.deleting, deleting) || other.deleting == deleting)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,context,review,deleting,failure);
}

@override
String toString() {
    return 'ReviewState.reviewed(context: $context, review: $review, deleting: $deleting, failure: $failure)';
}


}

/// @nodoc
abstract mixin class $ReviewReviewedCopyWith<$Res> implements $ReviewStateCopyWith<$Res> {
  factory $ReviewReviewedCopyWith(ReviewReviewed value, $Res Function(ReviewReviewed) _then) = _$ReviewReviewedCopyWithImpl;
@useResult
$Res call({
 ReviewContext context, MyReview review, bool deleting, AppFailure? failure
});


$ReviewContextCopyWith<$Res> get context;$MyReviewCopyWith<$Res> get review;

}
/// @nodoc
class _$ReviewReviewedCopyWithImpl<$Res>
    implements $ReviewReviewedCopyWith<$Res> {
  _$ReviewReviewedCopyWithImpl(this._self, this._then);

  final ReviewReviewed _self;
  final $Res Function(ReviewReviewed) _then;

/// Create a copy of ReviewState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? context = null,Object? review = null,Object? deleting = null,Object? failure = freezed,}) {
  return _then(ReviewReviewed(
context: null == context ? _self.context : context // ignore: cast_nullable_to_non_nullable
as ReviewContext,review: null == review ? _self.review : review // ignore: cast_nullable_to_non_nullable
as MyReview,deleting: null == deleting ? _self.deleting : deleting // ignore: cast_nullable_to_non_nullable
as bool,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure?,
  ));
}

/// Create a copy of ReviewState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ReviewContextCopyWith<$Res> get context {
  
  return $ReviewContextCopyWith<$Res>(_self.context, (value) {
    return _then(_self.copyWith(context: value));
  });
}/// Create a copy of ReviewState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MyReviewCopyWith<$Res> get review {
  
  return $MyReviewCopyWith<$Res>(_self.review, (value) {
    return _then(_self.copyWith(review: value));
  });
}
}

/// @nodoc


class ReviewUnavailable implements ReviewState {
  const ReviewUnavailable({required this.reason, this.context});
  

 final  ReviewUnavailableReason reason;
 final  ReviewContext? context;

/// Create a copy of ReviewState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReviewUnavailableCopyWith<ReviewUnavailable> get copyWith => _$ReviewUnavailableCopyWithImpl<ReviewUnavailable>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ReviewUnavailable&&(identical(other.reason, reason) || other.reason == reason)&&(identical(other.context, context) || other.context == context));
}


@override
int get hashCode {
    return Object.hash(runtimeType,reason,context);
}

@override
String toString() {
    return 'ReviewState.unavailable(reason: $reason, context: $context)';
}


}

/// @nodoc
abstract mixin class $ReviewUnavailableCopyWith<$Res> implements $ReviewStateCopyWith<$Res> {
  factory $ReviewUnavailableCopyWith(ReviewUnavailable value, $Res Function(ReviewUnavailable) _then) = _$ReviewUnavailableCopyWithImpl;
@useResult
$Res call({
 ReviewUnavailableReason reason, ReviewContext? context
});


$ReviewContextCopyWith<$Res>? get context;

}
/// @nodoc
class _$ReviewUnavailableCopyWithImpl<$Res>
    implements $ReviewUnavailableCopyWith<$Res> {
  _$ReviewUnavailableCopyWithImpl(this._self, this._then);

  final ReviewUnavailable _self;
  final $Res Function(ReviewUnavailable) _then;

/// Create a copy of ReviewState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? reason = null,Object? context = freezed,}) {
  return _then(ReviewUnavailable(
reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as ReviewUnavailableReason,context: freezed == context ? _self.context : context // ignore: cast_nullable_to_non_nullable
as ReviewContext?,
  ));
}

/// Create a copy of ReviewState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ReviewContextCopyWith<$Res>? get context {
    if (_self.context == null) {
    return null;
  }

  return $ReviewContextCopyWith<$Res>(_self.context!, (value) {
    return _then(_self.copyWith(context: value));
  });
}
}

/// @nodoc


class ReviewDone implements ReviewState {
  const ReviewDone({required this.review});
  

 final  MyReview review;

/// Create a copy of ReviewState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReviewDoneCopyWith<ReviewDone> get copyWith => _$ReviewDoneCopyWithImpl<ReviewDone>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ReviewDone&&(identical(other.review, review) || other.review == review));
}


@override
int get hashCode {
    return Object.hash(runtimeType,review);
}

@override
String toString() {
    return 'ReviewState.done(review: $review)';
}


}

/// @nodoc
abstract mixin class $ReviewDoneCopyWith<$Res> implements $ReviewStateCopyWith<$Res> {
  factory $ReviewDoneCopyWith(ReviewDone value, $Res Function(ReviewDone) _then) = _$ReviewDoneCopyWithImpl;
@useResult
$Res call({
 MyReview review
});


$MyReviewCopyWith<$Res> get review;

}
/// @nodoc
class _$ReviewDoneCopyWithImpl<$Res>
    implements $ReviewDoneCopyWith<$Res> {
  _$ReviewDoneCopyWithImpl(this._self, this._then);

  final ReviewDone _self;
  final $Res Function(ReviewDone) _then;

/// Create a copy of ReviewState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? review = null,}) {
  return _then(ReviewDone(
review: null == review ? _self.review : review // ignore: cast_nullable_to_non_nullable
as MyReview,
  ));
}

/// Create a copy of ReviewState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MyReviewCopyWith<$Res> get review {
  
  return $MyReviewCopyWith<$Res>(_self.review, (value) {
    return _then(_self.copyWith(review: value));
  });
}
}

/// @nodoc


class ReviewFailure implements ReviewState {
  const ReviewFailure(this.failure);
  

 final  AppFailure failure;

/// Create a copy of ReviewState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReviewFailureCopyWith<ReviewFailure> get copyWith => _$ReviewFailureCopyWithImpl<ReviewFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ReviewFailure&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failure);
}

@override
String toString() {
    return 'ReviewState.failure(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $ReviewFailureCopyWith<$Res> implements $ReviewStateCopyWith<$Res> {
  factory $ReviewFailureCopyWith(ReviewFailure value, $Res Function(ReviewFailure) _then) = _$ReviewFailureCopyWithImpl;
@useResult
$Res call({
 AppFailure failure
});




}
/// @nodoc
class _$ReviewFailureCopyWithImpl<$Res>
    implements $ReviewFailureCopyWith<$Res> {
  _$ReviewFailureCopyWithImpl(this._self, this._then);

  final ReviewFailure _self;
  final $Res Function(ReviewFailure) _then;

/// Create a copy of ReviewState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(ReviewFailure(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure,
  ));
}


}

// dart format on
