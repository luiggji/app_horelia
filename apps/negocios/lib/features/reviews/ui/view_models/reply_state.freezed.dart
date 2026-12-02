// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'reply_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ReplyState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ReplyState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ReplyState()';
}


}

/// @nodoc
class $ReplyStateCopyWith<$Res>  {
$ReplyStateCopyWith(ReplyState _, $Res Function(ReplyState) __);
}


/// Adds pattern-matching-related methods to [ReplyState].
extension ReplyStatePatterns on ReplyState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( ReplyEditing value)?  editing,TResult Function( ReplySending value)?  sending,TResult Function( ReplyDeleting value)?  deleting,TResult Function( ReplySaved value)?  saved,TResult Function( ReplyDeleted value)?  deleted,required TResult orElse(),}){
final _that = this;
switch (_that) {
case ReplyEditing() when editing != null:
return editing(_that);case ReplySending() when sending != null:
return sending(_that);case ReplyDeleting() when deleting != null:
return deleting(_that);case ReplySaved() when saved != null:
return saved(_that);case ReplyDeleted() when deleted != null:
return deleted(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( ReplyEditing value)  editing,required TResult Function( ReplySending value)  sending,required TResult Function( ReplyDeleting value)  deleting,required TResult Function( ReplySaved value)  saved,required TResult Function( ReplyDeleted value)  deleted,}){
final _that = this;
switch (_that) {
case ReplyEditing():
return editing(_that);case ReplySending():
return sending(_that);case ReplyDeleting():
return deleting(_that);case ReplySaved():
return saved(_that);case ReplyDeleted():
return deleted(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( ReplyEditing value)?  editing,TResult? Function( ReplySending value)?  sending,TResult? Function( ReplyDeleting value)?  deleting,TResult? Function( ReplySaved value)?  saved,TResult? Function( ReplyDeleted value)?  deleted,}){
final _that = this;
switch (_that) {
case ReplyEditing() when editing != null:
return editing(_that);case ReplySending() when sending != null:
return sending(_that);case ReplyDeleting() when deleting != null:
return deleting(_that);case ReplySaved() when saved != null:
return saved(_that);case ReplyDeleted() when deleted != null:
return deleted(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( String text,  AppFailure? failure)?  editing,TResult Function( String text)?  sending,TResult Function( String text)?  deleting,TResult Function( SalonReview review,  bool edited)?  saved,TResult Function( SalonReview review)?  deleted,required TResult orElse(),}) {final _that = this;
switch (_that) {
case ReplyEditing() when editing != null:
return editing(_that.text,_that.failure);case ReplySending() when sending != null:
return sending(_that.text);case ReplyDeleting() when deleting != null:
return deleting(_that.text);case ReplySaved() when saved != null:
return saved(_that.review,_that.edited);case ReplyDeleted() when deleted != null:
return deleted(_that.review);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( String text,  AppFailure? failure)  editing,required TResult Function( String text)  sending,required TResult Function( String text)  deleting,required TResult Function( SalonReview review,  bool edited)  saved,required TResult Function( SalonReview review)  deleted,}) {final _that = this;
switch (_that) {
case ReplyEditing():
return editing(_that.text,_that.failure);case ReplySending():
return sending(_that.text);case ReplyDeleting():
return deleting(_that.text);case ReplySaved():
return saved(_that.review,_that.edited);case ReplyDeleted():
return deleted(_that.review);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( String text,  AppFailure? failure)?  editing,TResult? Function( String text)?  sending,TResult? Function( String text)?  deleting,TResult? Function( SalonReview review,  bool edited)?  saved,TResult? Function( SalonReview review)?  deleted,}) {final _that = this;
switch (_that) {
case ReplyEditing() when editing != null:
return editing(_that.text,_that.failure);case ReplySending() when sending != null:
return sending(_that.text);case ReplyDeleting() when deleting != null:
return deleting(_that.text);case ReplySaved() when saved != null:
return saved(_that.review,_that.edited);case ReplyDeleted() when deleted != null:
return deleted(_that.review);case _:
  return null;

}
}

}

/// @nodoc


class ReplyEditing implements ReplyState {
  const ReplyEditing({this.text = '', this.failure});
  

@JsonKey() final  String text;
 final  AppFailure? failure;

/// Create a copy of ReplyState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReplyEditingCopyWith<ReplyEditing> get copyWith => _$ReplyEditingCopyWithImpl<ReplyEditing>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ReplyEditing&&(identical(other.text, text) || other.text == text)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,text,failure);
}

@override
String toString() {
    return 'ReplyState.editing(text: $text, failure: $failure)';
}


}

/// @nodoc
abstract mixin class $ReplyEditingCopyWith<$Res> implements $ReplyStateCopyWith<$Res> {
  factory $ReplyEditingCopyWith(ReplyEditing value, $Res Function(ReplyEditing) _then) = _$ReplyEditingCopyWithImpl;
@useResult
$Res call({
 String text, AppFailure? failure
});




}
/// @nodoc
class _$ReplyEditingCopyWithImpl<$Res>
    implements $ReplyEditingCopyWith<$Res> {
  _$ReplyEditingCopyWithImpl(this._self, this._then);

  final ReplyEditing _self;
  final $Res Function(ReplyEditing) _then;

/// Create a copy of ReplyState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? text = null,Object? failure = freezed,}) {
  return _then(ReplyEditing(
text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure?,
  ));
}


}

/// @nodoc


class ReplySending implements ReplyState {
  const ReplySending({required this.text});
  

 final  String text;

/// Create a copy of ReplyState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReplySendingCopyWith<ReplySending> get copyWith => _$ReplySendingCopyWithImpl<ReplySending>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ReplySending&&(identical(other.text, text) || other.text == text));
}


@override
int get hashCode {
    return Object.hash(runtimeType,text);
}

@override
String toString() {
    return 'ReplyState.sending(text: $text)';
}


}

/// @nodoc
abstract mixin class $ReplySendingCopyWith<$Res> implements $ReplyStateCopyWith<$Res> {
  factory $ReplySendingCopyWith(ReplySending value, $Res Function(ReplySending) _then) = _$ReplySendingCopyWithImpl;
@useResult
$Res call({
 String text
});




}
/// @nodoc
class _$ReplySendingCopyWithImpl<$Res>
    implements $ReplySendingCopyWith<$Res> {
  _$ReplySendingCopyWithImpl(this._self, this._then);

  final ReplySending _self;
  final $Res Function(ReplySending) _then;

/// Create a copy of ReplyState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? text = null,}) {
  return _then(ReplySending(
text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class ReplyDeleting implements ReplyState {
  const ReplyDeleting({required this.text});
  

 final  String text;

/// Create a copy of ReplyState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReplyDeletingCopyWith<ReplyDeleting> get copyWith => _$ReplyDeletingCopyWithImpl<ReplyDeleting>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ReplyDeleting&&(identical(other.text, text) || other.text == text));
}


@override
int get hashCode {
    return Object.hash(runtimeType,text);
}

@override
String toString() {
    return 'ReplyState.deleting(text: $text)';
}


}

/// @nodoc
abstract mixin class $ReplyDeletingCopyWith<$Res> implements $ReplyStateCopyWith<$Res> {
  factory $ReplyDeletingCopyWith(ReplyDeleting value, $Res Function(ReplyDeleting) _then) = _$ReplyDeletingCopyWithImpl;
@useResult
$Res call({
 String text
});




}
/// @nodoc
class _$ReplyDeletingCopyWithImpl<$Res>
    implements $ReplyDeletingCopyWith<$Res> {
  _$ReplyDeletingCopyWithImpl(this._self, this._then);

  final ReplyDeleting _self;
  final $Res Function(ReplyDeleting) _then;

/// Create a copy of ReplyState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? text = null,}) {
  return _then(ReplyDeleting(
text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class ReplySaved implements ReplyState {
  const ReplySaved({required this.review, required this.edited});
  

 final  SalonReview review;
 final  bool edited;

/// Create a copy of ReplyState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReplySavedCopyWith<ReplySaved> get copyWith => _$ReplySavedCopyWithImpl<ReplySaved>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ReplySaved&&(identical(other.review, review) || other.review == review)&&(identical(other.edited, edited) || other.edited == edited));
}


@override
int get hashCode {
    return Object.hash(runtimeType,review,edited);
}

@override
String toString() {
    return 'ReplyState.saved(review: $review, edited: $edited)';
}


}

/// @nodoc
abstract mixin class $ReplySavedCopyWith<$Res> implements $ReplyStateCopyWith<$Res> {
  factory $ReplySavedCopyWith(ReplySaved value, $Res Function(ReplySaved) _then) = _$ReplySavedCopyWithImpl;
@useResult
$Res call({
 SalonReview review, bool edited
});


$SalonReviewCopyWith<$Res> get review;

}
/// @nodoc
class _$ReplySavedCopyWithImpl<$Res>
    implements $ReplySavedCopyWith<$Res> {
  _$ReplySavedCopyWithImpl(this._self, this._then);

  final ReplySaved _self;
  final $Res Function(ReplySaved) _then;

/// Create a copy of ReplyState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? review = null,Object? edited = null,}) {
  return _then(ReplySaved(
review: null == review ? _self.review : review // ignore: cast_nullable_to_non_nullable
as SalonReview,edited: null == edited ? _self.edited : edited // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of ReplyState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SalonReviewCopyWith<$Res> get review {
  
  return $SalonReviewCopyWith<$Res>(_self.review, (value) {
    return _then(_self.copyWith(review: value));
  });
}
}

/// @nodoc


class ReplyDeleted implements ReplyState {
  const ReplyDeleted({required this.review});
  

 final  SalonReview review;

/// Create a copy of ReplyState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReplyDeletedCopyWith<ReplyDeleted> get copyWith => _$ReplyDeletedCopyWithImpl<ReplyDeleted>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ReplyDeleted&&(identical(other.review, review) || other.review == review));
}


@override
int get hashCode {
    return Object.hash(runtimeType,review);
}

@override
String toString() {
    return 'ReplyState.deleted(review: $review)';
}


}

/// @nodoc
abstract mixin class $ReplyDeletedCopyWith<$Res> implements $ReplyStateCopyWith<$Res> {
  factory $ReplyDeletedCopyWith(ReplyDeleted value, $Res Function(ReplyDeleted) _then) = _$ReplyDeletedCopyWithImpl;
@useResult
$Res call({
 SalonReview review
});


$SalonReviewCopyWith<$Res> get review;

}
/// @nodoc
class _$ReplyDeletedCopyWithImpl<$Res>
    implements $ReplyDeletedCopyWith<$Res> {
  _$ReplyDeletedCopyWithImpl(this._self, this._then);

  final ReplyDeleted _self;
  final $Res Function(ReplyDeleted) _then;

/// Create a copy of ReplyState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? review = null,}) {
  return _then(ReplyDeleted(
review: null == review ? _self.review : review // ignore: cast_nullable_to_non_nullable
as SalonReview,
  ));
}

/// Create a copy of ReplyState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SalonReviewCopyWith<$Res> get review {
  
  return $SalonReviewCopyWith<$Res>(_self.review, (value) {
    return _then(_self.copyWith(review: value));
  });
}
}

// dart format on
