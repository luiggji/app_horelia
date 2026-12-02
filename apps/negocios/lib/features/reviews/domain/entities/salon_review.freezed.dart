// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'salon_review.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ReviewPhoto {

 String get id; String get path; String get smallPath; bool get takenDown;
/// Create a copy of ReviewPhoto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReviewPhotoCopyWith<ReviewPhoto> get copyWith => _$ReviewPhotoCopyWithImpl<ReviewPhoto>(this as ReviewPhoto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ReviewPhoto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReviewPhoto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.path, _this.path) || other.path == _this.path)&&(identical(other.smallPath, _this.smallPath) || other.smallPath == _this.smallPath)&&(identical(other.takenDown, _this.takenDown) || other.takenDown == _this.takenDown));
}


@override
int get hashCode {
  final _this = this as ReviewPhoto;
  return Object.hash(runtimeType,_this.id,_this.path,_this.smallPath,_this.takenDown);
}

@override
String toString() {
  final _this = this as ReviewPhoto;
  return 'ReviewPhoto(id: ${_this.id}, path: ${_this.path}, smallPath: ${_this.smallPath}, takenDown: ${_this.takenDown})';
}


}

/// @nodoc
abstract mixin class $ReviewPhotoCopyWith<$Res>  {
  factory $ReviewPhotoCopyWith(ReviewPhoto value, $Res Function(ReviewPhoto) _then) = _$ReviewPhotoCopyWithImpl;
@useResult
$Res call({
 String id, String path, String smallPath, bool takenDown
});




}
/// @nodoc
class _$ReviewPhotoCopyWithImpl<$Res>
    implements $ReviewPhotoCopyWith<$Res> {
  _$ReviewPhotoCopyWithImpl(this._self, this._then);

  final ReviewPhoto _self;
  final $Res Function(ReviewPhoto) _then;

/// Create a copy of ReviewPhoto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? path = null,Object? smallPath = null,Object? takenDown = null,}) {
  return _then(ReviewPhoto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,path: null == path ? _self.path : path // ignore: cast_nullable_to_non_nullable
as String,smallPath: null == smallPath ? _self.smallPath : smallPath // ignore: cast_nullable_to_non_nullable
as String,takenDown: null == takenDown ? _self.takenDown : takenDown // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [ReviewPhoto].
extension ReviewPhotoPatterns on ReviewPhoto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ReviewPhoto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReviewPhoto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ReviewPhoto value)  $default,){
final _that = this;
switch (_that) {
case _ReviewPhoto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ReviewPhoto value)?  $default,){
final _that = this;
switch (_that) {
case _ReviewPhoto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String path,  String smallPath,  bool takenDown)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ReviewPhoto() when $default != null:
return $default(_that.id,_that.path,_that.smallPath,_that.takenDown);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String path,  String smallPath,  bool takenDown)  $default,) {final _that = this;
switch (_that) {
case _ReviewPhoto():
return $default(_that.id,_that.path,_that.smallPath,_that.takenDown);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String path,  String smallPath,  bool takenDown)?  $default,) {final _that = this;
switch (_that) {
case _ReviewPhoto() when $default != null:
return $default(_that.id,_that.path,_that.smallPath,_that.takenDown);case _:
  return null;

}
}

}

/// @nodoc


class _ReviewPhoto implements ReviewPhoto {
  const _ReviewPhoto({required this.id, required this.path, required this.smallPath, this.takenDown = false});
  

@override final  String id;
@override final  String path;
@override final  String smallPath;
@override@JsonKey() final  bool takenDown;

/// Create a copy of ReviewPhoto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReviewPhotoCopyWith<_ReviewPhoto> get copyWith => __$ReviewPhotoCopyWithImpl<_ReviewPhoto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReviewPhoto&&(identical(other.id, id) || other.id == id)&&(identical(other.path, path) || other.path == path)&&(identical(other.smallPath, smallPath) || other.smallPath == smallPath)&&(identical(other.takenDown, takenDown) || other.takenDown == takenDown));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,path,smallPath,takenDown);
}

@override
String toString() {
    return 'ReviewPhoto(id: $id, path: $path, smallPath: $smallPath, takenDown: $takenDown)';
}


}

/// @nodoc
abstract mixin class _$ReviewPhotoCopyWith<$Res> implements $ReviewPhotoCopyWith<$Res> {
  factory _$ReviewPhotoCopyWith(_ReviewPhoto value, $Res Function(_ReviewPhoto) _then) = __$ReviewPhotoCopyWithImpl;
@override @useResult
$Res call({
 String id, String path, String smallPath, bool takenDown
});




}
/// @nodoc
class __$ReviewPhotoCopyWithImpl<$Res>
    implements _$ReviewPhotoCopyWith<$Res> {
  __$ReviewPhotoCopyWithImpl(this._self, this._then);

  final _ReviewPhoto _self;
  final $Res Function(_ReviewPhoto) _then;

/// Create a copy of ReviewPhoto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? path = null,Object? smallPath = null,Object? takenDown = null,}) {
  return _then(_ReviewPhoto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,path: null == path ? _self.path : path // ignore: cast_nullable_to_non_nullable
as String,smallPath: null == smallPath ? _self.smallPath : smallPath // ignore: cast_nullable_to_non_nullable
as String,takenDown: null == takenDown ? _self.takenDown : takenDown // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
mixin _$ReviewReply {

 String get body; DateTime get updatedAt; bool get edited; bool get public; ReplyNotPublicReason? get notPublicReason;
/// Create a copy of ReviewReply
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReviewReplyCopyWith<ReviewReply> get copyWith => _$ReviewReplyCopyWithImpl<ReviewReply>(this as ReviewReply, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ReviewReply;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReviewReply&&(identical(other.body, _this.body) || other.body == _this.body)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.edited, _this.edited) || other.edited == _this.edited)&&(identical(other.public, _this.public) || other.public == _this.public)&&(identical(other.notPublicReason, _this.notPublicReason) || other.notPublicReason == _this.notPublicReason));
}


@override
int get hashCode {
  final _this = this as ReviewReply;
  return Object.hash(runtimeType,_this.body,_this.updatedAt,_this.edited,_this.public,_this.notPublicReason);
}

@override
String toString() {
  final _this = this as ReviewReply;
  return 'ReviewReply(body: ${_this.body}, updatedAt: ${_this.updatedAt}, edited: ${_this.edited}, public: ${_this.public}, notPublicReason: ${_this.notPublicReason})';
}


}

/// @nodoc
abstract mixin class $ReviewReplyCopyWith<$Res>  {
  factory $ReviewReplyCopyWith(ReviewReply value, $Res Function(ReviewReply) _then) = _$ReviewReplyCopyWithImpl;
@useResult
$Res call({
 String body, DateTime updatedAt, bool edited, bool public, ReplyNotPublicReason? notPublicReason
});




}
/// @nodoc
class _$ReviewReplyCopyWithImpl<$Res>
    implements $ReviewReplyCopyWith<$Res> {
  _$ReviewReplyCopyWithImpl(this._self, this._then);

  final ReviewReply _self;
  final $Res Function(ReviewReply) _then;

/// Create a copy of ReviewReply
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? body = null,Object? updatedAt = null,Object? edited = null,Object? public = null,Object? notPublicReason = freezed,}) {
  return _then(ReviewReply(
body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,edited: null == edited ? _self.edited : edited // ignore: cast_nullable_to_non_nullable
as bool,public: null == public ? _self.public : public // ignore: cast_nullable_to_non_nullable
as bool,notPublicReason: freezed == notPublicReason ? _self.notPublicReason : notPublicReason // ignore: cast_nullable_to_non_nullable
as ReplyNotPublicReason?,
  ));
}

}


/// Adds pattern-matching-related methods to [ReviewReply].
extension ReviewReplyPatterns on ReviewReply {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ReviewReply value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReviewReply() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ReviewReply value)  $default,){
final _that = this;
switch (_that) {
case _ReviewReply():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ReviewReply value)?  $default,){
final _that = this;
switch (_that) {
case _ReviewReply() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String body,  DateTime updatedAt,  bool edited,  bool public,  ReplyNotPublicReason? notPublicReason)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ReviewReply() when $default != null:
return $default(_that.body,_that.updatedAt,_that.edited,_that.public,_that.notPublicReason);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String body,  DateTime updatedAt,  bool edited,  bool public,  ReplyNotPublicReason? notPublicReason)  $default,) {final _that = this;
switch (_that) {
case _ReviewReply():
return $default(_that.body,_that.updatedAt,_that.edited,_that.public,_that.notPublicReason);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String body,  DateTime updatedAt,  bool edited,  bool public,  ReplyNotPublicReason? notPublicReason)?  $default,) {final _that = this;
switch (_that) {
case _ReviewReply() when $default != null:
return $default(_that.body,_that.updatedAt,_that.edited,_that.public,_that.notPublicReason);case _:
  return null;

}
}

}

/// @nodoc


class _ReviewReply implements ReviewReply {
  const _ReviewReply({required this.body, required this.updatedAt, this.edited = false, this.public = true, this.notPublicReason});
  

@override final  String body;
@override final  DateTime updatedAt;
@override@JsonKey() final  bool edited;
@override@JsonKey() final  bool public;
@override final  ReplyNotPublicReason? notPublicReason;

/// Create a copy of ReviewReply
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReviewReplyCopyWith<_ReviewReply> get copyWith => __$ReviewReplyCopyWithImpl<_ReviewReply>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReviewReply&&(identical(other.body, body) || other.body == body)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.edited, edited) || other.edited == edited)&&(identical(other.public, public) || other.public == public)&&(identical(other.notPublicReason, notPublicReason) || other.notPublicReason == notPublicReason));
}


@override
int get hashCode {
    return Object.hash(runtimeType,body,updatedAt,edited,public,notPublicReason);
}

@override
String toString() {
    return 'ReviewReply(body: $body, updatedAt: $updatedAt, edited: $edited, public: $public, notPublicReason: $notPublicReason)';
}


}

/// @nodoc
abstract mixin class _$ReviewReplyCopyWith<$Res> implements $ReviewReplyCopyWith<$Res> {
  factory _$ReviewReplyCopyWith(_ReviewReply value, $Res Function(_ReviewReply) _then) = __$ReviewReplyCopyWithImpl;
@override @useResult
$Res call({
 String body, DateTime updatedAt, bool edited, bool public, ReplyNotPublicReason? notPublicReason
});




}
/// @nodoc
class __$ReviewReplyCopyWithImpl<$Res>
    implements _$ReviewReplyCopyWith<$Res> {
  __$ReviewReplyCopyWithImpl(this._self, this._then);

  final _ReviewReply _self;
  final $Res Function(_ReviewReply) _then;

/// Create a copy of ReviewReply
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? body = null,Object? updatedAt = null,Object? edited = null,Object? public = null,Object? notPublicReason = freezed,}) {
  return _then(_ReviewReply(
body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,edited: null == edited ? _self.edited : edited // ignore: cast_nullable_to_non_nullable
as bool,public: null == public ? _self.public : public // ignore: cast_nullable_to_non_nullable
as bool,notPublicReason: freezed == notPublicReason ? _self.notPublicReason : notPublicReason // ignore: cast_nullable_to_non_nullable
as ReplyNotPublicReason?,
  ));
}


}

/// @nodoc
mixin _$SalonReview {

 String get id; String get authorName; String get initials; DateTime get publishedAt; int get rating; SalonReviewStatus get status; List<String> get serviceNames; List<ReviewHighlight> get highlights; String? get body; List<ReviewPhoto> get photos; String? get takenDownReason; ReviewReply? get reply;/// Only for the owner and the manager; the professional never gets it.
 ReviewReport? get report;/// The author deleted her account: a reply never reaches her nor any
/// public reading (FR-043). Absent in the answer reads as false.
 bool get authorAccountDeleted;
/// Create a copy of SalonReview
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SalonReviewCopyWith<SalonReview> get copyWith => _$SalonReviewCopyWithImpl<SalonReview>(this as SalonReview, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SalonReview;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SalonReview&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.authorName, _this.authorName) || other.authorName == _this.authorName)&&(identical(other.initials, _this.initials) || other.initials == _this.initials)&&(identical(other.publishedAt, _this.publishedAt) || other.publishedAt == _this.publishedAt)&&(identical(other.rating, _this.rating) || other.rating == _this.rating)&&(identical(other.status, _this.status) || other.status == _this.status)&&const DeepCollectionEquality().equals(other.serviceNames, _this.serviceNames)&&const DeepCollectionEquality().equals(other.highlights, _this.highlights)&&(identical(other.body, _this.body) || other.body == _this.body)&&const DeepCollectionEquality().equals(other.photos, _this.photos)&&(identical(other.takenDownReason, _this.takenDownReason) || other.takenDownReason == _this.takenDownReason)&&(identical(other.reply, _this.reply) || other.reply == _this.reply)&&(identical(other.report, _this.report) || other.report == _this.report)&&(identical(other.authorAccountDeleted, _this.authorAccountDeleted) || other.authorAccountDeleted == _this.authorAccountDeleted));
}


@override
int get hashCode {
  final _this = this as SalonReview;
  return Object.hash(runtimeType,_this.id,_this.authorName,_this.initials,_this.publishedAt,_this.rating,_this.status,const DeepCollectionEquality().hash(_this.serviceNames),const DeepCollectionEquality().hash(_this.highlights),_this.body,const DeepCollectionEquality().hash(_this.photos),_this.takenDownReason,_this.reply,_this.report,_this.authorAccountDeleted);
}

@override
String toString() {
  final _this = this as SalonReview;
  return 'SalonReview(id: ${_this.id}, authorName: ${_this.authorName}, initials: ${_this.initials}, publishedAt: ${_this.publishedAt}, rating: ${_this.rating}, status: ${_this.status}, serviceNames: ${_this.serviceNames}, highlights: ${_this.highlights}, body: ${_this.body}, photos: ${_this.photos}, takenDownReason: ${_this.takenDownReason}, reply: ${_this.reply}, report: ${_this.report}, authorAccountDeleted: ${_this.authorAccountDeleted})';
}


}

/// @nodoc
abstract mixin class $SalonReviewCopyWith<$Res>  {
  factory $SalonReviewCopyWith(SalonReview value, $Res Function(SalonReview) _then) = _$SalonReviewCopyWithImpl;
@useResult
$Res call({
 String id, String authorName, String initials, DateTime publishedAt, int rating, SalonReviewStatus status, List<String> serviceNames, List<ReviewHighlight> highlights, String? body, List<ReviewPhoto> photos, String? takenDownReason, ReviewReply? reply, ReviewReport? report, bool authorAccountDeleted
});


$ReviewReplyCopyWith<$Res>? get reply;$ReviewReportCopyWith<$Res>? get report;

}
/// @nodoc
class _$SalonReviewCopyWithImpl<$Res>
    implements $SalonReviewCopyWith<$Res> {
  _$SalonReviewCopyWithImpl(this._self, this._then);

  final SalonReview _self;
  final $Res Function(SalonReview) _then;

/// Create a copy of SalonReview
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? authorName = null,Object? initials = null,Object? publishedAt = null,Object? rating = null,Object? status = null,Object? serviceNames = null,Object? highlights = null,Object? body = freezed,Object? photos = null,Object? takenDownReason = freezed,Object? reply = freezed,Object? report = freezed,Object? authorAccountDeleted = null,}) {
  return _then(SalonReview(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,authorName: null == authorName ? _self.authorName : authorName // ignore: cast_nullable_to_non_nullable
as String,initials: null == initials ? _self.initials : initials // ignore: cast_nullable_to_non_nullable
as String,publishedAt: null == publishedAt ? _self.publishedAt : publishedAt // ignore: cast_nullable_to_non_nullable
as DateTime,rating: null == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as SalonReviewStatus,serviceNames: null == serviceNames ? _self.serviceNames : serviceNames // ignore: cast_nullable_to_non_nullable
as List<String>,highlights: null == highlights ? _self.highlights : highlights // ignore: cast_nullable_to_non_nullable
as List<ReviewHighlight>,body: freezed == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String?,photos: null == photos ? _self.photos : photos // ignore: cast_nullable_to_non_nullable
as List<ReviewPhoto>,takenDownReason: freezed == takenDownReason ? _self.takenDownReason : takenDownReason // ignore: cast_nullable_to_non_nullable
as String?,reply: freezed == reply ? _self.reply : reply // ignore: cast_nullable_to_non_nullable
as ReviewReply?,report: freezed == report ? _self.report : report // ignore: cast_nullable_to_non_nullable
as ReviewReport?,authorAccountDeleted: null == authorAccountDeleted ? _self.authorAccountDeleted : authorAccountDeleted // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of SalonReview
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
}/// Create a copy of SalonReview
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ReviewReportCopyWith<$Res>? get report {
    if (_self.report == null) {
    return null;
  }

  return $ReviewReportCopyWith<$Res>(_self.report!, (value) {
    return _then(_self.copyWith(report: value));
  });
}
}


/// Adds pattern-matching-related methods to [SalonReview].
extension SalonReviewPatterns on SalonReview {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SalonReview value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SalonReview() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SalonReview value)  $default,){
final _that = this;
switch (_that) {
case _SalonReview():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SalonReview value)?  $default,){
final _that = this;
switch (_that) {
case _SalonReview() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String authorName,  String initials,  DateTime publishedAt,  int rating,  SalonReviewStatus status,  List<String> serviceNames,  List<ReviewHighlight> highlights,  String? body,  List<ReviewPhoto> photos,  String? takenDownReason,  ReviewReply? reply,  ReviewReport? report,  bool authorAccountDeleted)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SalonReview() when $default != null:
return $default(_that.id,_that.authorName,_that.initials,_that.publishedAt,_that.rating,_that.status,_that.serviceNames,_that.highlights,_that.body,_that.photos,_that.takenDownReason,_that.reply,_that.report,_that.authorAccountDeleted);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String authorName,  String initials,  DateTime publishedAt,  int rating,  SalonReviewStatus status,  List<String> serviceNames,  List<ReviewHighlight> highlights,  String? body,  List<ReviewPhoto> photos,  String? takenDownReason,  ReviewReply? reply,  ReviewReport? report,  bool authorAccountDeleted)  $default,) {final _that = this;
switch (_that) {
case _SalonReview():
return $default(_that.id,_that.authorName,_that.initials,_that.publishedAt,_that.rating,_that.status,_that.serviceNames,_that.highlights,_that.body,_that.photos,_that.takenDownReason,_that.reply,_that.report,_that.authorAccountDeleted);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String authorName,  String initials,  DateTime publishedAt,  int rating,  SalonReviewStatus status,  List<String> serviceNames,  List<ReviewHighlight> highlights,  String? body,  List<ReviewPhoto> photos,  String? takenDownReason,  ReviewReply? reply,  ReviewReport? report,  bool authorAccountDeleted)?  $default,) {final _that = this;
switch (_that) {
case _SalonReview() when $default != null:
return $default(_that.id,_that.authorName,_that.initials,_that.publishedAt,_that.rating,_that.status,_that.serviceNames,_that.highlights,_that.body,_that.photos,_that.takenDownReason,_that.reply,_that.report,_that.authorAccountDeleted);case _:
  return null;

}
}

}

/// @nodoc


class _SalonReview extends SalonReview {
  const _SalonReview({required this.id, required this.authorName, required this.initials, required this.publishedAt, required this.rating, required this.status,  List<String> serviceNames = const <String>[],  List<ReviewHighlight> highlights = const <ReviewHighlight>[], this.body,  List<ReviewPhoto> photos = const <ReviewPhoto>[], this.takenDownReason, this.reply, this.report, this.authorAccountDeleted = false}): _serviceNames = serviceNames,_highlights = highlights,_photos = photos,super._();
  

@override final  String id;
@override final  String authorName;
@override final  String initials;
@override final  DateTime publishedAt;
@override final  int rating;
@override final  SalonReviewStatus status;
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

@override final  String? body;
 final  List<ReviewPhoto> _photos;
@override@JsonKey() List<ReviewPhoto> get photos {
  if (_photos is EqualUnmodifiableListView) return _photos;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_photos);
}

@override final  String? takenDownReason;
@override final  ReviewReply? reply;
/// Only for the owner and the manager; the professional never gets it.
@override final  ReviewReport? report;
/// The author deleted her account: a reply never reaches her nor any
/// public reading (FR-043). Absent in the answer reads as false.
@override@JsonKey() final  bool authorAccountDeleted;

/// Create a copy of SalonReview
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SalonReviewCopyWith<_SalonReview> get copyWith => __$SalonReviewCopyWithImpl<_SalonReview>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SalonReview&&(identical(other.id, id) || other.id == id)&&(identical(other.authorName, authorName) || other.authorName == authorName)&&(identical(other.initials, initials) || other.initials == initials)&&(identical(other.publishedAt, publishedAt) || other.publishedAt == publishedAt)&&(identical(other.rating, rating) || other.rating == rating)&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other.serviceNames, _serviceNames)&&const DeepCollectionEquality().equals(other.highlights, _highlights)&&(identical(other.body, body) || other.body == body)&&const DeepCollectionEquality().equals(other.photos, _photos)&&(identical(other.takenDownReason, takenDownReason) || other.takenDownReason == takenDownReason)&&(identical(other.reply, reply) || other.reply == reply)&&(identical(other.report, report) || other.report == report)&&(identical(other.authorAccountDeleted, authorAccountDeleted) || other.authorAccountDeleted == authorAccountDeleted));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,authorName,initials,publishedAt,rating,status,const DeepCollectionEquality().hash(_serviceNames),const DeepCollectionEquality().hash(_highlights),body,const DeepCollectionEquality().hash(_photos),takenDownReason,reply,report,authorAccountDeleted);
}

@override
String toString() {
    return 'SalonReview(id: $id, authorName: $authorName, initials: $initials, publishedAt: $publishedAt, rating: $rating, status: $status, serviceNames: $serviceNames, highlights: $highlights, body: $body, photos: $photos, takenDownReason: $takenDownReason, reply: $reply, report: $report, authorAccountDeleted: $authorAccountDeleted)';
}


}

/// @nodoc
abstract mixin class _$SalonReviewCopyWith<$Res> implements $SalonReviewCopyWith<$Res> {
  factory _$SalonReviewCopyWith(_SalonReview value, $Res Function(_SalonReview) _then) = __$SalonReviewCopyWithImpl;
@override @useResult
$Res call({
 String id, String authorName, String initials, DateTime publishedAt, int rating, SalonReviewStatus status, List<String> serviceNames, List<ReviewHighlight> highlights, String? body, List<ReviewPhoto> photos, String? takenDownReason, ReviewReply? reply, ReviewReport? report, bool authorAccountDeleted
});


@override $ReviewReplyCopyWith<$Res>? get reply;@override $ReviewReportCopyWith<$Res>? get report;

}
/// @nodoc
class __$SalonReviewCopyWithImpl<$Res>
    implements _$SalonReviewCopyWith<$Res> {
  __$SalonReviewCopyWithImpl(this._self, this._then);

  final _SalonReview _self;
  final $Res Function(_SalonReview) _then;

/// Create a copy of SalonReview
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? authorName = null,Object? initials = null,Object? publishedAt = null,Object? rating = null,Object? status = null,Object? serviceNames = null,Object? highlights = null,Object? body = freezed,Object? photos = null,Object? takenDownReason = freezed,Object? reply = freezed,Object? report = freezed,Object? authorAccountDeleted = null,}) {
  return _then(_SalonReview(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,authorName: null == authorName ? _self.authorName : authorName // ignore: cast_nullable_to_non_nullable
as String,initials: null == initials ? _self.initials : initials // ignore: cast_nullable_to_non_nullable
as String,publishedAt: null == publishedAt ? _self.publishedAt : publishedAt // ignore: cast_nullable_to_non_nullable
as DateTime,rating: null == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as SalonReviewStatus,serviceNames: null == serviceNames ? _self._serviceNames : serviceNames // ignore: cast_nullable_to_non_nullable
as List<String>,highlights: null == highlights ? _self._highlights : highlights // ignore: cast_nullable_to_non_nullable
as List<ReviewHighlight>,body: freezed == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String?,photos: null == photos ? _self._photos : photos // ignore: cast_nullable_to_non_nullable
as List<ReviewPhoto>,takenDownReason: freezed == takenDownReason ? _self.takenDownReason : takenDownReason // ignore: cast_nullable_to_non_nullable
as String?,reply: freezed == reply ? _self.reply : reply // ignore: cast_nullable_to_non_nullable
as ReviewReply?,report: freezed == report ? _self.report : report // ignore: cast_nullable_to_non_nullable
as ReviewReport?,authorAccountDeleted: null == authorAccountDeleted ? _self.authorAccountDeleted : authorAccountDeleted // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of SalonReview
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
}/// Create a copy of SalonReview
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ReviewReportCopyWith<$Res>? get report {
    if (_self.report == null) {
    return null;
  }

  return $ReviewReportCopyWith<$Res>(_self.report!, (value) {
    return _then(_self.copyWith(report: value));
  });
}
}

// dart format on
