// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'my_review.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$MyReview {

 String get id; String get appointmentId; MyReviewStatus get status;/// From 1 to 5. The rating is of the place, never of a professional.
 int get rating;/// "Lívia S.": the name the place and the other clients see.
 String get authorName;/// When it was published, in the time zone of the place.
 ZonedDateTime get publishedAt; List<ReviewHighlight> get highlights; List<String> get serviceNames; List<ReviewPhoto> get photos; String? get body;/// The older review of hers at the same place that this one replaced.
 String? get replacedReviewId;/// Why Horélia took it down, when it did.
 String? get takenDownReason;/// When the review that replaced this one was published.
 ZonedDateTime? get replacedByPublishedAt; ReviewReply? get reply;/// The rating allows asking for a review in the store (4 or 5); the
/// database still decides whether it is time (FR-037).
 bool get storePromptEligible;
/// Create a copy of MyReview
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MyReviewCopyWith<MyReview> get copyWith => _$MyReviewCopyWithImpl<MyReview>(this as MyReview, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as MyReview;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MyReview&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.appointmentId, _this.appointmentId) || other.appointmentId == _this.appointmentId)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.rating, _this.rating) || other.rating == _this.rating)&&(identical(other.authorName, _this.authorName) || other.authorName == _this.authorName)&&(identical(other.publishedAt, _this.publishedAt) || other.publishedAt == _this.publishedAt)&&const DeepCollectionEquality().equals(other.highlights, _this.highlights)&&const DeepCollectionEquality().equals(other.serviceNames, _this.serviceNames)&&const DeepCollectionEquality().equals(other.photos, _this.photos)&&(identical(other.body, _this.body) || other.body == _this.body)&&(identical(other.replacedReviewId, _this.replacedReviewId) || other.replacedReviewId == _this.replacedReviewId)&&(identical(other.takenDownReason, _this.takenDownReason) || other.takenDownReason == _this.takenDownReason)&&(identical(other.replacedByPublishedAt, _this.replacedByPublishedAt) || other.replacedByPublishedAt == _this.replacedByPublishedAt)&&(identical(other.reply, _this.reply) || other.reply == _this.reply)&&(identical(other.storePromptEligible, _this.storePromptEligible) || other.storePromptEligible == _this.storePromptEligible));
}


@override
int get hashCode {
  final _this = this as MyReview;
  return Object.hash(runtimeType,_this.id,_this.appointmentId,_this.status,_this.rating,_this.authorName,_this.publishedAt,const DeepCollectionEquality().hash(_this.highlights),const DeepCollectionEquality().hash(_this.serviceNames),const DeepCollectionEquality().hash(_this.photos),_this.body,_this.replacedReviewId,_this.takenDownReason,_this.replacedByPublishedAt,_this.reply,_this.storePromptEligible);
}

@override
String toString() {
  final _this = this as MyReview;
  return 'MyReview(id: ${_this.id}, appointmentId: ${_this.appointmentId}, status: ${_this.status}, rating: ${_this.rating}, authorName: ${_this.authorName}, publishedAt: ${_this.publishedAt}, highlights: ${_this.highlights}, serviceNames: ${_this.serviceNames}, photos: ${_this.photos}, body: ${_this.body}, replacedReviewId: ${_this.replacedReviewId}, takenDownReason: ${_this.takenDownReason}, replacedByPublishedAt: ${_this.replacedByPublishedAt}, reply: ${_this.reply}, storePromptEligible: ${_this.storePromptEligible})';
}


}

/// @nodoc
abstract mixin class $MyReviewCopyWith<$Res>  {
  factory $MyReviewCopyWith(MyReview value, $Res Function(MyReview) _then) = _$MyReviewCopyWithImpl;
@useResult
$Res call({
 String id, String appointmentId, MyReviewStatus status, int rating, String authorName, ZonedDateTime publishedAt, List<ReviewHighlight> highlights, List<String> serviceNames, List<ReviewPhoto> photos, String? body, String? replacedReviewId, String? takenDownReason, ZonedDateTime? replacedByPublishedAt, ReviewReply? reply, bool storePromptEligible
});


$ReviewReplyCopyWith<$Res>? get reply;

}
/// @nodoc
class _$MyReviewCopyWithImpl<$Res>
    implements $MyReviewCopyWith<$Res> {
  _$MyReviewCopyWithImpl(this._self, this._then);

  final MyReview _self;
  final $Res Function(MyReview) _then;

/// Create a copy of MyReview
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? appointmentId = null,Object? status = null,Object? rating = null,Object? authorName = null,Object? publishedAt = null,Object? highlights = null,Object? serviceNames = null,Object? photos = null,Object? body = freezed,Object? replacedReviewId = freezed,Object? takenDownReason = freezed,Object? replacedByPublishedAt = freezed,Object? reply = freezed,Object? storePromptEligible = null,}) {
  return _then(MyReview(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,appointmentId: null == appointmentId ? _self.appointmentId : appointmentId // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as MyReviewStatus,rating: null == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as int,authorName: null == authorName ? _self.authorName : authorName // ignore: cast_nullable_to_non_nullable
as String,publishedAt: null == publishedAt ? _self.publishedAt : publishedAt // ignore: cast_nullable_to_non_nullable
as ZonedDateTime,highlights: null == highlights ? _self.highlights : highlights // ignore: cast_nullable_to_non_nullable
as List<ReviewHighlight>,serviceNames: null == serviceNames ? _self.serviceNames : serviceNames // ignore: cast_nullable_to_non_nullable
as List<String>,photos: null == photos ? _self.photos : photos // ignore: cast_nullable_to_non_nullable
as List<ReviewPhoto>,body: freezed == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String?,replacedReviewId: freezed == replacedReviewId ? _self.replacedReviewId : replacedReviewId // ignore: cast_nullable_to_non_nullable
as String?,takenDownReason: freezed == takenDownReason ? _self.takenDownReason : takenDownReason // ignore: cast_nullable_to_non_nullable
as String?,replacedByPublishedAt: freezed == replacedByPublishedAt ? _self.replacedByPublishedAt : replacedByPublishedAt // ignore: cast_nullable_to_non_nullable
as ZonedDateTime?,reply: freezed == reply ? _self.reply : reply // ignore: cast_nullable_to_non_nullable
as ReviewReply?,storePromptEligible: null == storePromptEligible ? _self.storePromptEligible : storePromptEligible // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of MyReview
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ReviewReplyCopyWith<$Res>? get reply {
    if (_self.reply == null) {
    return null;
  }

  return $ReviewReplyCopyWith<$Res>(_self.reply!, (value) {
    return _then(_self.copyWith(reply: value));
  });
}
}


/// Adds pattern-matching-related methods to [MyReview].
extension MyReviewPatterns on MyReview {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MyReview value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MyReview() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MyReview value)  $default,){
final _that = this;
switch (_that) {
case _MyReview():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MyReview value)?  $default,){
final _that = this;
switch (_that) {
case _MyReview() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String appointmentId,  MyReviewStatus status,  int rating,  String authorName,  ZonedDateTime publishedAt,  List<ReviewHighlight> highlights,  List<String> serviceNames,  List<ReviewPhoto> photos,  String? body,  String? replacedReviewId,  String? takenDownReason,  ZonedDateTime? replacedByPublishedAt,  ReviewReply? reply,  bool storePromptEligible)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MyReview() when $default != null:
return $default(_that.id,_that.appointmentId,_that.status,_that.rating,_that.authorName,_that.publishedAt,_that.highlights,_that.serviceNames,_that.photos,_that.body,_that.replacedReviewId,_that.takenDownReason,_that.replacedByPublishedAt,_that.reply,_that.storePromptEligible);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String appointmentId,  MyReviewStatus status,  int rating,  String authorName,  ZonedDateTime publishedAt,  List<ReviewHighlight> highlights,  List<String> serviceNames,  List<ReviewPhoto> photos,  String? body,  String? replacedReviewId,  String? takenDownReason,  ZonedDateTime? replacedByPublishedAt,  ReviewReply? reply,  bool storePromptEligible)  $default,) {final _that = this;
switch (_that) {
case _MyReview():
return $default(_that.id,_that.appointmentId,_that.status,_that.rating,_that.authorName,_that.publishedAt,_that.highlights,_that.serviceNames,_that.photos,_that.body,_that.replacedReviewId,_that.takenDownReason,_that.replacedByPublishedAt,_that.reply,_that.storePromptEligible);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String appointmentId,  MyReviewStatus status,  int rating,  String authorName,  ZonedDateTime publishedAt,  List<ReviewHighlight> highlights,  List<String> serviceNames,  List<ReviewPhoto> photos,  String? body,  String? replacedReviewId,  String? takenDownReason,  ZonedDateTime? replacedByPublishedAt,  ReviewReply? reply,  bool storePromptEligible)?  $default,) {final _that = this;
switch (_that) {
case _MyReview() when $default != null:
return $default(_that.id,_that.appointmentId,_that.status,_that.rating,_that.authorName,_that.publishedAt,_that.highlights,_that.serviceNames,_that.photos,_that.body,_that.replacedReviewId,_that.takenDownReason,_that.replacedByPublishedAt,_that.reply,_that.storePromptEligible);case _:
  return null;

}
}

}

/// @nodoc


class _MyReview extends MyReview {
  const _MyReview({required this.id, required this.appointmentId, required this.status, required this.rating, required this.authorName, required this.publishedAt,  List<ReviewHighlight> highlights = const <ReviewHighlight>[],  List<String> serviceNames = const <String>[],  List<ReviewPhoto> photos = const <ReviewPhoto>[], this.body, this.replacedReviewId, this.takenDownReason, this.replacedByPublishedAt, this.reply, this.storePromptEligible = false}): _highlights = highlights,_serviceNames = serviceNames,_photos = photos,super._();
  

@override final  String id;
@override final  String appointmentId;
@override final  MyReviewStatus status;
/// From 1 to 5. The rating is of the place, never of a professional.
@override final  int rating;
/// "Lívia S.": the name the place and the other clients see.
@override final  String authorName;
/// When it was published, in the time zone of the place.
@override final  ZonedDateTime publishedAt;
 final  List<ReviewHighlight> _highlights;
@override@JsonKey() List<ReviewHighlight> get highlights {
  if (_highlights is EqualUnmodifiableListView) return _highlights;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_highlights);
}

 final  List<String> _serviceNames;
@override@JsonKey() List<String> get serviceNames {
  if (_serviceNames is EqualUnmodifiableListView) return _serviceNames;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_serviceNames);
}

 final  List<ReviewPhoto> _photos;
@override@JsonKey() List<ReviewPhoto> get photos {
  if (_photos is EqualUnmodifiableListView) return _photos;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_photos);
}

@override final  String? body;
/// The older review of hers at the same place that this one replaced.
@override final  String? replacedReviewId;
/// Why Horélia took it down, when it did.
@override final  String? takenDownReason;
/// When the review that replaced this one was published.
@override final  ZonedDateTime? replacedByPublishedAt;
@override final  ReviewReply? reply;
/// The rating allows asking for a review in the store (4 or 5); the
/// database still decides whether it is time (FR-037).
@override@JsonKey() final  bool storePromptEligible;

/// Create a copy of MyReview
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MyReviewCopyWith<_MyReview> get copyWith => __$MyReviewCopyWithImpl<_MyReview>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MyReview&&(identical(other.id, id) || other.id == id)&&(identical(other.appointmentId, appointmentId) || other.appointmentId == appointmentId)&&(identical(other.status, status) || other.status == status)&&(identical(other.rating, rating) || other.rating == rating)&&(identical(other.authorName, authorName) || other.authorName == authorName)&&(identical(other.publishedAt, publishedAt) || other.publishedAt == publishedAt)&&const DeepCollectionEquality().equals(other.highlights, _highlights)&&const DeepCollectionEquality().equals(other.serviceNames, _serviceNames)&&const DeepCollectionEquality().equals(other.photos, _photos)&&(identical(other.body, body) || other.body == body)&&(identical(other.replacedReviewId, replacedReviewId) || other.replacedReviewId == replacedReviewId)&&(identical(other.takenDownReason, takenDownReason) || other.takenDownReason == takenDownReason)&&(identical(other.replacedByPublishedAt, replacedByPublishedAt) || other.replacedByPublishedAt == replacedByPublishedAt)&&(identical(other.reply, reply) || other.reply == reply)&&(identical(other.storePromptEligible, storePromptEligible) || other.storePromptEligible == storePromptEligible));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,appointmentId,status,rating,authorName,publishedAt,const DeepCollectionEquality().hash(_highlights),const DeepCollectionEquality().hash(_serviceNames),const DeepCollectionEquality().hash(_photos),body,replacedReviewId,takenDownReason,replacedByPublishedAt,reply,storePromptEligible);
}

@override
String toString() {
    return 'MyReview(id: $id, appointmentId: $appointmentId, status: $status, rating: $rating, authorName: $authorName, publishedAt: $publishedAt, highlights: $highlights, serviceNames: $serviceNames, photos: $photos, body: $body, replacedReviewId: $replacedReviewId, takenDownReason: $takenDownReason, replacedByPublishedAt: $replacedByPublishedAt, reply: $reply, storePromptEligible: $storePromptEligible)';
}


}

/// @nodoc
abstract mixin class _$MyReviewCopyWith<$Res> implements $MyReviewCopyWith<$Res> {
  factory _$MyReviewCopyWith(_MyReview value, $Res Function(_MyReview) _then) = __$MyReviewCopyWithImpl;
@override @useResult
$Res call({
 String id, String appointmentId, MyReviewStatus status, int rating, String authorName, ZonedDateTime publishedAt, List<ReviewHighlight> highlights, List<String> serviceNames, List<ReviewPhoto> photos, String? body, String? replacedReviewId, String? takenDownReason, ZonedDateTime? replacedByPublishedAt, ReviewReply? reply, bool storePromptEligible
});


@override $ReviewReplyCopyWith<$Res>? get reply;

}
/// @nodoc
class __$MyReviewCopyWithImpl<$Res>
    implements _$MyReviewCopyWith<$Res> {
  __$MyReviewCopyWithImpl(this._self, this._then);

  final _MyReview _self;
  final $Res Function(_MyReview) _then;

/// Create a copy of MyReview
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? appointmentId = null,Object? status = null,Object? rating = null,Object? authorName = null,Object? publishedAt = null,Object? highlights = null,Object? serviceNames = null,Object? photos = null,Object? body = freezed,Object? replacedReviewId = freezed,Object? takenDownReason = freezed,Object? replacedByPublishedAt = freezed,Object? reply = freezed,Object? storePromptEligible = null,}) {
  return _then(_MyReview(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,appointmentId: null == appointmentId ? _self.appointmentId : appointmentId // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as MyReviewStatus,rating: null == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as int,authorName: null == authorName ? _self.authorName : authorName // ignore: cast_nullable_to_non_nullable
as String,publishedAt: null == publishedAt ? _self.publishedAt : publishedAt // ignore: cast_nullable_to_non_nullable
as ZonedDateTime,highlights: null == highlights ? _self._highlights : highlights // ignore: cast_nullable_to_non_nullable
as List<ReviewHighlight>,serviceNames: null == serviceNames ? _self._serviceNames : serviceNames // ignore: cast_nullable_to_non_nullable
as List<String>,photos: null == photos ? _self._photos : photos // ignore: cast_nullable_to_non_nullable
as List<ReviewPhoto>,body: freezed == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String?,replacedReviewId: freezed == replacedReviewId ? _self.replacedReviewId : replacedReviewId // ignore: cast_nullable_to_non_nullable
as String?,takenDownReason: freezed == takenDownReason ? _self.takenDownReason : takenDownReason // ignore: cast_nullable_to_non_nullable
as String?,replacedByPublishedAt: freezed == replacedByPublishedAt ? _self.replacedByPublishedAt : replacedByPublishedAt // ignore: cast_nullable_to_non_nullable
as ZonedDateTime?,reply: freezed == reply ? _self.reply : reply // ignore: cast_nullable_to_non_nullable
as ReviewReply?,storePromptEligible: null == storePromptEligible ? _self.storePromptEligible : storePromptEligible // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of MyReview
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ReviewReplyCopyWith<$Res>? get reply {
    if (_self.reply == null) {
    return null;
  }

  return $ReviewReplyCopyWith<$Res>(_self.reply!, (value) {
    return _then(_self.copyWith(reply: value));
  });
}
}

/// @nodoc
mixin _$MyReviewSummary {

 String get id; MyReviewStatus get status; int get rating;/// In the time zone of the place.
 ZonedDateTime get publishedAt;/// Only while taken down.
 String? get takenDownReason;/// When the review that replaced this one was published.
 ZonedDateTime? get replacedByPublishedAt;
/// Create a copy of MyReviewSummary
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MyReviewSummaryCopyWith<MyReviewSummary> get copyWith => _$MyReviewSummaryCopyWithImpl<MyReviewSummary>(this as MyReviewSummary, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as MyReviewSummary;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MyReviewSummary&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.rating, _this.rating) || other.rating == _this.rating)&&(identical(other.publishedAt, _this.publishedAt) || other.publishedAt == _this.publishedAt)&&(identical(other.takenDownReason, _this.takenDownReason) || other.takenDownReason == _this.takenDownReason)&&(identical(other.replacedByPublishedAt, _this.replacedByPublishedAt) || other.replacedByPublishedAt == _this.replacedByPublishedAt));
}


@override
int get hashCode {
  final _this = this as MyReviewSummary;
  return Object.hash(runtimeType,_this.id,_this.status,_this.rating,_this.publishedAt,_this.takenDownReason,_this.replacedByPublishedAt);
}

@override
String toString() {
  final _this = this as MyReviewSummary;
  return 'MyReviewSummary(id: ${_this.id}, status: ${_this.status}, rating: ${_this.rating}, publishedAt: ${_this.publishedAt}, takenDownReason: ${_this.takenDownReason}, replacedByPublishedAt: ${_this.replacedByPublishedAt})';
}


}

/// @nodoc
abstract mixin class $MyReviewSummaryCopyWith<$Res>  {
  factory $MyReviewSummaryCopyWith(MyReviewSummary value, $Res Function(MyReviewSummary) _then) = _$MyReviewSummaryCopyWithImpl;
@useResult
$Res call({
 String id, MyReviewStatus status, int rating, ZonedDateTime publishedAt, String? takenDownReason, ZonedDateTime? replacedByPublishedAt
});




}
/// @nodoc
class _$MyReviewSummaryCopyWithImpl<$Res>
    implements $MyReviewSummaryCopyWith<$Res> {
  _$MyReviewSummaryCopyWithImpl(this._self, this._then);

  final MyReviewSummary _self;
  final $Res Function(MyReviewSummary) _then;

/// Create a copy of MyReviewSummary
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? status = null,Object? rating = null,Object? publishedAt = null,Object? takenDownReason = freezed,Object? replacedByPublishedAt = freezed,}) {
  return _then(MyReviewSummary(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as MyReviewStatus,rating: null == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as int,publishedAt: null == publishedAt ? _self.publishedAt : publishedAt // ignore: cast_nullable_to_non_nullable
as ZonedDateTime,takenDownReason: freezed == takenDownReason ? _self.takenDownReason : takenDownReason // ignore: cast_nullable_to_non_nullable
as String?,replacedByPublishedAt: freezed == replacedByPublishedAt ? _self.replacedByPublishedAt : replacedByPublishedAt // ignore: cast_nullable_to_non_nullable
as ZonedDateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [MyReviewSummary].
extension MyReviewSummaryPatterns on MyReviewSummary {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MyReviewSummary value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MyReviewSummary() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MyReviewSummary value)  $default,){
final _that = this;
switch (_that) {
case _MyReviewSummary():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MyReviewSummary value)?  $default,){
final _that = this;
switch (_that) {
case _MyReviewSummary() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  MyReviewStatus status,  int rating,  ZonedDateTime publishedAt,  String? takenDownReason,  ZonedDateTime? replacedByPublishedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MyReviewSummary() when $default != null:
return $default(_that.id,_that.status,_that.rating,_that.publishedAt,_that.takenDownReason,_that.replacedByPublishedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  MyReviewStatus status,  int rating,  ZonedDateTime publishedAt,  String? takenDownReason,  ZonedDateTime? replacedByPublishedAt)  $default,) {final _that = this;
switch (_that) {
case _MyReviewSummary():
return $default(_that.id,_that.status,_that.rating,_that.publishedAt,_that.takenDownReason,_that.replacedByPublishedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  MyReviewStatus status,  int rating,  ZonedDateTime publishedAt,  String? takenDownReason,  ZonedDateTime? replacedByPublishedAt)?  $default,) {final _that = this;
switch (_that) {
case _MyReviewSummary() when $default != null:
return $default(_that.id,_that.status,_that.rating,_that.publishedAt,_that.takenDownReason,_that.replacedByPublishedAt);case _:
  return null;

}
}

}

/// @nodoc


class _MyReviewSummary implements MyReviewSummary {
  const _MyReviewSummary({required this.id, required this.status, required this.rating, required this.publishedAt, this.takenDownReason, this.replacedByPublishedAt});
  

@override final  String id;
@override final  MyReviewStatus status;
@override final  int rating;
/// In the time zone of the place.
@override final  ZonedDateTime publishedAt;
/// Only while taken down.
@override final  String? takenDownReason;
/// When the review that replaced this one was published.
@override final  ZonedDateTime? replacedByPublishedAt;

/// Create a copy of MyReviewSummary
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MyReviewSummaryCopyWith<_MyReviewSummary> get copyWith => __$MyReviewSummaryCopyWithImpl<_MyReviewSummary>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MyReviewSummary&&(identical(other.id, id) || other.id == id)&&(identical(other.status, status) || other.status == status)&&(identical(other.rating, rating) || other.rating == rating)&&(identical(other.publishedAt, publishedAt) || other.publishedAt == publishedAt)&&(identical(other.takenDownReason, takenDownReason) || other.takenDownReason == takenDownReason)&&(identical(other.replacedByPublishedAt, replacedByPublishedAt) || other.replacedByPublishedAt == replacedByPublishedAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,status,rating,publishedAt,takenDownReason,replacedByPublishedAt);
}

@override
String toString() {
    return 'MyReviewSummary(id: $id, status: $status, rating: $rating, publishedAt: $publishedAt, takenDownReason: $takenDownReason, replacedByPublishedAt: $replacedByPublishedAt)';
}


}

/// @nodoc
abstract mixin class _$MyReviewSummaryCopyWith<$Res> implements $MyReviewSummaryCopyWith<$Res> {
  factory _$MyReviewSummaryCopyWith(_MyReviewSummary value, $Res Function(_MyReviewSummary) _then) = __$MyReviewSummaryCopyWithImpl;
@override @useResult
$Res call({
 String id, MyReviewStatus status, int rating, ZonedDateTime publishedAt, String? takenDownReason, ZonedDateTime? replacedByPublishedAt
});




}
/// @nodoc
class __$MyReviewSummaryCopyWithImpl<$Res>
    implements _$MyReviewSummaryCopyWith<$Res> {
  __$MyReviewSummaryCopyWithImpl(this._self, this._then);

  final _MyReviewSummary _self;
  final $Res Function(_MyReviewSummary) _then;

/// Create a copy of MyReviewSummary
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? status = null,Object? rating = null,Object? publishedAt = null,Object? takenDownReason = freezed,Object? replacedByPublishedAt = freezed,}) {
  return _then(_MyReviewSummary(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as MyReviewStatus,rating: null == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as int,publishedAt: null == publishedAt ? _self.publishedAt : publishedAt // ignore: cast_nullable_to_non_nullable
as ZonedDateTime,takenDownReason: freezed == takenDownReason ? _self.takenDownReason : takenDownReason // ignore: cast_nullable_to_non_nullable
as String?,replacedByPublishedAt: freezed == replacedByPublishedAt ? _self.replacedByPublishedAt : replacedByPublishedAt // ignore: cast_nullable_to_non_nullable
as ZonedDateTime?,
  ));
}


}

// dart format on
