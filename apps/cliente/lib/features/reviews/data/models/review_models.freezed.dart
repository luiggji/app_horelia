// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'review_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ReviewPhotoDto {

 String get path; int get width; int get height; String? get id; String? get smallPath; bool get takenDown;
/// Create a copy of ReviewPhotoDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReviewPhotoDtoCopyWith<ReviewPhotoDto> get copyWith => _$ReviewPhotoDtoCopyWithImpl<ReviewPhotoDto>(this as ReviewPhotoDto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ReviewPhotoDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReviewPhotoDto&&(identical(other.path, _this.path) || other.path == _this.path)&&(identical(other.width, _this.width) || other.width == _this.width)&&(identical(other.height, _this.height) || other.height == _this.height)&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.smallPath, _this.smallPath) || other.smallPath == _this.smallPath)&&(identical(other.takenDown, _this.takenDown) || other.takenDown == _this.takenDown));
}


@override
int get hashCode {
  final _this = this as ReviewPhotoDto;
  return Object.hash(runtimeType,_this.path,_this.width,_this.height,_this.id,_this.smallPath,_this.takenDown);
}

@override
String toString() {
  final _this = this as ReviewPhotoDto;
  return 'ReviewPhotoDto(path: ${_this.path}, width: ${_this.width}, height: ${_this.height}, id: ${_this.id}, smallPath: ${_this.smallPath}, takenDown: ${_this.takenDown})';
}


}

/// @nodoc
abstract mixin class $ReviewPhotoDtoCopyWith<$Res>  {
  factory $ReviewPhotoDtoCopyWith(ReviewPhotoDto value, $Res Function(ReviewPhotoDto) _then) = _$ReviewPhotoDtoCopyWithImpl;
@useResult
$Res call({
 String path, int width, int height, String? id, String? smallPath, bool takenDown
});




}
/// @nodoc
class _$ReviewPhotoDtoCopyWithImpl<$Res>
    implements $ReviewPhotoDtoCopyWith<$Res> {
  _$ReviewPhotoDtoCopyWithImpl(this._self, this._then);

  final ReviewPhotoDto _self;
  final $Res Function(ReviewPhotoDto) _then;

/// Create a copy of ReviewPhotoDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? path = null,Object? width = null,Object? height = null,Object? id = freezed,Object? smallPath = freezed,Object? takenDown = null,}) {
  return _then(ReviewPhotoDto(
path: null == path ? _self.path : path // ignore: cast_nullable_to_non_nullable
as String,width: null == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as int,height: null == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as int,id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,smallPath: freezed == smallPath ? _self.smallPath : smallPath // ignore: cast_nullable_to_non_nullable
as String?,takenDown: null == takenDown ? _self.takenDown : takenDown // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [ReviewPhotoDto].
extension ReviewPhotoDtoPatterns on ReviewPhotoDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ReviewPhotoDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReviewPhotoDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ReviewPhotoDto value)  $default,){
final _that = this;
switch (_that) {
case _ReviewPhotoDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ReviewPhotoDto value)?  $default,){
final _that = this;
switch (_that) {
case _ReviewPhotoDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String path,  int width,  int height,  String? id,  String? smallPath,  bool takenDown)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ReviewPhotoDto() when $default != null:
return $default(_that.path,_that.width,_that.height,_that.id,_that.smallPath,_that.takenDown);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String path,  int width,  int height,  String? id,  String? smallPath,  bool takenDown)  $default,) {final _that = this;
switch (_that) {
case _ReviewPhotoDto():
return $default(_that.path,_that.width,_that.height,_that.id,_that.smallPath,_that.takenDown);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String path,  int width,  int height,  String? id,  String? smallPath,  bool takenDown)?  $default,) {final _that = this;
switch (_that) {
case _ReviewPhotoDto() when $default != null:
return $default(_that.path,_that.width,_that.height,_that.id,_that.smallPath,_that.takenDown);case _:
  return null;

}
}

}

/// @nodoc


class _ReviewPhotoDto implements ReviewPhotoDto {
  const _ReviewPhotoDto({required this.path, required this.width, required this.height, this.id, this.smallPath, this.takenDown = false});
  

@override final  String path;
@override final  int width;
@override final  int height;
@override final  String? id;
@override final  String? smallPath;
@override@JsonKey() final  bool takenDown;

/// Create a copy of ReviewPhotoDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReviewPhotoDtoCopyWith<_ReviewPhotoDto> get copyWith => __$ReviewPhotoDtoCopyWithImpl<_ReviewPhotoDto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReviewPhotoDto&&(identical(other.path, path) || other.path == path)&&(identical(other.width, width) || other.width == width)&&(identical(other.height, height) || other.height == height)&&(identical(other.id, id) || other.id == id)&&(identical(other.smallPath, smallPath) || other.smallPath == smallPath)&&(identical(other.takenDown, takenDown) || other.takenDown == takenDown));
}


@override
int get hashCode {
    return Object.hash(runtimeType,path,width,height,id,smallPath,takenDown);
}

@override
String toString() {
    return 'ReviewPhotoDto(path: $path, width: $width, height: $height, id: $id, smallPath: $smallPath, takenDown: $takenDown)';
}


}

/// @nodoc
abstract mixin class _$ReviewPhotoDtoCopyWith<$Res> implements $ReviewPhotoDtoCopyWith<$Res> {
  factory _$ReviewPhotoDtoCopyWith(_ReviewPhotoDto value, $Res Function(_ReviewPhotoDto) _then) = __$ReviewPhotoDtoCopyWithImpl;
@override @useResult
$Res call({
 String path, int width, int height, String? id, String? smallPath, bool takenDown
});




}
/// @nodoc
class __$ReviewPhotoDtoCopyWithImpl<$Res>
    implements _$ReviewPhotoDtoCopyWith<$Res> {
  __$ReviewPhotoDtoCopyWithImpl(this._self, this._then);

  final _ReviewPhotoDto _self;
  final $Res Function(_ReviewPhotoDto) _then;

/// Create a copy of ReviewPhotoDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? path = null,Object? width = null,Object? height = null,Object? id = freezed,Object? smallPath = freezed,Object? takenDown = null,}) {
  return _then(_ReviewPhotoDto(
path: null == path ? _self.path : path // ignore: cast_nullable_to_non_nullable
as String,width: null == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as int,height: null == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as int,id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,smallPath: freezed == smallPath ? _self.smallPath : smallPath // ignore: cast_nullable_to_non_nullable
as String?,takenDown: null == takenDown ? _self.takenDown : takenDown // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
mixin _$ReviewReplyDto {

 String get body; String get establishmentName; DateTime get updatedAt; bool get edited;
/// Create a copy of ReviewReplyDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReviewReplyDtoCopyWith<ReviewReplyDto> get copyWith => _$ReviewReplyDtoCopyWithImpl<ReviewReplyDto>(this as ReviewReplyDto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ReviewReplyDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReviewReplyDto&&(identical(other.body, _this.body) || other.body == _this.body)&&(identical(other.establishmentName, _this.establishmentName) || other.establishmentName == _this.establishmentName)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.edited, _this.edited) || other.edited == _this.edited));
}


@override
int get hashCode {
  final _this = this as ReviewReplyDto;
  return Object.hash(runtimeType,_this.body,_this.establishmentName,_this.updatedAt,_this.edited);
}

@override
String toString() {
  final _this = this as ReviewReplyDto;
  return 'ReviewReplyDto(body: ${_this.body}, establishmentName: ${_this.establishmentName}, updatedAt: ${_this.updatedAt}, edited: ${_this.edited})';
}


}

/// @nodoc
abstract mixin class $ReviewReplyDtoCopyWith<$Res>  {
  factory $ReviewReplyDtoCopyWith(ReviewReplyDto value, $Res Function(ReviewReplyDto) _then) = _$ReviewReplyDtoCopyWithImpl;
@useResult
$Res call({
 String body, String establishmentName, DateTime updatedAt, bool edited
});




}
/// @nodoc
class _$ReviewReplyDtoCopyWithImpl<$Res>
    implements $ReviewReplyDtoCopyWith<$Res> {
  _$ReviewReplyDtoCopyWithImpl(this._self, this._then);

  final ReviewReplyDto _self;
  final $Res Function(ReviewReplyDto) _then;

/// Create a copy of ReviewReplyDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? body = null,Object? establishmentName = null,Object? updatedAt = null,Object? edited = null,}) {
  return _then(ReviewReplyDto(
body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String,establishmentName: null == establishmentName ? _self.establishmentName : establishmentName // ignore: cast_nullable_to_non_nullable
as String,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,edited: null == edited ? _self.edited : edited // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [ReviewReplyDto].
extension ReviewReplyDtoPatterns on ReviewReplyDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ReviewReplyDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReviewReplyDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ReviewReplyDto value)  $default,){
final _that = this;
switch (_that) {
case _ReviewReplyDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ReviewReplyDto value)?  $default,){
final _that = this;
switch (_that) {
case _ReviewReplyDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String body,  String establishmentName,  DateTime updatedAt,  bool edited)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ReviewReplyDto() when $default != null:
return $default(_that.body,_that.establishmentName,_that.updatedAt,_that.edited);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String body,  String establishmentName,  DateTime updatedAt,  bool edited)  $default,) {final _that = this;
switch (_that) {
case _ReviewReplyDto():
return $default(_that.body,_that.establishmentName,_that.updatedAt,_that.edited);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String body,  String establishmentName,  DateTime updatedAt,  bool edited)?  $default,) {final _that = this;
switch (_that) {
case _ReviewReplyDto() when $default != null:
return $default(_that.body,_that.establishmentName,_that.updatedAt,_that.edited);case _:
  return null;

}
}

}

/// @nodoc


class _ReviewReplyDto implements ReviewReplyDto {
  const _ReviewReplyDto({required this.body, required this.establishmentName, required this.updatedAt, this.edited = false});
  

@override final  String body;
@override final  String establishmentName;
@override final  DateTime updatedAt;
@override@JsonKey() final  bool edited;

/// Create a copy of ReviewReplyDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReviewReplyDtoCopyWith<_ReviewReplyDto> get copyWith => __$ReviewReplyDtoCopyWithImpl<_ReviewReplyDto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReviewReplyDto&&(identical(other.body, body) || other.body == body)&&(identical(other.establishmentName, establishmentName) || other.establishmentName == establishmentName)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.edited, edited) || other.edited == edited));
}


@override
int get hashCode {
    return Object.hash(runtimeType,body,establishmentName,updatedAt,edited);
}

@override
String toString() {
    return 'ReviewReplyDto(body: $body, establishmentName: $establishmentName, updatedAt: $updatedAt, edited: $edited)';
}


}

/// @nodoc
abstract mixin class _$ReviewReplyDtoCopyWith<$Res> implements $ReviewReplyDtoCopyWith<$Res> {
  factory _$ReviewReplyDtoCopyWith(_ReviewReplyDto value, $Res Function(_ReviewReplyDto) _then) = __$ReviewReplyDtoCopyWithImpl;
@override @useResult
$Res call({
 String body, String establishmentName, DateTime updatedAt, bool edited
});




}
/// @nodoc
class __$ReviewReplyDtoCopyWithImpl<$Res>
    implements _$ReviewReplyDtoCopyWith<$Res> {
  __$ReviewReplyDtoCopyWithImpl(this._self, this._then);

  final _ReviewReplyDto _self;
  final $Res Function(_ReviewReplyDto) _then;

/// Create a copy of ReviewReplyDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? body = null,Object? establishmentName = null,Object? updatedAt = null,Object? edited = null,}) {
  return _then(_ReviewReplyDto(
body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String,establishmentName: null == establishmentName ? _self.establishmentName : establishmentName // ignore: cast_nullable_to_non_nullable
as String,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,edited: null == edited ? _self.edited : edited // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
mixin _$AuthorReviewDto {

 String get id; String get appointmentId;/// `published`, `replaced`, `cancelled_no_show` or `taken_down`.
 String get status; int get rating; String get authorName; DateTime get publishedAt; List<String> get highlights; List<String> get serviceNames; List<ReviewPhotoDto> get photos; String? get body; String? get replacedReviewId; String? get takenDownReason; DateTime? get replacedByPublishedAt; ReviewReplyDto? get reply; bool get storePromptEligible;
/// Create a copy of AuthorReviewDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuthorReviewDtoCopyWith<AuthorReviewDto> get copyWith => _$AuthorReviewDtoCopyWithImpl<AuthorReviewDto>(this as AuthorReviewDto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AuthorReviewDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthorReviewDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.appointmentId, _this.appointmentId) || other.appointmentId == _this.appointmentId)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.rating, _this.rating) || other.rating == _this.rating)&&(identical(other.authorName, _this.authorName) || other.authorName == _this.authorName)&&(identical(other.publishedAt, _this.publishedAt) || other.publishedAt == _this.publishedAt)&&const DeepCollectionEquality().equals(other.highlights, _this.highlights)&&const DeepCollectionEquality().equals(other.serviceNames, _this.serviceNames)&&const DeepCollectionEquality().equals(other.photos, _this.photos)&&(identical(other.body, _this.body) || other.body == _this.body)&&(identical(other.replacedReviewId, _this.replacedReviewId) || other.replacedReviewId == _this.replacedReviewId)&&(identical(other.takenDownReason, _this.takenDownReason) || other.takenDownReason == _this.takenDownReason)&&(identical(other.replacedByPublishedAt, _this.replacedByPublishedAt) || other.replacedByPublishedAt == _this.replacedByPublishedAt)&&(identical(other.reply, _this.reply) || other.reply == _this.reply)&&(identical(other.storePromptEligible, _this.storePromptEligible) || other.storePromptEligible == _this.storePromptEligible));
}


@override
int get hashCode {
  final _this = this as AuthorReviewDto;
  return Object.hash(runtimeType,_this.id,_this.appointmentId,_this.status,_this.rating,_this.authorName,_this.publishedAt,const DeepCollectionEquality().hash(_this.highlights),const DeepCollectionEquality().hash(_this.serviceNames),const DeepCollectionEquality().hash(_this.photos),_this.body,_this.replacedReviewId,_this.takenDownReason,_this.replacedByPublishedAt,_this.reply,_this.storePromptEligible);
}

@override
String toString() {
  final _this = this as AuthorReviewDto;
  return 'AuthorReviewDto(id: ${_this.id}, appointmentId: ${_this.appointmentId}, status: ${_this.status}, rating: ${_this.rating}, authorName: ${_this.authorName}, publishedAt: ${_this.publishedAt}, highlights: ${_this.highlights}, serviceNames: ${_this.serviceNames}, photos: ${_this.photos}, body: ${_this.body}, replacedReviewId: ${_this.replacedReviewId}, takenDownReason: ${_this.takenDownReason}, replacedByPublishedAt: ${_this.replacedByPublishedAt}, reply: ${_this.reply}, storePromptEligible: ${_this.storePromptEligible})';
}


}

/// @nodoc
abstract mixin class $AuthorReviewDtoCopyWith<$Res>  {
  factory $AuthorReviewDtoCopyWith(AuthorReviewDto value, $Res Function(AuthorReviewDto) _then) = _$AuthorReviewDtoCopyWithImpl;
@useResult
$Res call({
 String id, String appointmentId, String status, int rating, String authorName, DateTime publishedAt, List<String> highlights, List<String> serviceNames, List<ReviewPhotoDto> photos, String? body, String? replacedReviewId, String? takenDownReason, DateTime? replacedByPublishedAt, ReviewReplyDto? reply, bool storePromptEligible
});


$ReviewReplyDtoCopyWith<$Res>? get reply;

}
/// @nodoc
class _$AuthorReviewDtoCopyWithImpl<$Res>
    implements $AuthorReviewDtoCopyWith<$Res> {
  _$AuthorReviewDtoCopyWithImpl(this._self, this._then);

  final AuthorReviewDto _self;
  final $Res Function(AuthorReviewDto) _then;

/// Create a copy of AuthorReviewDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? appointmentId = null,Object? status = null,Object? rating = null,Object? authorName = null,Object? publishedAt = null,Object? highlights = null,Object? serviceNames = null,Object? photos = null,Object? body = freezed,Object? replacedReviewId = freezed,Object? takenDownReason = freezed,Object? replacedByPublishedAt = freezed,Object? reply = freezed,Object? storePromptEligible = null,}) {
  return _then(AuthorReviewDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,appointmentId: null == appointmentId ? _self.appointmentId : appointmentId // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,rating: null == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as int,authorName: null == authorName ? _self.authorName : authorName // ignore: cast_nullable_to_non_nullable
as String,publishedAt: null == publishedAt ? _self.publishedAt : publishedAt // ignore: cast_nullable_to_non_nullable
as DateTime,highlights: null == highlights ? _self.highlights : highlights // ignore: cast_nullable_to_non_nullable
as List<String>,serviceNames: null == serviceNames ? _self.serviceNames : serviceNames // ignore: cast_nullable_to_non_nullable
as List<String>,photos: null == photos ? _self.photos : photos // ignore: cast_nullable_to_non_nullable
as List<ReviewPhotoDto>,body: freezed == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String?,replacedReviewId: freezed == replacedReviewId ? _self.replacedReviewId : replacedReviewId // ignore: cast_nullable_to_non_nullable
as String?,takenDownReason: freezed == takenDownReason ? _self.takenDownReason : takenDownReason // ignore: cast_nullable_to_non_nullable
as String?,replacedByPublishedAt: freezed == replacedByPublishedAt ? _self.replacedByPublishedAt : replacedByPublishedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,reply: freezed == reply ? _self.reply : reply // ignore: cast_nullable_to_non_nullable
as ReviewReplyDto?,storePromptEligible: null == storePromptEligible ? _self.storePromptEligible : storePromptEligible // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of AuthorReviewDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ReviewReplyDtoCopyWith<$Res>? get reply {
    if (_self.reply == null) {
    return null;
  }

  return $ReviewReplyDtoCopyWith<$Res>(_self.reply!, (value) {
    return _then(_self.copyWith(reply: value));
  });
}
}


/// Adds pattern-matching-related methods to [AuthorReviewDto].
extension AuthorReviewDtoPatterns on AuthorReviewDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AuthorReviewDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AuthorReviewDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AuthorReviewDto value)  $default,){
final _that = this;
switch (_that) {
case _AuthorReviewDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AuthorReviewDto value)?  $default,){
final _that = this;
switch (_that) {
case _AuthorReviewDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String appointmentId,  String status,  int rating,  String authorName,  DateTime publishedAt,  List<String> highlights,  List<String> serviceNames,  List<ReviewPhotoDto> photos,  String? body,  String? replacedReviewId,  String? takenDownReason,  DateTime? replacedByPublishedAt,  ReviewReplyDto? reply,  bool storePromptEligible)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AuthorReviewDto() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String appointmentId,  String status,  int rating,  String authorName,  DateTime publishedAt,  List<String> highlights,  List<String> serviceNames,  List<ReviewPhotoDto> photos,  String? body,  String? replacedReviewId,  String? takenDownReason,  DateTime? replacedByPublishedAt,  ReviewReplyDto? reply,  bool storePromptEligible)  $default,) {final _that = this;
switch (_that) {
case _AuthorReviewDto():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String appointmentId,  String status,  int rating,  String authorName,  DateTime publishedAt,  List<String> highlights,  List<String> serviceNames,  List<ReviewPhotoDto> photos,  String? body,  String? replacedReviewId,  String? takenDownReason,  DateTime? replacedByPublishedAt,  ReviewReplyDto? reply,  bool storePromptEligible)?  $default,) {final _that = this;
switch (_that) {
case _AuthorReviewDto() when $default != null:
return $default(_that.id,_that.appointmentId,_that.status,_that.rating,_that.authorName,_that.publishedAt,_that.highlights,_that.serviceNames,_that.photos,_that.body,_that.replacedReviewId,_that.takenDownReason,_that.replacedByPublishedAt,_that.reply,_that.storePromptEligible);case _:
  return null;

}
}

}

/// @nodoc


class _AuthorReviewDto implements AuthorReviewDto {
  const _AuthorReviewDto({required this.id, required this.appointmentId, required this.status, required this.rating, required this.authorName, required this.publishedAt,  List<String> highlights = const <String>[],  List<String> serviceNames = const <String>[],  List<ReviewPhotoDto> photos = const <ReviewPhotoDto>[], this.body, this.replacedReviewId, this.takenDownReason, this.replacedByPublishedAt, this.reply, this.storePromptEligible = false}): _highlights = highlights,_serviceNames = serviceNames,_photos = photos;
  

@override final  String id;
@override final  String appointmentId;
/// `published`, `replaced`, `cancelled_no_show` or `taken_down`.
@override final  String status;
@override final  int rating;
@override final  String authorName;
@override final  DateTime publishedAt;
 final  List<String> _highlights;
@override@JsonKey() List<String> get highlights {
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

 final  List<ReviewPhotoDto> _photos;
@override@JsonKey() List<ReviewPhotoDto> get photos {
  if (_photos is EqualUnmodifiableListView) return _photos;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_photos);
}

@override final  String? body;
@override final  String? replacedReviewId;
@override final  String? takenDownReason;
@override final  DateTime? replacedByPublishedAt;
@override final  ReviewReplyDto? reply;
@override@JsonKey() final  bool storePromptEligible;

/// Create a copy of AuthorReviewDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AuthorReviewDtoCopyWith<_AuthorReviewDto> get copyWith => __$AuthorReviewDtoCopyWithImpl<_AuthorReviewDto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AuthorReviewDto&&(identical(other.id, id) || other.id == id)&&(identical(other.appointmentId, appointmentId) || other.appointmentId == appointmentId)&&(identical(other.status, status) || other.status == status)&&(identical(other.rating, rating) || other.rating == rating)&&(identical(other.authorName, authorName) || other.authorName == authorName)&&(identical(other.publishedAt, publishedAt) || other.publishedAt == publishedAt)&&const DeepCollectionEquality().equals(other.highlights, _highlights)&&const DeepCollectionEquality().equals(other.serviceNames, _serviceNames)&&const DeepCollectionEquality().equals(other.photos, _photos)&&(identical(other.body, body) || other.body == body)&&(identical(other.replacedReviewId, replacedReviewId) || other.replacedReviewId == replacedReviewId)&&(identical(other.takenDownReason, takenDownReason) || other.takenDownReason == takenDownReason)&&(identical(other.replacedByPublishedAt, replacedByPublishedAt) || other.replacedByPublishedAt == replacedByPublishedAt)&&(identical(other.reply, reply) || other.reply == reply)&&(identical(other.storePromptEligible, storePromptEligible) || other.storePromptEligible == storePromptEligible));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,appointmentId,status,rating,authorName,publishedAt,const DeepCollectionEquality().hash(_highlights),const DeepCollectionEquality().hash(_serviceNames),const DeepCollectionEquality().hash(_photos),body,replacedReviewId,takenDownReason,replacedByPublishedAt,reply,storePromptEligible);
}

@override
String toString() {
    return 'AuthorReviewDto(id: $id, appointmentId: $appointmentId, status: $status, rating: $rating, authorName: $authorName, publishedAt: $publishedAt, highlights: $highlights, serviceNames: $serviceNames, photos: $photos, body: $body, replacedReviewId: $replacedReviewId, takenDownReason: $takenDownReason, replacedByPublishedAt: $replacedByPublishedAt, reply: $reply, storePromptEligible: $storePromptEligible)';
}


}

/// @nodoc
abstract mixin class _$AuthorReviewDtoCopyWith<$Res> implements $AuthorReviewDtoCopyWith<$Res> {
  factory _$AuthorReviewDtoCopyWith(_AuthorReviewDto value, $Res Function(_AuthorReviewDto) _then) = __$AuthorReviewDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String appointmentId, String status, int rating, String authorName, DateTime publishedAt, List<String> highlights, List<String> serviceNames, List<ReviewPhotoDto> photos, String? body, String? replacedReviewId, String? takenDownReason, DateTime? replacedByPublishedAt, ReviewReplyDto? reply, bool storePromptEligible
});


@override $ReviewReplyDtoCopyWith<$Res>? get reply;

}
/// @nodoc
class __$AuthorReviewDtoCopyWithImpl<$Res>
    implements _$AuthorReviewDtoCopyWith<$Res> {
  __$AuthorReviewDtoCopyWithImpl(this._self, this._then);

  final _AuthorReviewDto _self;
  final $Res Function(_AuthorReviewDto) _then;

/// Create a copy of AuthorReviewDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? appointmentId = null,Object? status = null,Object? rating = null,Object? authorName = null,Object? publishedAt = null,Object? highlights = null,Object? serviceNames = null,Object? photos = null,Object? body = freezed,Object? replacedReviewId = freezed,Object? takenDownReason = freezed,Object? replacedByPublishedAt = freezed,Object? reply = freezed,Object? storePromptEligible = null,}) {
  return _then(_AuthorReviewDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,appointmentId: null == appointmentId ? _self.appointmentId : appointmentId // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,rating: null == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as int,authorName: null == authorName ? _self.authorName : authorName // ignore: cast_nullable_to_non_nullable
as String,publishedAt: null == publishedAt ? _self.publishedAt : publishedAt // ignore: cast_nullable_to_non_nullable
as DateTime,highlights: null == highlights ? _self._highlights : highlights // ignore: cast_nullable_to_non_nullable
as List<String>,serviceNames: null == serviceNames ? _self._serviceNames : serviceNames // ignore: cast_nullable_to_non_nullable
as List<String>,photos: null == photos ? _self._photos : photos // ignore: cast_nullable_to_non_nullable
as List<ReviewPhotoDto>,body: freezed == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String?,replacedReviewId: freezed == replacedReviewId ? _self.replacedReviewId : replacedReviewId // ignore: cast_nullable_to_non_nullable
as String?,takenDownReason: freezed == takenDownReason ? _self.takenDownReason : takenDownReason // ignore: cast_nullable_to_non_nullable
as String?,replacedByPublishedAt: freezed == replacedByPublishedAt ? _self.replacedByPublishedAt : replacedByPublishedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,reply: freezed == reply ? _self.reply : reply // ignore: cast_nullable_to_non_nullable
as ReviewReplyDto?,storePromptEligible: null == storePromptEligible ? _self.storePromptEligible : storePromptEligible // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of AuthorReviewDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ReviewReplyDtoCopyWith<$Res>? get reply {
    if (_self.reply == null) {
    return null;
  }

  return $ReviewReplyDtoCopyWith<$Res>(_self.reply!, (value) {
    return _then(_self.copyWith(reply: value));
  });
}
}

/// @nodoc
mixin _$ReviewPlaceDto {

 String get id; String get slug; String get name; String get initials;/// The IANA zone of the place.
 String get timezone;/// `#RRGGBB`.
 String? get accentColor;/// The small version of the logo in the bucket of the catalog, or the
/// large one when it has none.
 String? get logoPath;
/// Create a copy of ReviewPlaceDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReviewPlaceDtoCopyWith<ReviewPlaceDto> get copyWith => _$ReviewPlaceDtoCopyWithImpl<ReviewPlaceDto>(this as ReviewPlaceDto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ReviewPlaceDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReviewPlaceDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.slug, _this.slug) || other.slug == _this.slug)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.initials, _this.initials) || other.initials == _this.initials)&&(identical(other.timezone, _this.timezone) || other.timezone == _this.timezone)&&(identical(other.accentColor, _this.accentColor) || other.accentColor == _this.accentColor)&&(identical(other.logoPath, _this.logoPath) || other.logoPath == _this.logoPath));
}


@override
int get hashCode {
  final _this = this as ReviewPlaceDto;
  return Object.hash(runtimeType,_this.id,_this.slug,_this.name,_this.initials,_this.timezone,_this.accentColor,_this.logoPath);
}

@override
String toString() {
  final _this = this as ReviewPlaceDto;
  return 'ReviewPlaceDto(id: ${_this.id}, slug: ${_this.slug}, name: ${_this.name}, initials: ${_this.initials}, timezone: ${_this.timezone}, accentColor: ${_this.accentColor}, logoPath: ${_this.logoPath})';
}


}

/// @nodoc
abstract mixin class $ReviewPlaceDtoCopyWith<$Res>  {
  factory $ReviewPlaceDtoCopyWith(ReviewPlaceDto value, $Res Function(ReviewPlaceDto) _then) = _$ReviewPlaceDtoCopyWithImpl;
@useResult
$Res call({
 String id, String slug, String name, String initials, String timezone, String? accentColor, String? logoPath
});




}
/// @nodoc
class _$ReviewPlaceDtoCopyWithImpl<$Res>
    implements $ReviewPlaceDtoCopyWith<$Res> {
  _$ReviewPlaceDtoCopyWithImpl(this._self, this._then);

  final ReviewPlaceDto _self;
  final $Res Function(ReviewPlaceDto) _then;

/// Create a copy of ReviewPlaceDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? slug = null,Object? name = null,Object? initials = null,Object? timezone = null,Object? accentColor = freezed,Object? logoPath = freezed,}) {
  return _then(ReviewPlaceDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,initials: null == initials ? _self.initials : initials // ignore: cast_nullable_to_non_nullable
as String,timezone: null == timezone ? _self.timezone : timezone // ignore: cast_nullable_to_non_nullable
as String,accentColor: freezed == accentColor ? _self.accentColor : accentColor // ignore: cast_nullable_to_non_nullable
as String?,logoPath: freezed == logoPath ? _self.logoPath : logoPath // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ReviewPlaceDto].
extension ReviewPlaceDtoPatterns on ReviewPlaceDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ReviewPlaceDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReviewPlaceDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ReviewPlaceDto value)  $default,){
final _that = this;
switch (_that) {
case _ReviewPlaceDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ReviewPlaceDto value)?  $default,){
final _that = this;
switch (_that) {
case _ReviewPlaceDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String slug,  String name,  String initials,  String timezone,  String? accentColor,  String? logoPath)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ReviewPlaceDto() when $default != null:
return $default(_that.id,_that.slug,_that.name,_that.initials,_that.timezone,_that.accentColor,_that.logoPath);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String slug,  String name,  String initials,  String timezone,  String? accentColor,  String? logoPath)  $default,) {final _that = this;
switch (_that) {
case _ReviewPlaceDto():
return $default(_that.id,_that.slug,_that.name,_that.initials,_that.timezone,_that.accentColor,_that.logoPath);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String slug,  String name,  String initials,  String timezone,  String? accentColor,  String? logoPath)?  $default,) {final _that = this;
switch (_that) {
case _ReviewPlaceDto() when $default != null:
return $default(_that.id,_that.slug,_that.name,_that.initials,_that.timezone,_that.accentColor,_that.logoPath);case _:
  return null;

}
}

}

/// @nodoc


class _ReviewPlaceDto implements ReviewPlaceDto {
  const _ReviewPlaceDto({required this.id, required this.slug, required this.name, required this.initials, required this.timezone, this.accentColor, this.logoPath});
  

@override final  String id;
@override final  String slug;
@override final  String name;
@override final  String initials;
/// The IANA zone of the place.
@override final  String timezone;
/// `#RRGGBB`.
@override final  String? accentColor;
/// The small version of the logo in the bucket of the catalog, or the
/// large one when it has none.
@override final  String? logoPath;

/// Create a copy of ReviewPlaceDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReviewPlaceDtoCopyWith<_ReviewPlaceDto> get copyWith => __$ReviewPlaceDtoCopyWithImpl<_ReviewPlaceDto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReviewPlaceDto&&(identical(other.id, id) || other.id == id)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.name, name) || other.name == name)&&(identical(other.initials, initials) || other.initials == initials)&&(identical(other.timezone, timezone) || other.timezone == timezone)&&(identical(other.accentColor, accentColor) || other.accentColor == accentColor)&&(identical(other.logoPath, logoPath) || other.logoPath == logoPath));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,slug,name,initials,timezone,accentColor,logoPath);
}

@override
String toString() {
    return 'ReviewPlaceDto(id: $id, slug: $slug, name: $name, initials: $initials, timezone: $timezone, accentColor: $accentColor, logoPath: $logoPath)';
}


}

/// @nodoc
abstract mixin class _$ReviewPlaceDtoCopyWith<$Res> implements $ReviewPlaceDtoCopyWith<$Res> {
  factory _$ReviewPlaceDtoCopyWith(_ReviewPlaceDto value, $Res Function(_ReviewPlaceDto) _then) = __$ReviewPlaceDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String slug, String name, String initials, String timezone, String? accentColor, String? logoPath
});




}
/// @nodoc
class __$ReviewPlaceDtoCopyWithImpl<$Res>
    implements _$ReviewPlaceDtoCopyWith<$Res> {
  __$ReviewPlaceDtoCopyWithImpl(this._self, this._then);

  final _ReviewPlaceDto _self;
  final $Res Function(_ReviewPlaceDto) _then;

/// Create a copy of ReviewPlaceDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? slug = null,Object? name = null,Object? initials = null,Object? timezone = null,Object? accentColor = freezed,Object? logoPath = freezed,}) {
  return _then(_ReviewPlaceDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,initials: null == initials ? _self.initials : initials // ignore: cast_nullable_to_non_nullable
as String,timezone: null == timezone ? _self.timezone : timezone // ignore: cast_nullable_to_non_nullable
as String,accentColor: freezed == accentColor ? _self.accentColor : accentColor // ignore: cast_nullable_to_non_nullable
as String?,logoPath: freezed == logoPath ? _self.logoPath : logoPath // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$ReviewContextDto {

 String get appointmentId;/// `can_review`, `reviewed`, `not_yet`, `not_allowed` or
/// `window_closed`.
 String get state; ReviewPlaceDto get place; List<String> get services; DateTime? get deadline; AuthorReviewDto? get review;
/// Create a copy of ReviewContextDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReviewContextDtoCopyWith<ReviewContextDto> get copyWith => _$ReviewContextDtoCopyWithImpl<ReviewContextDto>(this as ReviewContextDto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ReviewContextDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReviewContextDto&&(identical(other.appointmentId, _this.appointmentId) || other.appointmentId == _this.appointmentId)&&(identical(other.state, _this.state) || other.state == _this.state)&&(identical(other.place, _this.place) || other.place == _this.place)&&const DeepCollectionEquality().equals(other.services, _this.services)&&(identical(other.deadline, _this.deadline) || other.deadline == _this.deadline)&&(identical(other.review, _this.review) || other.review == _this.review));
}


@override
int get hashCode {
  final _this = this as ReviewContextDto;
  return Object.hash(runtimeType,_this.appointmentId,_this.state,_this.place,const DeepCollectionEquality().hash(_this.services),_this.deadline,_this.review);
}

@override
String toString() {
  final _this = this as ReviewContextDto;
  return 'ReviewContextDto(appointmentId: ${_this.appointmentId}, state: ${_this.state}, place: ${_this.place}, services: ${_this.services}, deadline: ${_this.deadline}, review: ${_this.review})';
}


}

/// @nodoc
abstract mixin class $ReviewContextDtoCopyWith<$Res>  {
  factory $ReviewContextDtoCopyWith(ReviewContextDto value, $Res Function(ReviewContextDto) _then) = _$ReviewContextDtoCopyWithImpl;
@useResult
$Res call({
 String appointmentId, String state, ReviewPlaceDto place, List<String> services, DateTime? deadline, AuthorReviewDto? review
});


$ReviewPlaceDtoCopyWith<$Res> get place;$AuthorReviewDtoCopyWith<$Res>? get review;

}
/// @nodoc
class _$ReviewContextDtoCopyWithImpl<$Res>
    implements $ReviewContextDtoCopyWith<$Res> {
  _$ReviewContextDtoCopyWithImpl(this._self, this._then);

  final ReviewContextDto _self;
  final $Res Function(ReviewContextDto) _then;

/// Create a copy of ReviewContextDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? appointmentId = null,Object? state = null,Object? place = null,Object? services = null,Object? deadline = freezed,Object? review = freezed,}) {
  return _then(ReviewContextDto(
appointmentId: null == appointmentId ? _self.appointmentId : appointmentId // ignore: cast_nullable_to_non_nullable
as String,state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as String,place: null == place ? _self.place : place // ignore: cast_nullable_to_non_nullable
as ReviewPlaceDto,services: null == services ? _self.services : services // ignore: cast_nullable_to_non_nullable
as List<String>,deadline: freezed == deadline ? _self.deadline : deadline // ignore: cast_nullable_to_non_nullable
as DateTime?,review: freezed == review ? _self.review : review // ignore: cast_nullable_to_non_nullable
as AuthorReviewDto?,
  ));
}
/// Create a copy of ReviewContextDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ReviewPlaceDtoCopyWith<$Res> get place {
  
  return $ReviewPlaceDtoCopyWith<$Res>(_self.place, (value) {
    return _then(_self.copyWith(place: value));
  });
}/// Create a copy of ReviewContextDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AuthorReviewDtoCopyWith<$Res>? get review {
    if (_self.review == null) {
    return null;
  }

  return $AuthorReviewDtoCopyWith<$Res>(_self.review!, (value) {
    return _then(_self.copyWith(review: value));
  });
}
}


/// Adds pattern-matching-related methods to [ReviewContextDto].
extension ReviewContextDtoPatterns on ReviewContextDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ReviewContextDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReviewContextDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ReviewContextDto value)  $default,){
final _that = this;
switch (_that) {
case _ReviewContextDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ReviewContextDto value)?  $default,){
final _that = this;
switch (_that) {
case _ReviewContextDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String appointmentId,  String state,  ReviewPlaceDto place,  List<String> services,  DateTime? deadline,  AuthorReviewDto? review)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ReviewContextDto() when $default != null:
return $default(_that.appointmentId,_that.state,_that.place,_that.services,_that.deadline,_that.review);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String appointmentId,  String state,  ReviewPlaceDto place,  List<String> services,  DateTime? deadline,  AuthorReviewDto? review)  $default,) {final _that = this;
switch (_that) {
case _ReviewContextDto():
return $default(_that.appointmentId,_that.state,_that.place,_that.services,_that.deadline,_that.review);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String appointmentId,  String state,  ReviewPlaceDto place,  List<String> services,  DateTime? deadline,  AuthorReviewDto? review)?  $default,) {final _that = this;
switch (_that) {
case _ReviewContextDto() when $default != null:
return $default(_that.appointmentId,_that.state,_that.place,_that.services,_that.deadline,_that.review);case _:
  return null;

}
}

}

/// @nodoc


class _ReviewContextDto implements ReviewContextDto {
  const _ReviewContextDto({required this.appointmentId, required this.state, required this.place,  List<String> services = const <String>[], this.deadline, this.review}): _services = services;
  

@override final  String appointmentId;
/// `can_review`, `reviewed`, `not_yet`, `not_allowed` or
/// `window_closed`.
@override final  String state;
@override final  ReviewPlaceDto place;
 final  List<String> _services;
@override@JsonKey() List<String> get services {
  if (_services is EqualUnmodifiableListView) return _services;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_services);
}

@override final  DateTime? deadline;
@override final  AuthorReviewDto? review;

/// Create a copy of ReviewContextDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReviewContextDtoCopyWith<_ReviewContextDto> get copyWith => __$ReviewContextDtoCopyWithImpl<_ReviewContextDto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReviewContextDto&&(identical(other.appointmentId, appointmentId) || other.appointmentId == appointmentId)&&(identical(other.state, state) || other.state == state)&&(identical(other.place, place) || other.place == place)&&const DeepCollectionEquality().equals(other.services, _services)&&(identical(other.deadline, deadline) || other.deadline == deadline)&&(identical(other.review, review) || other.review == review));
}


@override
int get hashCode {
    return Object.hash(runtimeType,appointmentId,state,place,const DeepCollectionEquality().hash(_services),deadline,review);
}

@override
String toString() {
    return 'ReviewContextDto(appointmentId: $appointmentId, state: $state, place: $place, services: $services, deadline: $deadline, review: $review)';
}


}

/// @nodoc
abstract mixin class _$ReviewContextDtoCopyWith<$Res> implements $ReviewContextDtoCopyWith<$Res> {
  factory _$ReviewContextDtoCopyWith(_ReviewContextDto value, $Res Function(_ReviewContextDto) _then) = __$ReviewContextDtoCopyWithImpl;
@override @useResult
$Res call({
 String appointmentId, String state, ReviewPlaceDto place, List<String> services, DateTime? deadline, AuthorReviewDto? review
});


@override $ReviewPlaceDtoCopyWith<$Res> get place;@override $AuthorReviewDtoCopyWith<$Res>? get review;

}
/// @nodoc
class __$ReviewContextDtoCopyWithImpl<$Res>
    implements _$ReviewContextDtoCopyWith<$Res> {
  __$ReviewContextDtoCopyWithImpl(this._self, this._then);

  final _ReviewContextDto _self;
  final $Res Function(_ReviewContextDto) _then;

/// Create a copy of ReviewContextDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? appointmentId = null,Object? state = null,Object? place = null,Object? services = null,Object? deadline = freezed,Object? review = freezed,}) {
  return _then(_ReviewContextDto(
appointmentId: null == appointmentId ? _self.appointmentId : appointmentId // ignore: cast_nullable_to_non_nullable
as String,state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as String,place: null == place ? _self.place : place // ignore: cast_nullable_to_non_nullable
as ReviewPlaceDto,services: null == services ? _self._services : services // ignore: cast_nullable_to_non_nullable
as List<String>,deadline: freezed == deadline ? _self.deadline : deadline // ignore: cast_nullable_to_non_nullable
as DateTime?,review: freezed == review ? _self.review : review // ignore: cast_nullable_to_non_nullable
as AuthorReviewDto?,
  ));
}

/// Create a copy of ReviewContextDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ReviewPlaceDtoCopyWith<$Res> get place {
  
  return $ReviewPlaceDtoCopyWith<$Res>(_self.place, (value) {
    return _then(_self.copyWith(place: value));
  });
}/// Create a copy of ReviewContextDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AuthorReviewDtoCopyWith<$Res>? get review {
    if (_self.review == null) {
    return null;
  }

  return $AuthorReviewDtoCopyWith<$Res>(_self.review!, (value) {
    return _then(_self.copyWith(review: value));
  });
}
}

/// @nodoc
mixin _$DeletedReviewDto {

 String get appointmentId; bool get canReview;
/// Create a copy of DeletedReviewDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DeletedReviewDtoCopyWith<DeletedReviewDto> get copyWith => _$DeletedReviewDtoCopyWithImpl<DeletedReviewDto>(this as DeletedReviewDto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as DeletedReviewDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DeletedReviewDto&&(identical(other.appointmentId, _this.appointmentId) || other.appointmentId == _this.appointmentId)&&(identical(other.canReview, _this.canReview) || other.canReview == _this.canReview));
}


@override
int get hashCode {
  final _this = this as DeletedReviewDto;
  return Object.hash(runtimeType,_this.appointmentId,_this.canReview);
}

@override
String toString() {
  final _this = this as DeletedReviewDto;
  return 'DeletedReviewDto(appointmentId: ${_this.appointmentId}, canReview: ${_this.canReview})';
}


}

/// @nodoc
abstract mixin class $DeletedReviewDtoCopyWith<$Res>  {
  factory $DeletedReviewDtoCopyWith(DeletedReviewDto value, $Res Function(DeletedReviewDto) _then) = _$DeletedReviewDtoCopyWithImpl;
@useResult
$Res call({
 String appointmentId, bool canReview
});




}
/// @nodoc
class _$DeletedReviewDtoCopyWithImpl<$Res>
    implements $DeletedReviewDtoCopyWith<$Res> {
  _$DeletedReviewDtoCopyWithImpl(this._self, this._then);

  final DeletedReviewDto _self;
  final $Res Function(DeletedReviewDto) _then;

/// Create a copy of DeletedReviewDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? appointmentId = null,Object? canReview = null,}) {
  return _then(DeletedReviewDto(
appointmentId: null == appointmentId ? _self.appointmentId : appointmentId // ignore: cast_nullable_to_non_nullable
as String,canReview: null == canReview ? _self.canReview : canReview // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [DeletedReviewDto].
extension DeletedReviewDtoPatterns on DeletedReviewDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DeletedReviewDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DeletedReviewDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DeletedReviewDto value)  $default,){
final _that = this;
switch (_that) {
case _DeletedReviewDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DeletedReviewDto value)?  $default,){
final _that = this;
switch (_that) {
case _DeletedReviewDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String appointmentId,  bool canReview)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DeletedReviewDto() when $default != null:
return $default(_that.appointmentId,_that.canReview);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String appointmentId,  bool canReview)  $default,) {final _that = this;
switch (_that) {
case _DeletedReviewDto():
return $default(_that.appointmentId,_that.canReview);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String appointmentId,  bool canReview)?  $default,) {final _that = this;
switch (_that) {
case _DeletedReviewDto() when $default != null:
return $default(_that.appointmentId,_that.canReview);case _:
  return null;

}
}

}

/// @nodoc


class _DeletedReviewDto implements DeletedReviewDto {
  const _DeletedReviewDto({required this.appointmentId, required this.canReview});
  

@override final  String appointmentId;
@override final  bool canReview;

/// Create a copy of DeletedReviewDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DeletedReviewDtoCopyWith<_DeletedReviewDto> get copyWith => __$DeletedReviewDtoCopyWithImpl<_DeletedReviewDto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DeletedReviewDto&&(identical(other.appointmentId, appointmentId) || other.appointmentId == appointmentId)&&(identical(other.canReview, canReview) || other.canReview == canReview));
}


@override
int get hashCode {
    return Object.hash(runtimeType,appointmentId,canReview);
}

@override
String toString() {
    return 'DeletedReviewDto(appointmentId: $appointmentId, canReview: $canReview)';
}


}

/// @nodoc
abstract mixin class _$DeletedReviewDtoCopyWith<$Res> implements $DeletedReviewDtoCopyWith<$Res> {
  factory _$DeletedReviewDtoCopyWith(_DeletedReviewDto value, $Res Function(_DeletedReviewDto) _then) = __$DeletedReviewDtoCopyWithImpl;
@override @useResult
$Res call({
 String appointmentId, bool canReview
});




}
/// @nodoc
class __$DeletedReviewDtoCopyWithImpl<$Res>
    implements _$DeletedReviewDtoCopyWith<$Res> {
  __$DeletedReviewDtoCopyWithImpl(this._self, this._then);

  final _DeletedReviewDto _self;
  final $Res Function(_DeletedReviewDto) _then;

/// Create a copy of DeletedReviewDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? appointmentId = null,Object? canReview = null,}) {
  return _then(_DeletedReviewDto(
appointmentId: null == appointmentId ? _self.appointmentId : appointmentId // ignore: cast_nullable_to_non_nullable
as String,canReview: null == canReview ? _self.canReview : canReview // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
mixin _$PublicReviewDto {

 String get id; String get authorName; DateTime get publishedAt; int get rating; String? get initials; List<String> get serviceNames; List<String> get highlights; List<ReviewPhotoDto> get photos; String? get body; ReviewReplyDto? get reply;
/// Create a copy of PublicReviewDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PublicReviewDtoCopyWith<PublicReviewDto> get copyWith => _$PublicReviewDtoCopyWithImpl<PublicReviewDto>(this as PublicReviewDto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PublicReviewDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PublicReviewDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.authorName, _this.authorName) || other.authorName == _this.authorName)&&(identical(other.publishedAt, _this.publishedAt) || other.publishedAt == _this.publishedAt)&&(identical(other.rating, _this.rating) || other.rating == _this.rating)&&(identical(other.initials, _this.initials) || other.initials == _this.initials)&&const DeepCollectionEquality().equals(other.serviceNames, _this.serviceNames)&&const DeepCollectionEquality().equals(other.highlights, _this.highlights)&&const DeepCollectionEquality().equals(other.photos, _this.photos)&&(identical(other.body, _this.body) || other.body == _this.body)&&(identical(other.reply, _this.reply) || other.reply == _this.reply));
}


@override
int get hashCode {
  final _this = this as PublicReviewDto;
  return Object.hash(runtimeType,_this.id,_this.authorName,_this.publishedAt,_this.rating,_this.initials,const DeepCollectionEquality().hash(_this.serviceNames),const DeepCollectionEquality().hash(_this.highlights),const DeepCollectionEquality().hash(_this.photos),_this.body,_this.reply);
}

@override
String toString() {
  final _this = this as PublicReviewDto;
  return 'PublicReviewDto(id: ${_this.id}, authorName: ${_this.authorName}, publishedAt: ${_this.publishedAt}, rating: ${_this.rating}, initials: ${_this.initials}, serviceNames: ${_this.serviceNames}, highlights: ${_this.highlights}, photos: ${_this.photos}, body: ${_this.body}, reply: ${_this.reply})';
}


}

/// @nodoc
abstract mixin class $PublicReviewDtoCopyWith<$Res>  {
  factory $PublicReviewDtoCopyWith(PublicReviewDto value, $Res Function(PublicReviewDto) _then) = _$PublicReviewDtoCopyWithImpl;
@useResult
$Res call({
 String id, String authorName, DateTime publishedAt, int rating, String? initials, List<String> serviceNames, List<String> highlights, List<ReviewPhotoDto> photos, String? body, ReviewReplyDto? reply
});


$ReviewReplyDtoCopyWith<$Res>? get reply;

}
/// @nodoc
class _$PublicReviewDtoCopyWithImpl<$Res>
    implements $PublicReviewDtoCopyWith<$Res> {
  _$PublicReviewDtoCopyWithImpl(this._self, this._then);

  final PublicReviewDto _self;
  final $Res Function(PublicReviewDto) _then;

/// Create a copy of PublicReviewDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? authorName = null,Object? publishedAt = null,Object? rating = null,Object? initials = freezed,Object? serviceNames = null,Object? highlights = null,Object? photos = null,Object? body = freezed,Object? reply = freezed,}) {
  return _then(PublicReviewDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,authorName: null == authorName ? _self.authorName : authorName // ignore: cast_nullable_to_non_nullable
as String,publishedAt: null == publishedAt ? _self.publishedAt : publishedAt // ignore: cast_nullable_to_non_nullable
as DateTime,rating: null == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as int,initials: freezed == initials ? _self.initials : initials // ignore: cast_nullable_to_non_nullable
as String?,serviceNames: null == serviceNames ? _self.serviceNames : serviceNames // ignore: cast_nullable_to_non_nullable
as List<String>,highlights: null == highlights ? _self.highlights : highlights // ignore: cast_nullable_to_non_nullable
as List<String>,photos: null == photos ? _self.photos : photos // ignore: cast_nullable_to_non_nullable
as List<ReviewPhotoDto>,body: freezed == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String?,reply: freezed == reply ? _self.reply : reply // ignore: cast_nullable_to_non_nullable
as ReviewReplyDto?,
  ));
}
/// Create a copy of PublicReviewDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ReviewReplyDtoCopyWith<$Res>? get reply {
    if (_self.reply == null) {
    return null;
  }

  return $ReviewReplyDtoCopyWith<$Res>(_self.reply!, (value) {
    return _then(_self.copyWith(reply: value));
  });
}
}


/// Adds pattern-matching-related methods to [PublicReviewDto].
extension PublicReviewDtoPatterns on PublicReviewDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PublicReviewDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PublicReviewDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PublicReviewDto value)  $default,){
final _that = this;
switch (_that) {
case _PublicReviewDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PublicReviewDto value)?  $default,){
final _that = this;
switch (_that) {
case _PublicReviewDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String authorName,  DateTime publishedAt,  int rating,  String? initials,  List<String> serviceNames,  List<String> highlights,  List<ReviewPhotoDto> photos,  String? body,  ReviewReplyDto? reply)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PublicReviewDto() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String authorName,  DateTime publishedAt,  int rating,  String? initials,  List<String> serviceNames,  List<String> highlights,  List<ReviewPhotoDto> photos,  String? body,  ReviewReplyDto? reply)  $default,) {final _that = this;
switch (_that) {
case _PublicReviewDto():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String authorName,  DateTime publishedAt,  int rating,  String? initials,  List<String> serviceNames,  List<String> highlights,  List<ReviewPhotoDto> photos,  String? body,  ReviewReplyDto? reply)?  $default,) {final _that = this;
switch (_that) {
case _PublicReviewDto() when $default != null:
return $default(_that.id,_that.authorName,_that.publishedAt,_that.rating,_that.initials,_that.serviceNames,_that.highlights,_that.photos,_that.body,_that.reply);case _:
  return null;

}
}

}

/// @nodoc


class _PublicReviewDto implements PublicReviewDto {
  const _PublicReviewDto({required this.id, required this.authorName, required this.publishedAt, required this.rating, this.initials,  List<String> serviceNames = const <String>[],  List<String> highlights = const <String>[],  List<ReviewPhotoDto> photos = const <ReviewPhotoDto>[], this.body, this.reply}): _serviceNames = serviceNames,_highlights = highlights,_photos = photos;
  

@override final  String id;
@override final  String authorName;
@override final  DateTime publishedAt;
@override final  int rating;
@override final  String? initials;
 final  List<String> _serviceNames;
@override@JsonKey() List<String> get serviceNames {
  if (_serviceNames is EqualUnmodifiableListView) return _serviceNames;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_serviceNames);
}

 final  List<String> _highlights;
@override@JsonKey() List<String> get highlights {
  if (_highlights is EqualUnmodifiableListView) return _highlights;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_highlights);
}

 final  List<ReviewPhotoDto> _photos;
@override@JsonKey() List<ReviewPhotoDto> get photos {
  if (_photos is EqualUnmodifiableListView) return _photos;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_photos);
}

@override final  String? body;
@override final  ReviewReplyDto? reply;

/// Create a copy of PublicReviewDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PublicReviewDtoCopyWith<_PublicReviewDto> get copyWith => __$PublicReviewDtoCopyWithImpl<_PublicReviewDto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PublicReviewDto&&(identical(other.id, id) || other.id == id)&&(identical(other.authorName, authorName) || other.authorName == authorName)&&(identical(other.publishedAt, publishedAt) || other.publishedAt == publishedAt)&&(identical(other.rating, rating) || other.rating == rating)&&(identical(other.initials, initials) || other.initials == initials)&&const DeepCollectionEquality().equals(other.serviceNames, _serviceNames)&&const DeepCollectionEquality().equals(other.highlights, _highlights)&&const DeepCollectionEquality().equals(other.photos, _photos)&&(identical(other.body, body) || other.body == body)&&(identical(other.reply, reply) || other.reply == reply));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,authorName,publishedAt,rating,initials,const DeepCollectionEquality().hash(_serviceNames),const DeepCollectionEquality().hash(_highlights),const DeepCollectionEquality().hash(_photos),body,reply);
}

@override
String toString() {
    return 'PublicReviewDto(id: $id, authorName: $authorName, publishedAt: $publishedAt, rating: $rating, initials: $initials, serviceNames: $serviceNames, highlights: $highlights, photos: $photos, body: $body, reply: $reply)';
}


}

/// @nodoc
abstract mixin class _$PublicReviewDtoCopyWith<$Res> implements $PublicReviewDtoCopyWith<$Res> {
  factory _$PublicReviewDtoCopyWith(_PublicReviewDto value, $Res Function(_PublicReviewDto) _then) = __$PublicReviewDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String authorName, DateTime publishedAt, int rating, String? initials, List<String> serviceNames, List<String> highlights, List<ReviewPhotoDto> photos, String? body, ReviewReplyDto? reply
});


@override $ReviewReplyDtoCopyWith<$Res>? get reply;

}
/// @nodoc
class __$PublicReviewDtoCopyWithImpl<$Res>
    implements _$PublicReviewDtoCopyWith<$Res> {
  __$PublicReviewDtoCopyWithImpl(this._self, this._then);

  final _PublicReviewDto _self;
  final $Res Function(_PublicReviewDto) _then;

/// Create a copy of PublicReviewDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? authorName = null,Object? publishedAt = null,Object? rating = null,Object? initials = freezed,Object? serviceNames = null,Object? highlights = null,Object? photos = null,Object? body = freezed,Object? reply = freezed,}) {
  return _then(_PublicReviewDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,authorName: null == authorName ? _self.authorName : authorName // ignore: cast_nullable_to_non_nullable
as String,publishedAt: null == publishedAt ? _self.publishedAt : publishedAt // ignore: cast_nullable_to_non_nullable
as DateTime,rating: null == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as int,initials: freezed == initials ? _self.initials : initials // ignore: cast_nullable_to_non_nullable
as String?,serviceNames: null == serviceNames ? _self._serviceNames : serviceNames // ignore: cast_nullable_to_non_nullable
as List<String>,highlights: null == highlights ? _self._highlights : highlights // ignore: cast_nullable_to_non_nullable
as List<String>,photos: null == photos ? _self._photos : photos // ignore: cast_nullable_to_non_nullable
as List<ReviewPhotoDto>,body: freezed == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String?,reply: freezed == reply ? _self.reply : reply // ignore: cast_nullable_to_non_nullable
as ReviewReplyDto?,
  ));
}

/// Create a copy of PublicReviewDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ReviewReplyDtoCopyWith<$Res>? get reply {
    if (_self.reply == null) {
    return null;
  }

  return $ReviewReplyDtoCopyWith<$Res>(_self.reply!, (value) {
    return _then(_self.copyWith(reply: value));
  });
}
}

/// @nodoc
mixin _$HighlightCountDto {

 String get code; int get count;
/// Create a copy of HighlightCountDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HighlightCountDtoCopyWith<HighlightCountDto> get copyWith => _$HighlightCountDtoCopyWithImpl<HighlightCountDto>(this as HighlightCountDto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as HighlightCountDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HighlightCountDto&&(identical(other.code, _this.code) || other.code == _this.code)&&(identical(other.count, _this.count) || other.count == _this.count));
}


@override
int get hashCode {
  final _this = this as HighlightCountDto;
  return Object.hash(runtimeType,_this.code,_this.count);
}

@override
String toString() {
  final _this = this as HighlightCountDto;
  return 'HighlightCountDto(code: ${_this.code}, count: ${_this.count})';
}


}

/// @nodoc
abstract mixin class $HighlightCountDtoCopyWith<$Res>  {
  factory $HighlightCountDtoCopyWith(HighlightCountDto value, $Res Function(HighlightCountDto) _then) = _$HighlightCountDtoCopyWithImpl;
@useResult
$Res call({
 String code, int count
});




}
/// @nodoc
class _$HighlightCountDtoCopyWithImpl<$Res>
    implements $HighlightCountDtoCopyWith<$Res> {
  _$HighlightCountDtoCopyWithImpl(this._self, this._then);

  final HighlightCountDto _self;
  final $Res Function(HighlightCountDto) _then;

/// Create a copy of HighlightCountDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? code = null,Object? count = null,}) {
  return _then(HighlightCountDto(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [HighlightCountDto].
extension HighlightCountDtoPatterns on HighlightCountDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HighlightCountDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HighlightCountDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HighlightCountDto value)  $default,){
final _that = this;
switch (_that) {
case _HighlightCountDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HighlightCountDto value)?  $default,){
final _that = this;
switch (_that) {
case _HighlightCountDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String code,  int count)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HighlightCountDto() when $default != null:
return $default(_that.code,_that.count);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String code,  int count)  $default,) {final _that = this;
switch (_that) {
case _HighlightCountDto():
return $default(_that.code,_that.count);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String code,  int count)?  $default,) {final _that = this;
switch (_that) {
case _HighlightCountDto() when $default != null:
return $default(_that.code,_that.count);case _:
  return null;

}
}

}

/// @nodoc


class _HighlightCountDto implements HighlightCountDto {
  const _HighlightCountDto({required this.code, required this.count});
  

@override final  String code;
@override final  int count;

/// Create a copy of HighlightCountDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HighlightCountDtoCopyWith<_HighlightCountDto> get copyWith => __$HighlightCountDtoCopyWithImpl<_HighlightCountDto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _HighlightCountDto&&(identical(other.code, code) || other.code == code)&&(identical(other.count, count) || other.count == count));
}


@override
int get hashCode {
    return Object.hash(runtimeType,code,count);
}

@override
String toString() {
    return 'HighlightCountDto(code: $code, count: $count)';
}


}

/// @nodoc
abstract mixin class _$HighlightCountDtoCopyWith<$Res> implements $HighlightCountDtoCopyWith<$Res> {
  factory _$HighlightCountDtoCopyWith(_HighlightCountDto value, $Res Function(_HighlightCountDto) _then) = __$HighlightCountDtoCopyWithImpl;
@override @useResult
$Res call({
 String code, int count
});




}
/// @nodoc
class __$HighlightCountDtoCopyWithImpl<$Res>
    implements _$HighlightCountDtoCopyWith<$Res> {
  __$HighlightCountDtoCopyWithImpl(this._self, this._then);

  final _HighlightCountDto _self;
  final $Res Function(_HighlightCountDto) _then;

/// Create a copy of HighlightCountDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? code = null,Object? count = null,}) {
  return _then(_HighlightCountDto(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc
mixin _$RatingSummaryDto {

 int get count; int get totalLive; double? get average; List<int>? get starCounts; List<HighlightCountDto>? get topHighlights;
/// Create a copy of RatingSummaryDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RatingSummaryDtoCopyWith<RatingSummaryDto> get copyWith => _$RatingSummaryDtoCopyWithImpl<RatingSummaryDto>(this as RatingSummaryDto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RatingSummaryDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RatingSummaryDto&&(identical(other.count, _this.count) || other.count == _this.count)&&(identical(other.totalLive, _this.totalLive) || other.totalLive == _this.totalLive)&&(identical(other.average, _this.average) || other.average == _this.average)&&const DeepCollectionEquality().equals(other.starCounts, _this.starCounts)&&const DeepCollectionEquality().equals(other.topHighlights, _this.topHighlights));
}


@override
int get hashCode {
  final _this = this as RatingSummaryDto;
  return Object.hash(runtimeType,_this.count,_this.totalLive,_this.average,const DeepCollectionEquality().hash(_this.starCounts),const DeepCollectionEquality().hash(_this.topHighlights));
}

@override
String toString() {
  final _this = this as RatingSummaryDto;
  return 'RatingSummaryDto(count: ${_this.count}, totalLive: ${_this.totalLive}, average: ${_this.average}, starCounts: ${_this.starCounts}, topHighlights: ${_this.topHighlights})';
}


}

/// @nodoc
abstract mixin class $RatingSummaryDtoCopyWith<$Res>  {
  factory $RatingSummaryDtoCopyWith(RatingSummaryDto value, $Res Function(RatingSummaryDto) _then) = _$RatingSummaryDtoCopyWithImpl;
@useResult
$Res call({
 int count, int totalLive, double? average, List<int>? starCounts, List<HighlightCountDto>? topHighlights
});




}
/// @nodoc
class _$RatingSummaryDtoCopyWithImpl<$Res>
    implements $RatingSummaryDtoCopyWith<$Res> {
  _$RatingSummaryDtoCopyWithImpl(this._self, this._then);

  final RatingSummaryDto _self;
  final $Res Function(RatingSummaryDto) _then;

/// Create a copy of RatingSummaryDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? count = null,Object? totalLive = null,Object? average = freezed,Object? starCounts = freezed,Object? topHighlights = freezed,}) {
  return _then(RatingSummaryDto(
count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,totalLive: null == totalLive ? _self.totalLive : totalLive // ignore: cast_nullable_to_non_nullable
as int,average: freezed == average ? _self.average : average // ignore: cast_nullable_to_non_nullable
as double?,starCounts: freezed == starCounts ? _self.starCounts : starCounts // ignore: cast_nullable_to_non_nullable
as List<int>?,topHighlights: freezed == topHighlights ? _self.topHighlights : topHighlights // ignore: cast_nullable_to_non_nullable
as List<HighlightCountDto>?,
  ));
}

}


/// Adds pattern-matching-related methods to [RatingSummaryDto].
extension RatingSummaryDtoPatterns on RatingSummaryDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RatingSummaryDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RatingSummaryDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RatingSummaryDto value)  $default,){
final _that = this;
switch (_that) {
case _RatingSummaryDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RatingSummaryDto value)?  $default,){
final _that = this;
switch (_that) {
case _RatingSummaryDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int count,  int totalLive,  double? average,  List<int>? starCounts,  List<HighlightCountDto>? topHighlights)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RatingSummaryDto() when $default != null:
return $default(_that.count,_that.totalLive,_that.average,_that.starCounts,_that.topHighlights);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int count,  int totalLive,  double? average,  List<int>? starCounts,  List<HighlightCountDto>? topHighlights)  $default,) {final _that = this;
switch (_that) {
case _RatingSummaryDto():
return $default(_that.count,_that.totalLive,_that.average,_that.starCounts,_that.topHighlights);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int count,  int totalLive,  double? average,  List<int>? starCounts,  List<HighlightCountDto>? topHighlights)?  $default,) {final _that = this;
switch (_that) {
case _RatingSummaryDto() when $default != null:
return $default(_that.count,_that.totalLive,_that.average,_that.starCounts,_that.topHighlights);case _:
  return null;

}
}

}

/// @nodoc


class _RatingSummaryDto implements RatingSummaryDto {
  const _RatingSummaryDto({required this.count, required this.totalLive, this.average,  List<int>? starCounts,  List<HighlightCountDto>? topHighlights}): _starCounts = starCounts,_topHighlights = topHighlights;
  

@override final  int count;
@override final  int totalLive;
@override final  double? average;
 final  List<int>? _starCounts;
@override List<int>? get starCounts {
  final value = _starCounts;
  if (value == null) return null;
  if (_starCounts is EqualUnmodifiableListView) return _starCounts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

 final  List<HighlightCountDto>? _topHighlights;
@override List<HighlightCountDto>? get topHighlights {
  final value = _topHighlights;
  if (value == null) return null;
  if (_topHighlights is EqualUnmodifiableListView) return _topHighlights;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}


/// Create a copy of RatingSummaryDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RatingSummaryDtoCopyWith<_RatingSummaryDto> get copyWith => __$RatingSummaryDtoCopyWithImpl<_RatingSummaryDto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RatingSummaryDto&&(identical(other.count, count) || other.count == count)&&(identical(other.totalLive, totalLive) || other.totalLive == totalLive)&&(identical(other.average, average) || other.average == average)&&const DeepCollectionEquality().equals(other.starCounts, _starCounts)&&const DeepCollectionEquality().equals(other.topHighlights, _topHighlights));
}


@override
int get hashCode {
    return Object.hash(runtimeType,count,totalLive,average,const DeepCollectionEquality().hash(_starCounts),const DeepCollectionEquality().hash(_topHighlights));
}

@override
String toString() {
    return 'RatingSummaryDto(count: $count, totalLive: $totalLive, average: $average, starCounts: $starCounts, topHighlights: $topHighlights)';
}


}

/// @nodoc
abstract mixin class _$RatingSummaryDtoCopyWith<$Res> implements $RatingSummaryDtoCopyWith<$Res> {
  factory _$RatingSummaryDtoCopyWith(_RatingSummaryDto value, $Res Function(_RatingSummaryDto) _then) = __$RatingSummaryDtoCopyWithImpl;
@override @useResult
$Res call({
 int count, int totalLive, double? average, List<int>? starCounts, List<HighlightCountDto>? topHighlights
});




}
/// @nodoc
class __$RatingSummaryDtoCopyWithImpl<$Res>
    implements _$RatingSummaryDtoCopyWith<$Res> {
  __$RatingSummaryDtoCopyWithImpl(this._self, this._then);

  final _RatingSummaryDto _self;
  final $Res Function(_RatingSummaryDto) _then;

/// Create a copy of RatingSummaryDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? count = null,Object? totalLive = null,Object? average = freezed,Object? starCounts = freezed,Object? topHighlights = freezed,}) {
  return _then(_RatingSummaryDto(
count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,totalLive: null == totalLive ? _self.totalLive : totalLive // ignore: cast_nullable_to_non_nullable
as int,average: freezed == average ? _self.average : average // ignore: cast_nullable_to_non_nullable
as double?,starCounts: freezed == starCounts ? _self._starCounts : starCounts // ignore: cast_nullable_to_non_nullable
as List<int>?,topHighlights: freezed == topHighlights ? _self._topHighlights : topHighlights // ignore: cast_nullable_to_non_nullable
as List<HighlightCountDto>?,
  ));
}


}

/// @nodoc
mixin _$ReviewFilterDto {

 String get code; int get count; String? get name;
/// Create a copy of ReviewFilterDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReviewFilterDtoCopyWith<ReviewFilterDto> get copyWith => _$ReviewFilterDtoCopyWithImpl<ReviewFilterDto>(this as ReviewFilterDto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ReviewFilterDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReviewFilterDto&&(identical(other.code, _this.code) || other.code == _this.code)&&(identical(other.count, _this.count) || other.count == _this.count)&&(identical(other.name, _this.name) || other.name == _this.name));
}


@override
int get hashCode {
  final _this = this as ReviewFilterDto;
  return Object.hash(runtimeType,_this.code,_this.count,_this.name);
}

@override
String toString() {
  final _this = this as ReviewFilterDto;
  return 'ReviewFilterDto(code: ${_this.code}, count: ${_this.count}, name: ${_this.name})';
}


}

/// @nodoc
abstract mixin class $ReviewFilterDtoCopyWith<$Res>  {
  factory $ReviewFilterDtoCopyWith(ReviewFilterDto value, $Res Function(ReviewFilterDto) _then) = _$ReviewFilterDtoCopyWithImpl;
@useResult
$Res call({
 String code, int count, String? name
});




}
/// @nodoc
class _$ReviewFilterDtoCopyWithImpl<$Res>
    implements $ReviewFilterDtoCopyWith<$Res> {
  _$ReviewFilterDtoCopyWithImpl(this._self, this._then);

  final ReviewFilterDto _self;
  final $Res Function(ReviewFilterDto) _then;

/// Create a copy of ReviewFilterDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? code = null,Object? count = null,Object? name = freezed,}) {
  return _then(ReviewFilterDto(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ReviewFilterDto].
extension ReviewFilterDtoPatterns on ReviewFilterDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ReviewFilterDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReviewFilterDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ReviewFilterDto value)  $default,){
final _that = this;
switch (_that) {
case _ReviewFilterDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ReviewFilterDto value)?  $default,){
final _that = this;
switch (_that) {
case _ReviewFilterDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String code,  int count,  String? name)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ReviewFilterDto() when $default != null:
return $default(_that.code,_that.count,_that.name);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String code,  int count,  String? name)  $default,) {final _that = this;
switch (_that) {
case _ReviewFilterDto():
return $default(_that.code,_that.count,_that.name);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String code,  int count,  String? name)?  $default,) {final _that = this;
switch (_that) {
case _ReviewFilterDto() when $default != null:
return $default(_that.code,_that.count,_that.name);case _:
  return null;

}
}

}

/// @nodoc


class _ReviewFilterDto implements ReviewFilterDto {
  const _ReviewFilterDto({required this.code, required this.count, this.name});
  

@override final  String code;
@override final  int count;
@override final  String? name;

/// Create a copy of ReviewFilterDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReviewFilterDtoCopyWith<_ReviewFilterDto> get copyWith => __$ReviewFilterDtoCopyWithImpl<_ReviewFilterDto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReviewFilterDto&&(identical(other.code, code) || other.code == code)&&(identical(other.count, count) || other.count == count)&&(identical(other.name, name) || other.name == name));
}


@override
int get hashCode {
    return Object.hash(runtimeType,code,count,name);
}

@override
String toString() {
    return 'ReviewFilterDto(code: $code, count: $count, name: $name)';
}


}

/// @nodoc
abstract mixin class _$ReviewFilterDtoCopyWith<$Res> implements $ReviewFilterDtoCopyWith<$Res> {
  factory _$ReviewFilterDtoCopyWith(_ReviewFilterDto value, $Res Function(_ReviewFilterDto) _then) = __$ReviewFilterDtoCopyWithImpl;
@override @useResult
$Res call({
 String code, int count, String? name
});




}
/// @nodoc
class __$ReviewFilterDtoCopyWithImpl<$Res>
    implements _$ReviewFilterDtoCopyWith<$Res> {
  __$ReviewFilterDtoCopyWithImpl(this._self, this._then);

  final _ReviewFilterDto _self;
  final $Res Function(_ReviewFilterDto) _then;

/// Create a copy of ReviewFilterDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? code = null,Object? count = null,Object? name = freezed,}) {
  return _then(_ReviewFilterDto(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$PlaceReviewsDto {

 RatingSummaryDto get summary;/// The IANA zone of the place.
 String get timezone; List<ReviewFilterDto> get filters; List<PublicReviewDto> get reviews; String? get nextCursor; String? get accentColor;
/// Create a copy of PlaceReviewsDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlaceReviewsDtoCopyWith<PlaceReviewsDto> get copyWith => _$PlaceReviewsDtoCopyWithImpl<PlaceReviewsDto>(this as PlaceReviewsDto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PlaceReviewsDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlaceReviewsDto&&(identical(other.summary, _this.summary) || other.summary == _this.summary)&&(identical(other.timezone, _this.timezone) || other.timezone == _this.timezone)&&const DeepCollectionEquality().equals(other.filters, _this.filters)&&const DeepCollectionEquality().equals(other.reviews, _this.reviews)&&(identical(other.nextCursor, _this.nextCursor) || other.nextCursor == _this.nextCursor)&&(identical(other.accentColor, _this.accentColor) || other.accentColor == _this.accentColor));
}


@override
int get hashCode {
  final _this = this as PlaceReviewsDto;
  return Object.hash(runtimeType,_this.summary,_this.timezone,const DeepCollectionEquality().hash(_this.filters),const DeepCollectionEquality().hash(_this.reviews),_this.nextCursor,_this.accentColor);
}

@override
String toString() {
  final _this = this as PlaceReviewsDto;
  return 'PlaceReviewsDto(summary: ${_this.summary}, timezone: ${_this.timezone}, filters: ${_this.filters}, reviews: ${_this.reviews}, nextCursor: ${_this.nextCursor}, accentColor: ${_this.accentColor})';
}


}

/// @nodoc
abstract mixin class $PlaceReviewsDtoCopyWith<$Res>  {
  factory $PlaceReviewsDtoCopyWith(PlaceReviewsDto value, $Res Function(PlaceReviewsDto) _then) = _$PlaceReviewsDtoCopyWithImpl;
@useResult
$Res call({
 RatingSummaryDto summary, String timezone, List<ReviewFilterDto> filters, List<PublicReviewDto> reviews, String? nextCursor, String? accentColor
});


$RatingSummaryDtoCopyWith<$Res> get summary;

}
/// @nodoc
class _$PlaceReviewsDtoCopyWithImpl<$Res>
    implements $PlaceReviewsDtoCopyWith<$Res> {
  _$PlaceReviewsDtoCopyWithImpl(this._self, this._then);

  final PlaceReviewsDto _self;
  final $Res Function(PlaceReviewsDto) _then;

/// Create a copy of PlaceReviewsDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? summary = null,Object? timezone = null,Object? filters = null,Object? reviews = null,Object? nextCursor = freezed,Object? accentColor = freezed,}) {
  return _then(PlaceReviewsDto(
summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as RatingSummaryDto,timezone: null == timezone ? _self.timezone : timezone // ignore: cast_nullable_to_non_nullable
as String,filters: null == filters ? _self.filters : filters // ignore: cast_nullable_to_non_nullable
as List<ReviewFilterDto>,reviews: null == reviews ? _self.reviews : reviews // ignore: cast_nullable_to_non_nullable
as List<PublicReviewDto>,nextCursor: freezed == nextCursor ? _self.nextCursor : nextCursor // ignore: cast_nullable_to_non_nullable
as String?,accentColor: freezed == accentColor ? _self.accentColor : accentColor // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of PlaceReviewsDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RatingSummaryDtoCopyWith<$Res> get summary {
  
  return $RatingSummaryDtoCopyWith<$Res>(_self.summary, (value) {
    return _then(_self.copyWith(summary: value));
  });
}
}


/// Adds pattern-matching-related methods to [PlaceReviewsDto].
extension PlaceReviewsDtoPatterns on PlaceReviewsDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PlaceReviewsDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PlaceReviewsDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PlaceReviewsDto value)  $default,){
final _that = this;
switch (_that) {
case _PlaceReviewsDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PlaceReviewsDto value)?  $default,){
final _that = this;
switch (_that) {
case _PlaceReviewsDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( RatingSummaryDto summary,  String timezone,  List<ReviewFilterDto> filters,  List<PublicReviewDto> reviews,  String? nextCursor,  String? accentColor)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PlaceReviewsDto() when $default != null:
return $default(_that.summary,_that.timezone,_that.filters,_that.reviews,_that.nextCursor,_that.accentColor);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( RatingSummaryDto summary,  String timezone,  List<ReviewFilterDto> filters,  List<PublicReviewDto> reviews,  String? nextCursor,  String? accentColor)  $default,) {final _that = this;
switch (_that) {
case _PlaceReviewsDto():
return $default(_that.summary,_that.timezone,_that.filters,_that.reviews,_that.nextCursor,_that.accentColor);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( RatingSummaryDto summary,  String timezone,  List<ReviewFilterDto> filters,  List<PublicReviewDto> reviews,  String? nextCursor,  String? accentColor)?  $default,) {final _that = this;
switch (_that) {
case _PlaceReviewsDto() when $default != null:
return $default(_that.summary,_that.timezone,_that.filters,_that.reviews,_that.nextCursor,_that.accentColor);case _:
  return null;

}
}

}

/// @nodoc


class _PlaceReviewsDto implements PlaceReviewsDto {
  const _PlaceReviewsDto({required this.summary, required this.timezone,  List<ReviewFilterDto> filters = const <ReviewFilterDto>[],  List<PublicReviewDto> reviews = const <PublicReviewDto>[], this.nextCursor, this.accentColor}): _filters = filters,_reviews = reviews;
  

@override final  RatingSummaryDto summary;
/// The IANA zone of the place.
@override final  String timezone;
 final  List<ReviewFilterDto> _filters;
@override@JsonKey() List<ReviewFilterDto> get filters {
  if (_filters is EqualUnmodifiableListView) return _filters;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_filters);
}

 final  List<PublicReviewDto> _reviews;
@override@JsonKey() List<PublicReviewDto> get reviews {
  if (_reviews is EqualUnmodifiableListView) return _reviews;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_reviews);
}

@override final  String? nextCursor;
@override final  String? accentColor;

/// Create a copy of PlaceReviewsDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PlaceReviewsDtoCopyWith<_PlaceReviewsDto> get copyWith => __$PlaceReviewsDtoCopyWithImpl<_PlaceReviewsDto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PlaceReviewsDto&&(identical(other.summary, summary) || other.summary == summary)&&(identical(other.timezone, timezone) || other.timezone == timezone)&&const DeepCollectionEquality().equals(other.filters, _filters)&&const DeepCollectionEquality().equals(other.reviews, _reviews)&&(identical(other.nextCursor, nextCursor) || other.nextCursor == nextCursor)&&(identical(other.accentColor, accentColor) || other.accentColor == accentColor));
}


@override
int get hashCode {
    return Object.hash(runtimeType,summary,timezone,const DeepCollectionEquality().hash(_filters),const DeepCollectionEquality().hash(_reviews),nextCursor,accentColor);
}

@override
String toString() {
    return 'PlaceReviewsDto(summary: $summary, timezone: $timezone, filters: $filters, reviews: $reviews, nextCursor: $nextCursor, accentColor: $accentColor)';
}


}

/// @nodoc
abstract mixin class _$PlaceReviewsDtoCopyWith<$Res> implements $PlaceReviewsDtoCopyWith<$Res> {
  factory _$PlaceReviewsDtoCopyWith(_PlaceReviewsDto value, $Res Function(_PlaceReviewsDto) _then) = __$PlaceReviewsDtoCopyWithImpl;
@override @useResult
$Res call({
 RatingSummaryDto summary, String timezone, List<ReviewFilterDto> filters, List<PublicReviewDto> reviews, String? nextCursor, String? accentColor
});


@override $RatingSummaryDtoCopyWith<$Res> get summary;

}
/// @nodoc
class __$PlaceReviewsDtoCopyWithImpl<$Res>
    implements _$PlaceReviewsDtoCopyWith<$Res> {
  __$PlaceReviewsDtoCopyWithImpl(this._self, this._then);

  final _PlaceReviewsDto _self;
  final $Res Function(_PlaceReviewsDto) _then;

/// Create a copy of PlaceReviewsDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? summary = null,Object? timezone = null,Object? filters = null,Object? reviews = null,Object? nextCursor = freezed,Object? accentColor = freezed,}) {
  return _then(_PlaceReviewsDto(
summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as RatingSummaryDto,timezone: null == timezone ? _self.timezone : timezone // ignore: cast_nullable_to_non_nullable
as String,filters: null == filters ? _self._filters : filters // ignore: cast_nullable_to_non_nullable
as List<ReviewFilterDto>,reviews: null == reviews ? _self._reviews : reviews // ignore: cast_nullable_to_non_nullable
as List<PublicReviewDto>,nextCursor: freezed == nextCursor ? _self.nextCursor : nextCursor // ignore: cast_nullable_to_non_nullable
as String?,accentColor: freezed == accentColor ? _self.accentColor : accentColor // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of PlaceReviewsDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RatingSummaryDtoCopyWith<$Res> get summary {
  
  return $RatingSummaryDtoCopyWith<$Res>(_self.summary, (value) {
    return _then(_self.copyWith(summary: value));
  });
}
}

// dart format on
