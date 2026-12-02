// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'review_draft.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ReviewDraft {

 String get appointmentId; String get requestId;/// From 1 to 5; 0 while no star is chosen.
 int get rating; Set<ReviewHighlight> get highlights; String get body;/// Up to 3, in the order they show.
 List<ReviewPhotoDraft> get photos;/// "Tenho autorização de quem aparece nestas fotos".
 bool get photosAuthorized;
/// Create a copy of ReviewDraft
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReviewDraftCopyWith<ReviewDraft> get copyWith => _$ReviewDraftCopyWithImpl<ReviewDraft>(this as ReviewDraft, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ReviewDraft;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReviewDraft&&(identical(other.appointmentId, _this.appointmentId) || other.appointmentId == _this.appointmentId)&&(identical(other.requestId, _this.requestId) || other.requestId == _this.requestId)&&(identical(other.rating, _this.rating) || other.rating == _this.rating)&&const DeepCollectionEquality().equals(other.highlights, _this.highlights)&&(identical(other.body, _this.body) || other.body == _this.body)&&const DeepCollectionEquality().equals(other.photos, _this.photos)&&(identical(other.photosAuthorized, _this.photosAuthorized) || other.photosAuthorized == _this.photosAuthorized));
}


@override
int get hashCode {
  final _this = this as ReviewDraft;
  return Object.hash(runtimeType,_this.appointmentId,_this.requestId,_this.rating,const DeepCollectionEquality().hash(_this.highlights),_this.body,const DeepCollectionEquality().hash(_this.photos),_this.photosAuthorized);
}

@override
String toString() {
  final _this = this as ReviewDraft;
  return 'ReviewDraft(appointmentId: ${_this.appointmentId}, requestId: ${_this.requestId}, rating: ${_this.rating}, highlights: ${_this.highlights}, body: ${_this.body}, photos: ${_this.photos}, photosAuthorized: ${_this.photosAuthorized})';
}


}

/// @nodoc
abstract mixin class $ReviewDraftCopyWith<$Res>  {
  factory $ReviewDraftCopyWith(ReviewDraft value, $Res Function(ReviewDraft) _then) = _$ReviewDraftCopyWithImpl;
@useResult
$Res call({
 String appointmentId, String requestId, int rating, Set<ReviewHighlight> highlights, String body, List<ReviewPhotoDraft> photos, bool photosAuthorized
});




}
/// @nodoc
class _$ReviewDraftCopyWithImpl<$Res>
    implements $ReviewDraftCopyWith<$Res> {
  _$ReviewDraftCopyWithImpl(this._self, this._then);

  final ReviewDraft _self;
  final $Res Function(ReviewDraft) _then;

/// Create a copy of ReviewDraft
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? appointmentId = null,Object? requestId = null,Object? rating = null,Object? highlights = null,Object? body = null,Object? photos = null,Object? photosAuthorized = null,}) {
  return _then(ReviewDraft(
appointmentId: null == appointmentId ? _self.appointmentId : appointmentId // ignore: cast_nullable_to_non_nullable
as String,requestId: null == requestId ? _self.requestId : requestId // ignore: cast_nullable_to_non_nullable
as String,rating: null == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as int,highlights: null == highlights ? _self.highlights : highlights // ignore: cast_nullable_to_non_nullable
as Set<ReviewHighlight>,body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String,photos: null == photos ? _self.photos : photos // ignore: cast_nullable_to_non_nullable
as List<ReviewPhotoDraft>,photosAuthorized: null == photosAuthorized ? _self.photosAuthorized : photosAuthorized // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [ReviewDraft].
extension ReviewDraftPatterns on ReviewDraft {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ReviewDraft value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReviewDraft() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ReviewDraft value)  $default,){
final _that = this;
switch (_that) {
case _ReviewDraft():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ReviewDraft value)?  $default,){
final _that = this;
switch (_that) {
case _ReviewDraft() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String appointmentId,  String requestId,  int rating,  Set<ReviewHighlight> highlights,  String body,  List<ReviewPhotoDraft> photos,  bool photosAuthorized)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ReviewDraft() when $default != null:
return $default(_that.appointmentId,_that.requestId,_that.rating,_that.highlights,_that.body,_that.photos,_that.photosAuthorized);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String appointmentId,  String requestId,  int rating,  Set<ReviewHighlight> highlights,  String body,  List<ReviewPhotoDraft> photos,  bool photosAuthorized)  $default,) {final _that = this;
switch (_that) {
case _ReviewDraft():
return $default(_that.appointmentId,_that.requestId,_that.rating,_that.highlights,_that.body,_that.photos,_that.photosAuthorized);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String appointmentId,  String requestId,  int rating,  Set<ReviewHighlight> highlights,  String body,  List<ReviewPhotoDraft> photos,  bool photosAuthorized)?  $default,) {final _that = this;
switch (_that) {
case _ReviewDraft() when $default != null:
return $default(_that.appointmentId,_that.requestId,_that.rating,_that.highlights,_that.body,_that.photos,_that.photosAuthorized);case _:
  return null;

}
}

}

/// @nodoc


class _ReviewDraft extends ReviewDraft {
  const _ReviewDraft({required this.appointmentId, required this.requestId, this.rating = 0,  Set<ReviewHighlight> highlights = const <ReviewHighlight>{}, this.body = '',  List<ReviewPhotoDraft> photos = const <ReviewPhotoDraft>[], this.photosAuthorized = false}): _highlights = highlights,_photos = photos,super._();
  

@override final  String appointmentId;
@override final  String requestId;
/// From 1 to 5; 0 while no star is chosen.
@override@JsonKey() final  int rating;
 final  Set<ReviewHighlight> _highlights;
@override@JsonKey() Set<ReviewHighlight> get highlights {
  if (_highlights is EqualUnmodifiableSetView) return _highlights;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_highlights);
}

@override@JsonKey() final  String body;
/// Up to 3, in the order they show.
 final  List<ReviewPhotoDraft> _photos;
/// Up to 3, in the order they show.
@override@JsonKey() List<ReviewPhotoDraft> get photos {
  if (_photos is EqualUnmodifiableListView) return _photos;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_photos);
}

/// "Tenho autorização de quem aparece nestas fotos".
@override@JsonKey() final  bool photosAuthorized;

/// Create a copy of ReviewDraft
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReviewDraftCopyWith<_ReviewDraft> get copyWith => __$ReviewDraftCopyWithImpl<_ReviewDraft>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReviewDraft&&(identical(other.appointmentId, appointmentId) || other.appointmentId == appointmentId)&&(identical(other.requestId, requestId) || other.requestId == requestId)&&(identical(other.rating, rating) || other.rating == rating)&&const DeepCollectionEquality().equals(other.highlights, _highlights)&&(identical(other.body, body) || other.body == body)&&const DeepCollectionEquality().equals(other.photos, _photos)&&(identical(other.photosAuthorized, photosAuthorized) || other.photosAuthorized == photosAuthorized));
}


@override
int get hashCode {
    return Object.hash(runtimeType,appointmentId,requestId,rating,const DeepCollectionEquality().hash(_highlights),body,const DeepCollectionEquality().hash(_photos),photosAuthorized);
}

@override
String toString() {
    return 'ReviewDraft(appointmentId: $appointmentId, requestId: $requestId, rating: $rating, highlights: $highlights, body: $body, photos: $photos, photosAuthorized: $photosAuthorized)';
}


}

/// @nodoc
abstract mixin class _$ReviewDraftCopyWith<$Res> implements $ReviewDraftCopyWith<$Res> {
  factory _$ReviewDraftCopyWith(_ReviewDraft value, $Res Function(_ReviewDraft) _then) = __$ReviewDraftCopyWithImpl;
@override @useResult
$Res call({
 String appointmentId, String requestId, int rating, Set<ReviewHighlight> highlights, String body, List<ReviewPhotoDraft> photos, bool photosAuthorized
});




}
/// @nodoc
class __$ReviewDraftCopyWithImpl<$Res>
    implements _$ReviewDraftCopyWith<$Res> {
  __$ReviewDraftCopyWithImpl(this._self, this._then);

  final _ReviewDraft _self;
  final $Res Function(_ReviewDraft) _then;

/// Create a copy of ReviewDraft
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? appointmentId = null,Object? requestId = null,Object? rating = null,Object? highlights = null,Object? body = null,Object? photos = null,Object? photosAuthorized = null,}) {
  return _then(_ReviewDraft(
appointmentId: null == appointmentId ? _self.appointmentId : appointmentId // ignore: cast_nullable_to_non_nullable
as String,requestId: null == requestId ? _self.requestId : requestId // ignore: cast_nullable_to_non_nullable
as String,rating: null == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as int,highlights: null == highlights ? _self._highlights : highlights // ignore: cast_nullable_to_non_nullable
as Set<ReviewHighlight>,body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String,photos: null == photos ? _self._photos : photos // ignore: cast_nullable_to_non_nullable
as List<ReviewPhotoDraft>,photosAuthorized: null == photosAuthorized ? _self.photosAuthorized : photosAuthorized // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
