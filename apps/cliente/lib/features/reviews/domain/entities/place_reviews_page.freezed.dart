// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'place_reviews_page.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PublicReview {

 String get id;/// "Juliana M.".
 String get authorName;/// In the time zone of the place.
 ZonedDateTime get publishedAt;/// From 1 to 5.
 int get rating;/// "JM"; drawn from the name when the answer does not bring them.
 String? get initials; List<String> get serviceNames; List<ReviewHighlight> get highlights; List<ReviewPhoto> get photos; String? get body; ReviewReply? get reply;
/// Create a copy of PublicReview
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PublicReviewCopyWith<PublicReview> get copyWith => _$PublicReviewCopyWithImpl<PublicReview>(this as PublicReview, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PublicReview;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PublicReview&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.authorName, _this.authorName) || other.authorName == _this.authorName)&&(identical(other.publishedAt, _this.publishedAt) || other.publishedAt == _this.publishedAt)&&(identical(other.rating, _this.rating) || other.rating == _this.rating)&&(identical(other.initials, _this.initials) || other.initials == _this.initials)&&const DeepCollectionEquality().equals(other.serviceNames, _this.serviceNames)&&const DeepCollectionEquality().equals(other.highlights, _this.highlights)&&const DeepCollectionEquality().equals(other.photos, _this.photos)&&(identical(other.body, _this.body) || other.body == _this.body)&&(identical(other.reply, _this.reply) || other.reply == _this.reply));
}


@override
int get hashCode {
  final _this = this as PublicReview;
  return Object.hash(runtimeType,_this.id,_this.authorName,_this.publishedAt,_this.rating,_this.initials,const DeepCollectionEquality().hash(_this.serviceNames),const DeepCollectionEquality().hash(_this.highlights),const DeepCollectionEquality().hash(_this.photos),_this.body,_this.reply);
}

@override
String toString() {
  final _this = this as PublicReview;
  return 'PublicReview(id: ${_this.id}, authorName: ${_this.authorName}, publishedAt: ${_this.publishedAt}, rating: ${_this.rating}, initials: ${_this.initials}, serviceNames: ${_this.serviceNames}, highlights: ${_this.highlights}, photos: ${_this.photos}, body: ${_this.body}, reply: ${_this.reply})';
}


}

/// @nodoc
abstract mixin class $PublicReviewCopyWith<$Res>  {
  factory $PublicReviewCopyWith(PublicReview value, $Res Function(PublicReview) _then) = _$PublicReviewCopyWithImpl;
@useResult
$Res call({
 String id, String authorName, ZonedDateTime publishedAt, int rating, String? initials, List<String> serviceNames, List<ReviewHighlight> highlights, List<ReviewPhoto> photos, String? body, ReviewReply? reply
});


$ReviewReplyCopyWith<$Res>? get reply;

}
/// @nodoc
class _$PublicReviewCopyWithImpl<$Res>
    implements $PublicReviewCopyWith<$Res> {
  _$PublicReviewCopyWithImpl(this._self, this._then);

  final PublicReview _self;
  final $Res Function(PublicReview) _then;

/// Create a copy of PublicReview
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? authorName = null,Object? publishedAt = null,Object? rating = null,Object? initials = freezed,Object? serviceNames = null,Object? highlights = null,Object? photos = null,Object? body = freezed,Object? reply = freezed,}) {
  return _then(PublicReview(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,authorName: null == authorName ? _self.authorName : authorName // ignore: cast_nullable_to_non_nullable
as String,publishedAt: null == publishedAt ? _self.publishedAt : publishedAt // ignore: cast_nullable_to_non_nullable
as ZonedDateTime,rating: null == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as int,initials: freezed == initials ? _self.initials : initials // ignore: cast_nullable_to_non_nullable
as String?,serviceNames: null == serviceNames ? _self.serviceNames : serviceNames // ignore: cast_nullable_to_non_nullable
as List<String>,highlights: null == highlights ? _self.highlights : highlights // ignore: cast_nullable_to_non_nullable
as List<ReviewHighlight>,photos: null == photos ? _self.photos : photos // ignore: cast_nullable_to_non_nullable
as List<ReviewPhoto>,body: freezed == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String?,reply: freezed == reply ? _self.reply : reply // ignore: cast_nullable_to_non_nullable
as ReviewReply?,
  ));
}
/// Create a copy of PublicReview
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


/// Adds pattern-matching-related methods to [PublicReview].
extension PublicReviewPatterns on PublicReview {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PublicReview value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PublicReview() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PublicReview value)  $default,){
final _that = this;
switch (_that) {
case _PublicReview():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PublicReview value)?  $default,){
final _that = this;
switch (_that) {
case _PublicReview() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String authorName,  ZonedDateTime publishedAt,  int rating,  String? initials,  List<String> serviceNames,  List<ReviewHighlight> highlights,  List<ReviewPhoto> photos,  String? body,  ReviewReply? reply)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PublicReview() when $default != null:
return $default(_that.id,_that.authorName,_that.publishedAt,_that.rating,_that.initials,_that.serviceNames,_that.highlights,_that.photos,_that.body,_that.reply);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String authorName,  ZonedDateTime publishedAt,  int rating,  String? initials,  List<String> serviceNames,  List<ReviewHighlight> highlights,  List<ReviewPhoto> photos,  String? body,  ReviewReply? reply)  $default,) {final _that = this;
switch (_that) {
case _PublicReview():
return $default(_that.id,_that.authorName,_that.publishedAt,_that.rating,_that.initials,_that.serviceNames,_that.highlights,_that.photos,_that.body,_that.reply);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String authorName,  ZonedDateTime publishedAt,  int rating,  String? initials,  List<String> serviceNames,  List<ReviewHighlight> highlights,  List<ReviewPhoto> photos,  String? body,  ReviewReply? reply)?  $default,) {final _that = this;
switch (_that) {
case _PublicReview() when $default != null:
return $default(_that.id,_that.authorName,_that.publishedAt,_that.rating,_that.initials,_that.serviceNames,_that.highlights,_that.photos,_that.body,_that.reply);case _:
  return null;

}
}

}

/// @nodoc


class _PublicReview extends PublicReview {
  const _PublicReview({required this.id, required this.authorName, required this.publishedAt, required this.rating, this.initials,  List<String> serviceNames = const <String>[],  List<ReviewHighlight> highlights = const <ReviewHighlight>[],  List<ReviewPhoto> photos = const <ReviewPhoto>[], this.body, this.reply}): _serviceNames = serviceNames,_highlights = highlights,_photos = photos,super._();
  

@override final  String id;
/// "Juliana M.".
@override final  String authorName;
/// In the time zone of the place.
@override final  ZonedDateTime publishedAt;
/// From 1 to 5.
@override final  int rating;
/// "JM"; drawn from the name when the answer does not bring them.
@override final  String? initials;
 final  List<String> _serviceNames;
@override@JsonKey() List<String> get serviceNames {
  if (_serviceNames is EqualUnmodifiableListView) return _serviceNames;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_serviceNames);
}

 final  List<ReviewHighlight> _highlights;
@override@JsonKey() List<ReviewHighlight> get highlights {
  if (_highlights is EqualUnmodifiableListView) return _highlights;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_highlights);
}

 final  List<ReviewPhoto> _photos;
@override@JsonKey() List<ReviewPhoto> get photos {
  if (_photos is EqualUnmodifiableListView) return _photos;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_photos);
}

@override final  String? body;
@override final  ReviewReply? reply;

/// Create a copy of PublicReview
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PublicReviewCopyWith<_PublicReview> get copyWith => __$PublicReviewCopyWithImpl<_PublicReview>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PublicReview&&(identical(other.id, id) || other.id == id)&&(identical(other.authorName, authorName) || other.authorName == authorName)&&(identical(other.publishedAt, publishedAt) || other.publishedAt == publishedAt)&&(identical(other.rating, rating) || other.rating == rating)&&(identical(other.initials, initials) || other.initials == initials)&&const DeepCollectionEquality().equals(other.serviceNames, _serviceNames)&&const DeepCollectionEquality().equals(other.highlights, _highlights)&&const DeepCollectionEquality().equals(other.photos, _photos)&&(identical(other.body, body) || other.body == body)&&(identical(other.reply, reply) || other.reply == reply));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,authorName,publishedAt,rating,initials,const DeepCollectionEquality().hash(_serviceNames),const DeepCollectionEquality().hash(_highlights),const DeepCollectionEquality().hash(_photos),body,reply);
}

@override
String toString() {
    return 'PublicReview(id: $id, authorName: $authorName, publishedAt: $publishedAt, rating: $rating, initials: $initials, serviceNames: $serviceNames, highlights: $highlights, photos: $photos, body: $body, reply: $reply)';
}


}

/// @nodoc
abstract mixin class _$PublicReviewCopyWith<$Res> implements $PublicReviewCopyWith<$Res> {
  factory _$PublicReviewCopyWith(_PublicReview value, $Res Function(_PublicReview) _then) = __$PublicReviewCopyWithImpl;
@override @useResult
$Res call({
 String id, String authorName, ZonedDateTime publishedAt, int rating, String? initials, List<String> serviceNames, List<ReviewHighlight> highlights, List<ReviewPhoto> photos, String? body, ReviewReply? reply
});


@override $ReviewReplyCopyWith<$Res>? get reply;

}
/// @nodoc
class __$PublicReviewCopyWithImpl<$Res>
    implements _$PublicReviewCopyWith<$Res> {
  __$PublicReviewCopyWithImpl(this._self, this._then);

  final _PublicReview _self;
  final $Res Function(_PublicReview) _then;

/// Create a copy of PublicReview
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? authorName = null,Object? publishedAt = null,Object? rating = null,Object? initials = freezed,Object? serviceNames = null,Object? highlights = null,Object? photos = null,Object? body = freezed,Object? reply = freezed,}) {
  return _then(_PublicReview(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,authorName: null == authorName ? _self.authorName : authorName // ignore: cast_nullable_to_non_nullable
as String,publishedAt: null == publishedAt ? _self.publishedAt : publishedAt // ignore: cast_nullable_to_non_nullable
as ZonedDateTime,rating: null == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as int,initials: freezed == initials ? _self.initials : initials // ignore: cast_nullable_to_non_nullable
as String?,serviceNames: null == serviceNames ? _self._serviceNames : serviceNames // ignore: cast_nullable_to_non_nullable
as List<String>,highlights: null == highlights ? _self._highlights : highlights // ignore: cast_nullable_to_non_nullable
as List<ReviewHighlight>,photos: null == photos ? _self._photos : photos // ignore: cast_nullable_to_non_nullable
as List<ReviewPhoto>,body: freezed == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String?,reply: freezed == reply ? _self.reply : reply // ignore: cast_nullable_to_non_nullable
as ReviewReply?,
  ));
}

/// Create a copy of PublicReview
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
mixin _$HighlightCount {

 ReviewHighlight get highlight; int get count;
/// Create a copy of HighlightCount
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HighlightCountCopyWith<HighlightCount> get copyWith => _$HighlightCountCopyWithImpl<HighlightCount>(this as HighlightCount, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as HighlightCount;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HighlightCount&&(identical(other.highlight, _this.highlight) || other.highlight == _this.highlight)&&(identical(other.count, _this.count) || other.count == _this.count));
}


@override
int get hashCode {
  final _this = this as HighlightCount;
  return Object.hash(runtimeType,_this.highlight,_this.count);
}

@override
String toString() {
  final _this = this as HighlightCount;
  return 'HighlightCount(highlight: ${_this.highlight}, count: ${_this.count})';
}


}

/// @nodoc
abstract mixin class $HighlightCountCopyWith<$Res>  {
  factory $HighlightCountCopyWith(HighlightCount value, $Res Function(HighlightCount) _then) = _$HighlightCountCopyWithImpl;
@useResult
$Res call({
 ReviewHighlight highlight, int count
});




}
/// @nodoc
class _$HighlightCountCopyWithImpl<$Res>
    implements $HighlightCountCopyWith<$Res> {
  _$HighlightCountCopyWithImpl(this._self, this._then);

  final HighlightCount _self;
  final $Res Function(HighlightCount) _then;

/// Create a copy of HighlightCount
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? highlight = null,Object? count = null,}) {
  return _then(HighlightCount(
highlight: null == highlight ? _self.highlight : highlight // ignore: cast_nullable_to_non_nullable
as ReviewHighlight,count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [HighlightCount].
extension HighlightCountPatterns on HighlightCount {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HighlightCount value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HighlightCount() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HighlightCount value)  $default,){
final _that = this;
switch (_that) {
case _HighlightCount():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HighlightCount value)?  $default,){
final _that = this;
switch (_that) {
case _HighlightCount() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ReviewHighlight highlight,  int count)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HighlightCount() when $default != null:
return $default(_that.highlight,_that.count);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ReviewHighlight highlight,  int count)  $default,) {final _that = this;
switch (_that) {
case _HighlightCount():
return $default(_that.highlight,_that.count);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ReviewHighlight highlight,  int count)?  $default,) {final _that = this;
switch (_that) {
case _HighlightCount() when $default != null:
return $default(_that.highlight,_that.count);case _:
  return null;

}
}

}

/// @nodoc


class _HighlightCount implements HighlightCount {
  const _HighlightCount({required this.highlight, required this.count});
  

@override final  ReviewHighlight highlight;
@override final  int count;

/// Create a copy of HighlightCount
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HighlightCountCopyWith<_HighlightCount> get copyWith => __$HighlightCountCopyWithImpl<_HighlightCount>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _HighlightCount&&(identical(other.highlight, highlight) || other.highlight == highlight)&&(identical(other.count, count) || other.count == count));
}


@override
int get hashCode {
    return Object.hash(runtimeType,highlight,count);
}

@override
String toString() {
    return 'HighlightCount(highlight: $highlight, count: $count)';
}


}

/// @nodoc
abstract mixin class _$HighlightCountCopyWith<$Res> implements $HighlightCountCopyWith<$Res> {
  factory _$HighlightCountCopyWith(_HighlightCount value, $Res Function(_HighlightCount) _then) = __$HighlightCountCopyWithImpl;
@override @useResult
$Res call({
 ReviewHighlight highlight, int count
});




}
/// @nodoc
class __$HighlightCountCopyWithImpl<$Res>
    implements _$HighlightCountCopyWith<$Res> {
  __$HighlightCountCopyWithImpl(this._self, this._then);

  final _HighlightCount _self;
  final $Res Function(_HighlightCount) _then;

/// Create a copy of HighlightCount
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? highlight = null,Object? count = null,}) {
  return _then(_HighlightCount(
highlight: null == highlight ? _self.highlight : highlight // ignore: cast_nullable_to_non_nullable
as ReviewHighlight,count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc
mixin _$RatingSummary {

/// From 1 to 5, with one decimal place.
 double get average; int get count;/// How many gave 5, 4, 3, 2 and 1 stars, in this order.
 List<int> get starCounts;/// "As clientes destacam", the most marked first.
 List<HighlightCount> get topHighlights;
/// Create a copy of RatingSummary
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RatingSummaryCopyWith<RatingSummary> get copyWith => _$RatingSummaryCopyWithImpl<RatingSummary>(this as RatingSummary, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RatingSummary;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RatingSummary&&(identical(other.average, _this.average) || other.average == _this.average)&&(identical(other.count, _this.count) || other.count == _this.count)&&const DeepCollectionEquality().equals(other.starCounts, _this.starCounts)&&const DeepCollectionEquality().equals(other.topHighlights, _this.topHighlights));
}


@override
int get hashCode {
  final _this = this as RatingSummary;
  return Object.hash(runtimeType,_this.average,_this.count,const DeepCollectionEquality().hash(_this.starCounts),const DeepCollectionEquality().hash(_this.topHighlights));
}

@override
String toString() {
  final _this = this as RatingSummary;
  return 'RatingSummary(average: ${_this.average}, count: ${_this.count}, starCounts: ${_this.starCounts}, topHighlights: ${_this.topHighlights})';
}


}

/// @nodoc
abstract mixin class $RatingSummaryCopyWith<$Res>  {
  factory $RatingSummaryCopyWith(RatingSummary value, $Res Function(RatingSummary) _then) = _$RatingSummaryCopyWithImpl;
@useResult
$Res call({
 double average, int count, List<int> starCounts, List<HighlightCount> topHighlights
});




}
/// @nodoc
class _$RatingSummaryCopyWithImpl<$Res>
    implements $RatingSummaryCopyWith<$Res> {
  _$RatingSummaryCopyWithImpl(this._self, this._then);

  final RatingSummary _self;
  final $Res Function(RatingSummary) _then;

/// Create a copy of RatingSummary
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? average = null,Object? count = null,Object? starCounts = null,Object? topHighlights = null,}) {
  return _then(RatingSummary(
average: null == average ? _self.average : average // ignore: cast_nullable_to_non_nullable
as double,count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,starCounts: null == starCounts ? _self.starCounts : starCounts // ignore: cast_nullable_to_non_nullable
as List<int>,topHighlights: null == topHighlights ? _self.topHighlights : topHighlights // ignore: cast_nullable_to_non_nullable
as List<HighlightCount>,
  ));
}

}


/// Adds pattern-matching-related methods to [RatingSummary].
extension RatingSummaryPatterns on RatingSummary {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RatingSummary value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RatingSummary() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RatingSummary value)  $default,){
final _that = this;
switch (_that) {
case _RatingSummary():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RatingSummary value)?  $default,){
final _that = this;
switch (_that) {
case _RatingSummary() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( double average,  int count,  List<int> starCounts,  List<HighlightCount> topHighlights)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RatingSummary() when $default != null:
return $default(_that.average,_that.count,_that.starCounts,_that.topHighlights);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( double average,  int count,  List<int> starCounts,  List<HighlightCount> topHighlights)  $default,) {final _that = this;
switch (_that) {
case _RatingSummary():
return $default(_that.average,_that.count,_that.starCounts,_that.topHighlights);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( double average,  int count,  List<int> starCounts,  List<HighlightCount> topHighlights)?  $default,) {final _that = this;
switch (_that) {
case _RatingSummary() when $default != null:
return $default(_that.average,_that.count,_that.starCounts,_that.topHighlights);case _:
  return null;

}
}

}

/// @nodoc


class _RatingSummary extends RatingSummary {
  const _RatingSummary({required this.average, required this.count, required  List<int> starCounts,  List<HighlightCount> topHighlights = const <HighlightCount>[]}): _starCounts = starCounts,_topHighlights = topHighlights,super._();
  

/// From 1 to 5, with one decimal place.
@override final  double average;
@override final  int count;
/// How many gave 5, 4, 3, 2 and 1 stars, in this order.
 final  List<int> _starCounts;
/// How many gave 5, 4, 3, 2 and 1 stars, in this order.
@override List<int> get starCounts {
  if (_starCounts is EqualUnmodifiableListView) return _starCounts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_starCounts);
}

/// "As clientes destacam", the most marked first.
 final  List<HighlightCount> _topHighlights;
/// "As clientes destacam", the most marked first.
@override@JsonKey() List<HighlightCount> get topHighlights {
  if (_topHighlights is EqualUnmodifiableListView) return _topHighlights;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_topHighlights);
}


/// Create a copy of RatingSummary
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RatingSummaryCopyWith<_RatingSummary> get copyWith => __$RatingSummaryCopyWithImpl<_RatingSummary>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RatingSummary&&(identical(other.average, average) || other.average == average)&&(identical(other.count, count) || other.count == count)&&const DeepCollectionEquality().equals(other.starCounts, _starCounts)&&const DeepCollectionEquality().equals(other.topHighlights, _topHighlights));
}


@override
int get hashCode {
    return Object.hash(runtimeType,average,count,const DeepCollectionEquality().hash(_starCounts),const DeepCollectionEquality().hash(_topHighlights));
}

@override
String toString() {
    return 'RatingSummary(average: $average, count: $count, starCounts: $starCounts, topHighlights: $topHighlights)';
}


}

/// @nodoc
abstract mixin class _$RatingSummaryCopyWith<$Res> implements $RatingSummaryCopyWith<$Res> {
  factory _$RatingSummaryCopyWith(_RatingSummary value, $Res Function(_RatingSummary) _then) = __$RatingSummaryCopyWithImpl;
@override @useResult
$Res call({
 double average, int count, List<int> starCounts, List<HighlightCount> topHighlights
});




}
/// @nodoc
class __$RatingSummaryCopyWithImpl<$Res>
    implements _$RatingSummaryCopyWith<$Res> {
  __$RatingSummaryCopyWithImpl(this._self, this._then);

  final _RatingSummary _self;
  final $Res Function(_RatingSummary) _then;

/// Create a copy of RatingSummary
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? average = null,Object? count = null,Object? starCounts = null,Object? topHighlights = null,}) {
  return _then(_RatingSummary(
average: null == average ? _self.average : average // ignore: cast_nullable_to_non_nullable
as double,count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,starCounts: null == starCounts ? _self._starCounts : starCounts // ignore: cast_nullable_to_non_nullable
as List<int>,topHighlights: null == topHighlights ? _self._topHighlights : topHighlights // ignore: cast_nullable_to_non_nullable
as List<HighlightCount>,
  ));
}


}

/// @nodoc
mixin _$PlaceReviewsPage {

/// Null while the place has fewer than 3 reviews on the air.
 RatingSummary? get summary;/// The filters with reviews; "Todas" and "Com fotos" always come.
 List<ReviewFilterOption> get filters; List<PublicReview> get reviews;/// How many reviews are on the air, even below 3: the title of the tab.
 int get totalLive;/// Where the next page starts; null on the last one.
 String? get nextCursor;/// The color of the place, as 0xAARRGGBB, for the border of the reply
/// (DS-02); null when it chose none.
 int? get accentColor;
/// Create a copy of PlaceReviewsPage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlaceReviewsPageCopyWith<PlaceReviewsPage> get copyWith => _$PlaceReviewsPageCopyWithImpl<PlaceReviewsPage>(this as PlaceReviewsPage, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PlaceReviewsPage;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlaceReviewsPage&&(identical(other.summary, _this.summary) || other.summary == _this.summary)&&const DeepCollectionEquality().equals(other.filters, _this.filters)&&const DeepCollectionEquality().equals(other.reviews, _this.reviews)&&(identical(other.totalLive, _this.totalLive) || other.totalLive == _this.totalLive)&&(identical(other.nextCursor, _this.nextCursor) || other.nextCursor == _this.nextCursor)&&(identical(other.accentColor, _this.accentColor) || other.accentColor == _this.accentColor));
}


@override
int get hashCode {
  final _this = this as PlaceReviewsPage;
  return Object.hash(runtimeType,_this.summary,const DeepCollectionEquality().hash(_this.filters),const DeepCollectionEquality().hash(_this.reviews),_this.totalLive,_this.nextCursor,_this.accentColor);
}

@override
String toString() {
  final _this = this as PlaceReviewsPage;
  return 'PlaceReviewsPage(summary: ${_this.summary}, filters: ${_this.filters}, reviews: ${_this.reviews}, totalLive: ${_this.totalLive}, nextCursor: ${_this.nextCursor}, accentColor: ${_this.accentColor})';
}


}

/// @nodoc
abstract mixin class $PlaceReviewsPageCopyWith<$Res>  {
  factory $PlaceReviewsPageCopyWith(PlaceReviewsPage value, $Res Function(PlaceReviewsPage) _then) = _$PlaceReviewsPageCopyWithImpl;
@useResult
$Res call({
 RatingSummary? summary, List<ReviewFilterOption> filters, List<PublicReview> reviews, int totalLive, String? nextCursor, int? accentColor
});


$RatingSummaryCopyWith<$Res>? get summary;

}
/// @nodoc
class _$PlaceReviewsPageCopyWithImpl<$Res>
    implements $PlaceReviewsPageCopyWith<$Res> {
  _$PlaceReviewsPageCopyWithImpl(this._self, this._then);

  final PlaceReviewsPage _self;
  final $Res Function(PlaceReviewsPage) _then;

/// Create a copy of PlaceReviewsPage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? summary = freezed,Object? filters = null,Object? reviews = null,Object? totalLive = null,Object? nextCursor = freezed,Object? accentColor = freezed,}) {
  return _then(PlaceReviewsPage(
summary: freezed == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as RatingSummary?,filters: null == filters ? _self.filters : filters // ignore: cast_nullable_to_non_nullable
as List<ReviewFilterOption>,reviews: null == reviews ? _self.reviews : reviews // ignore: cast_nullable_to_non_nullable
as List<PublicReview>,totalLive: null == totalLive ? _self.totalLive : totalLive // ignore: cast_nullable_to_non_nullable
as int,nextCursor: freezed == nextCursor ? _self.nextCursor : nextCursor // ignore: cast_nullable_to_non_nullable
as String?,accentColor: freezed == accentColor ? _self.accentColor : accentColor // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}
/// Create a copy of PlaceReviewsPage
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RatingSummaryCopyWith<$Res>? get summary {
    if (_self.summary == null) {
    return null;
  }

  return $RatingSummaryCopyWith<$Res>(_self.summary!, (value) {
    return _then(_self.copyWith(summary: value));
  });
}
}


/// Adds pattern-matching-related methods to [PlaceReviewsPage].
extension PlaceReviewsPagePatterns on PlaceReviewsPage {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PlaceReviewsPage value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PlaceReviewsPage() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PlaceReviewsPage value)  $default,){
final _that = this;
switch (_that) {
case _PlaceReviewsPage():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PlaceReviewsPage value)?  $default,){
final _that = this;
switch (_that) {
case _PlaceReviewsPage() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( RatingSummary? summary,  List<ReviewFilterOption> filters,  List<PublicReview> reviews,  int totalLive,  String? nextCursor,  int? accentColor)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PlaceReviewsPage() when $default != null:
return $default(_that.summary,_that.filters,_that.reviews,_that.totalLive,_that.nextCursor,_that.accentColor);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( RatingSummary? summary,  List<ReviewFilterOption> filters,  List<PublicReview> reviews,  int totalLive,  String? nextCursor,  int? accentColor)  $default,) {final _that = this;
switch (_that) {
case _PlaceReviewsPage():
return $default(_that.summary,_that.filters,_that.reviews,_that.totalLive,_that.nextCursor,_that.accentColor);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( RatingSummary? summary,  List<ReviewFilterOption> filters,  List<PublicReview> reviews,  int totalLive,  String? nextCursor,  int? accentColor)?  $default,) {final _that = this;
switch (_that) {
case _PlaceReviewsPage() when $default != null:
return $default(_that.summary,_that.filters,_that.reviews,_that.totalLive,_that.nextCursor,_that.accentColor);case _:
  return null;

}
}

}

/// @nodoc


class _PlaceReviewsPage extends PlaceReviewsPage {
  const _PlaceReviewsPage({required this.summary, required  List<ReviewFilterOption> filters, required  List<PublicReview> reviews, required this.totalLive, this.nextCursor, this.accentColor}): _filters = filters,_reviews = reviews,super._();
  

/// Null while the place has fewer than 3 reviews on the air.
@override final  RatingSummary? summary;
/// The filters with reviews; "Todas" and "Com fotos" always come.
 final  List<ReviewFilterOption> _filters;
/// The filters with reviews; "Todas" and "Com fotos" always come.
@override List<ReviewFilterOption> get filters {
  if (_filters is EqualUnmodifiableListView) return _filters;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_filters);
}

 final  List<PublicReview> _reviews;
@override List<PublicReview> get reviews {
  if (_reviews is EqualUnmodifiableListView) return _reviews;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_reviews);
}

/// How many reviews are on the air, even below 3: the title of the tab.
@override final  int totalLive;
/// Where the next page starts; null on the last one.
@override final  String? nextCursor;
/// The color of the place, as 0xAARRGGBB, for the border of the reply
/// (DS-02); null when it chose none.
@override final  int? accentColor;

/// Create a copy of PlaceReviewsPage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PlaceReviewsPageCopyWith<_PlaceReviewsPage> get copyWith => __$PlaceReviewsPageCopyWithImpl<_PlaceReviewsPage>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PlaceReviewsPage&&(identical(other.summary, summary) || other.summary == summary)&&const DeepCollectionEquality().equals(other.filters, _filters)&&const DeepCollectionEquality().equals(other.reviews, _reviews)&&(identical(other.totalLive, totalLive) || other.totalLive == totalLive)&&(identical(other.nextCursor, nextCursor) || other.nextCursor == nextCursor)&&(identical(other.accentColor, accentColor) || other.accentColor == accentColor));
}


@override
int get hashCode {
    return Object.hash(runtimeType,summary,const DeepCollectionEquality().hash(_filters),const DeepCollectionEquality().hash(_reviews),totalLive,nextCursor,accentColor);
}

@override
String toString() {
    return 'PlaceReviewsPage(summary: $summary, filters: $filters, reviews: $reviews, totalLive: $totalLive, nextCursor: $nextCursor, accentColor: $accentColor)';
}


}

/// @nodoc
abstract mixin class _$PlaceReviewsPageCopyWith<$Res> implements $PlaceReviewsPageCopyWith<$Res> {
  factory _$PlaceReviewsPageCopyWith(_PlaceReviewsPage value, $Res Function(_PlaceReviewsPage) _then) = __$PlaceReviewsPageCopyWithImpl;
@override @useResult
$Res call({
 RatingSummary? summary, List<ReviewFilterOption> filters, List<PublicReview> reviews, int totalLive, String? nextCursor, int? accentColor
});


@override $RatingSummaryCopyWith<$Res>? get summary;

}
/// @nodoc
class __$PlaceReviewsPageCopyWithImpl<$Res>
    implements _$PlaceReviewsPageCopyWith<$Res> {
  __$PlaceReviewsPageCopyWithImpl(this._self, this._then);

  final _PlaceReviewsPage _self;
  final $Res Function(_PlaceReviewsPage) _then;

/// Create a copy of PlaceReviewsPage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? summary = freezed,Object? filters = null,Object? reviews = null,Object? totalLive = null,Object? nextCursor = freezed,Object? accentColor = freezed,}) {
  return _then(_PlaceReviewsPage(
summary: freezed == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as RatingSummary?,filters: null == filters ? _self._filters : filters // ignore: cast_nullable_to_non_nullable
as List<ReviewFilterOption>,reviews: null == reviews ? _self._reviews : reviews // ignore: cast_nullable_to_non_nullable
as List<PublicReview>,totalLive: null == totalLive ? _self.totalLive : totalLive // ignore: cast_nullable_to_non_nullable
as int,nextCursor: freezed == nextCursor ? _self.nextCursor : nextCursor // ignore: cast_nullable_to_non_nullable
as String?,accentColor: freezed == accentColor ? _self.accentColor : accentColor // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

/// Create a copy of PlaceReviewsPage
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RatingSummaryCopyWith<$Res>? get summary {
    if (_self.summary == null) {
    return null;
  }

  return $RatingSummaryCopyWith<$Res>(_self.summary!, (value) {
    return _then(_self.copyWith(summary: value));
  });
}
}

// dart format on
