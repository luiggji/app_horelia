// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'review.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Review {

 String get id;/// Her first name and the initial of the last: "Juliana M."
 String get authorName;/// From 1 to 5.
 int get rating; String get text;/// The service she did: "Manicure em gel".
 String get serviceName;/// The type of that service: "Unhas".
 String get category;/// When she wrote it, in UTC.
 DateTime get createdAt; List<PlacePhoto> get photos;/// What the salon answered.
 String? get reply;
/// Create a copy of Review
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReviewCopyWith<Review> get copyWith => _$ReviewCopyWithImpl<Review>(this as Review, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Review;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Review&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.authorName, _this.authorName) || other.authorName == _this.authorName)&&(identical(other.rating, _this.rating) || other.rating == _this.rating)&&(identical(other.text, _this.text) || other.text == _this.text)&&(identical(other.serviceName, _this.serviceName) || other.serviceName == _this.serviceName)&&(identical(other.category, _this.category) || other.category == _this.category)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&const DeepCollectionEquality().equals(other.photos, _this.photos)&&(identical(other.reply, _this.reply) || other.reply == _this.reply));
}


@override
int get hashCode {
  final _this = this as Review;
  return Object.hash(runtimeType,_this.id,_this.authorName,_this.rating,_this.text,_this.serviceName,_this.category,_this.createdAt,const DeepCollectionEquality().hash(_this.photos),_this.reply);
}

@override
String toString() {
  final _this = this as Review;
  return 'Review(id: ${_this.id}, authorName: ${_this.authorName}, rating: ${_this.rating}, text: ${_this.text}, serviceName: ${_this.serviceName}, category: ${_this.category}, createdAt: ${_this.createdAt}, photos: ${_this.photos}, reply: ${_this.reply})';
}


}

/// @nodoc
abstract mixin class $ReviewCopyWith<$Res>  {
  factory $ReviewCopyWith(Review value, $Res Function(Review) _then) = _$ReviewCopyWithImpl;
@useResult
$Res call({
 String id, String authorName, int rating, String text, String serviceName, String category, DateTime createdAt, List<PlacePhoto> photos, String? reply
});




}
/// @nodoc
class _$ReviewCopyWithImpl<$Res>
    implements $ReviewCopyWith<$Res> {
  _$ReviewCopyWithImpl(this._self, this._then);

  final Review _self;
  final $Res Function(Review) _then;

/// Create a copy of Review
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? authorName = null,Object? rating = null,Object? text = null,Object? serviceName = null,Object? category = null,Object? createdAt = null,Object? photos = null,Object? reply = freezed,}) {
  return _then(Review(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,authorName: null == authorName ? _self.authorName : authorName // ignore: cast_nullable_to_non_nullable
as String,rating: null == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as int,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,serviceName: null == serviceName ? _self.serviceName : serviceName // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,photos: null == photos ? _self.photos : photos // ignore: cast_nullable_to_non_nullable
as List<PlacePhoto>,reply: freezed == reply ? _self.reply : reply // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [Review].
extension ReviewPatterns on Review {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Review value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Review() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Review value)  $default,){
final _that = this;
switch (_that) {
case _Review():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Review value)?  $default,){
final _that = this;
switch (_that) {
case _Review() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String authorName,  int rating,  String text,  String serviceName,  String category,  DateTime createdAt,  List<PlacePhoto> photos,  String? reply)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Review() when $default != null:
return $default(_that.id,_that.authorName,_that.rating,_that.text,_that.serviceName,_that.category,_that.createdAt,_that.photos,_that.reply);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String authorName,  int rating,  String text,  String serviceName,  String category,  DateTime createdAt,  List<PlacePhoto> photos,  String? reply)  $default,) {final _that = this;
switch (_that) {
case _Review():
return $default(_that.id,_that.authorName,_that.rating,_that.text,_that.serviceName,_that.category,_that.createdAt,_that.photos,_that.reply);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String authorName,  int rating,  String text,  String serviceName,  String category,  DateTime createdAt,  List<PlacePhoto> photos,  String? reply)?  $default,) {final _that = this;
switch (_that) {
case _Review() when $default != null:
return $default(_that.id,_that.authorName,_that.rating,_that.text,_that.serviceName,_that.category,_that.createdAt,_that.photos,_that.reply);case _:
  return null;

}
}

}

/// @nodoc


class _Review implements Review {
  const _Review({required this.id, required this.authorName, required this.rating, required this.text, required this.serviceName, required this.category, required this.createdAt,  List<PlacePhoto> photos = const <PlacePhoto>[], this.reply}): _photos = photos;
  

@override final  String id;
/// Her first name and the initial of the last: "Juliana M."
@override final  String authorName;
/// From 1 to 5.
@override final  int rating;
@override final  String text;
/// The service she did: "Manicure em gel".
@override final  String serviceName;
/// The type of that service: "Unhas".
@override final  String category;
/// When she wrote it, in UTC.
@override final  DateTime createdAt;
 final  List<PlacePhoto> _photos;
@override@JsonKey() List<PlacePhoto> get photos {
  if (_photos is EqualUnmodifiableListView) return _photos;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_photos);
}

/// What the salon answered.
@override final  String? reply;

/// Create a copy of Review
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReviewCopyWith<_Review> get copyWith => __$ReviewCopyWithImpl<_Review>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Review&&(identical(other.id, id) || other.id == id)&&(identical(other.authorName, authorName) || other.authorName == authorName)&&(identical(other.rating, rating) || other.rating == rating)&&(identical(other.text, text) || other.text == text)&&(identical(other.serviceName, serviceName) || other.serviceName == serviceName)&&(identical(other.category, category) || other.category == category)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&const DeepCollectionEquality().equals(other.photos, _photos)&&(identical(other.reply, reply) || other.reply == reply));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,authorName,rating,text,serviceName,category,createdAt,const DeepCollectionEquality().hash(_photos),reply);
}

@override
String toString() {
    return 'Review(id: $id, authorName: $authorName, rating: $rating, text: $text, serviceName: $serviceName, category: $category, createdAt: $createdAt, photos: $photos, reply: $reply)';
}


}

/// @nodoc
abstract mixin class _$ReviewCopyWith<$Res> implements $ReviewCopyWith<$Res> {
  factory _$ReviewCopyWith(_Review value, $Res Function(_Review) _then) = __$ReviewCopyWithImpl;
@override @useResult
$Res call({
 String id, String authorName, int rating, String text, String serviceName, String category, DateTime createdAt, List<PlacePhoto> photos, String? reply
});




}
/// @nodoc
class __$ReviewCopyWithImpl<$Res>
    implements _$ReviewCopyWith<$Res> {
  __$ReviewCopyWithImpl(this._self, this._then);

  final _Review _self;
  final $Res Function(_Review) _then;

/// Create a copy of Review
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? authorName = null,Object? rating = null,Object? text = null,Object? serviceName = null,Object? category = null,Object? createdAt = null,Object? photos = null,Object? reply = freezed,}) {
  return _then(_Review(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,authorName: null == authorName ? _self.authorName : authorName // ignore: cast_nullable_to_non_nullable
as String,rating: null == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as int,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,serviceName: null == serviceName ? _self.serviceName : serviceName // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,photos: null == photos ? _self._photos : photos // ignore: cast_nullable_to_non_nullable
as List<PlacePhoto>,reply: freezed == reply ? _self.reply : reply // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$PlaceReviews {

/// How many reviews the place has; [reviews] may bring only the latest.
 int get total;/// How many of them gave 5, 4, 3, 2 and 1 stars, in this order.
 List<int> get starCounts; List<Review> get reviews;/// The average, from 1 to 5; null while there is no review.
 double? get average;
/// Create a copy of PlaceReviews
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlaceReviewsCopyWith<PlaceReviews> get copyWith => _$PlaceReviewsCopyWithImpl<PlaceReviews>(this as PlaceReviews, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PlaceReviews;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlaceReviews&&(identical(other.total, _this.total) || other.total == _this.total)&&const DeepCollectionEquality().equals(other.starCounts, _this.starCounts)&&const DeepCollectionEquality().equals(other.reviews, _this.reviews)&&(identical(other.average, _this.average) || other.average == _this.average));
}


@override
int get hashCode {
  final _this = this as PlaceReviews;
  return Object.hash(runtimeType,_this.total,const DeepCollectionEquality().hash(_this.starCounts),const DeepCollectionEquality().hash(_this.reviews),_this.average);
}

@override
String toString() {
  final _this = this as PlaceReviews;
  return 'PlaceReviews(total: ${_this.total}, starCounts: ${_this.starCounts}, reviews: ${_this.reviews}, average: ${_this.average})';
}


}

/// @nodoc
abstract mixin class $PlaceReviewsCopyWith<$Res>  {
  factory $PlaceReviewsCopyWith(PlaceReviews value, $Res Function(PlaceReviews) _then) = _$PlaceReviewsCopyWithImpl;
@useResult
$Res call({
 int total, List<int> starCounts, List<Review> reviews, double? average
});




}
/// @nodoc
class _$PlaceReviewsCopyWithImpl<$Res>
    implements $PlaceReviewsCopyWith<$Res> {
  _$PlaceReviewsCopyWithImpl(this._self, this._then);

  final PlaceReviews _self;
  final $Res Function(PlaceReviews) _then;

/// Create a copy of PlaceReviews
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? total = null,Object? starCounts = null,Object? reviews = null,Object? average = freezed,}) {
  return _then(PlaceReviews(
total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,starCounts: null == starCounts ? _self.starCounts : starCounts // ignore: cast_nullable_to_non_nullable
as List<int>,reviews: null == reviews ? _self.reviews : reviews // ignore: cast_nullable_to_non_nullable
as List<Review>,average: freezed == average ? _self.average : average // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}

}


/// Adds pattern-matching-related methods to [PlaceReviews].
extension PlaceReviewsPatterns on PlaceReviews {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PlaceReviews value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PlaceReviews() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PlaceReviews value)  $default,){
final _that = this;
switch (_that) {
case _PlaceReviews():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PlaceReviews value)?  $default,){
final _that = this;
switch (_that) {
case _PlaceReviews() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int total,  List<int> starCounts,  List<Review> reviews,  double? average)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PlaceReviews() when $default != null:
return $default(_that.total,_that.starCounts,_that.reviews,_that.average);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int total,  List<int> starCounts,  List<Review> reviews,  double? average)  $default,) {final _that = this;
switch (_that) {
case _PlaceReviews():
return $default(_that.total,_that.starCounts,_that.reviews,_that.average);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int total,  List<int> starCounts,  List<Review> reviews,  double? average)?  $default,) {final _that = this;
switch (_that) {
case _PlaceReviews() when $default != null:
return $default(_that.total,_that.starCounts,_that.reviews,_that.average);case _:
  return null;

}
}

}

/// @nodoc


class _PlaceReviews extends PlaceReviews {
  const _PlaceReviews({required this.total, required  List<int> starCounts, required  List<Review> reviews, this.average}): _starCounts = starCounts,_reviews = reviews,super._();
  

/// How many reviews the place has; [reviews] may bring only the latest.
@override final  int total;
/// How many of them gave 5, 4, 3, 2 and 1 stars, in this order.
 final  List<int> _starCounts;
/// How many of them gave 5, 4, 3, 2 and 1 stars, in this order.
@override List<int> get starCounts {
  if (_starCounts is EqualUnmodifiableListView) return _starCounts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_starCounts);
}

 final  List<Review> _reviews;
@override List<Review> get reviews {
  if (_reviews is EqualUnmodifiableListView) return _reviews;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_reviews);
}

/// The average, from 1 to 5; null while there is no review.
@override final  double? average;

/// Create a copy of PlaceReviews
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PlaceReviewsCopyWith<_PlaceReviews> get copyWith => __$PlaceReviewsCopyWithImpl<_PlaceReviews>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PlaceReviews&&(identical(other.total, total) || other.total == total)&&const DeepCollectionEquality().equals(other.starCounts, _starCounts)&&const DeepCollectionEquality().equals(other.reviews, _reviews)&&(identical(other.average, average) || other.average == average));
}


@override
int get hashCode {
    return Object.hash(runtimeType,total,const DeepCollectionEquality().hash(_starCounts),const DeepCollectionEquality().hash(_reviews),average);
}

@override
String toString() {
    return 'PlaceReviews(total: $total, starCounts: $starCounts, reviews: $reviews, average: $average)';
}


}

/// @nodoc
abstract mixin class _$PlaceReviewsCopyWith<$Res> implements $PlaceReviewsCopyWith<$Res> {
  factory _$PlaceReviewsCopyWith(_PlaceReviews value, $Res Function(_PlaceReviews) _then) = __$PlaceReviewsCopyWithImpl;
@override @useResult
$Res call({
 int total, List<int> starCounts, List<Review> reviews, double? average
});




}
/// @nodoc
class __$PlaceReviewsCopyWithImpl<$Res>
    implements _$PlaceReviewsCopyWith<$Res> {
  __$PlaceReviewsCopyWithImpl(this._self, this._then);

  final _PlaceReviews _self;
  final $Res Function(_PlaceReviews) _then;

/// Create a copy of PlaceReviews
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? total = null,Object? starCounts = null,Object? reviews = null,Object? average = freezed,}) {
  return _then(_PlaceReviews(
total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,starCounts: null == starCounts ? _self._starCounts : starCounts // ignore: cast_nullable_to_non_nullable
as List<int>,reviews: null == reviews ? _self._reviews : reviews // ignore: cast_nullable_to_non_nullable
as List<Review>,average: freezed == average ? _self.average : average // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}


}

// dart format on
