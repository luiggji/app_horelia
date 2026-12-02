// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'review_photo.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ReviewPhoto {

/// The large version, up to 2048 px.
 String get url;/// The small version, up to 800 px, for the thumbnails.
 String get smallUrl; int get width; int get height;/// Null in the public reads, which never say which photo is which.
 String? get id;/// Taken down by Horélia; only the author sees it, marked as such.
 bool get takenDown;
/// Create a copy of ReviewPhoto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReviewPhotoCopyWith<ReviewPhoto> get copyWith => _$ReviewPhotoCopyWithImpl<ReviewPhoto>(this as ReviewPhoto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ReviewPhoto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReviewPhoto&&(identical(other.url, _this.url) || other.url == _this.url)&&(identical(other.smallUrl, _this.smallUrl) || other.smallUrl == _this.smallUrl)&&(identical(other.width, _this.width) || other.width == _this.width)&&(identical(other.height, _this.height) || other.height == _this.height)&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.takenDown, _this.takenDown) || other.takenDown == _this.takenDown));
}


@override
int get hashCode {
  final _this = this as ReviewPhoto;
  return Object.hash(runtimeType,_this.url,_this.smallUrl,_this.width,_this.height,_this.id,_this.takenDown);
}

@override
String toString() {
  final _this = this as ReviewPhoto;
  return 'ReviewPhoto(url: ${_this.url}, smallUrl: ${_this.smallUrl}, width: ${_this.width}, height: ${_this.height}, id: ${_this.id}, takenDown: ${_this.takenDown})';
}


}

/// @nodoc
abstract mixin class $ReviewPhotoCopyWith<$Res>  {
  factory $ReviewPhotoCopyWith(ReviewPhoto value, $Res Function(ReviewPhoto) _then) = _$ReviewPhotoCopyWithImpl;
@useResult
$Res call({
 String url, String smallUrl, int width, int height, String? id, bool takenDown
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
@pragma('vm:prefer-inline') @override $Res call({Object? url = null,Object? smallUrl = null,Object? width = null,Object? height = null,Object? id = freezed,Object? takenDown = null,}) {
  return _then(ReviewPhoto(
url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,smallUrl: null == smallUrl ? _self.smallUrl : smallUrl // ignore: cast_nullable_to_non_nullable
as String,width: null == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as int,height: null == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as int,id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,takenDown: null == takenDown ? _self.takenDown : takenDown // ignore: cast_nullable_to_non_nullable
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String url,  String smallUrl,  int width,  int height,  String? id,  bool takenDown)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ReviewPhoto() when $default != null:
return $default(_that.url,_that.smallUrl,_that.width,_that.height,_that.id,_that.takenDown);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String url,  String smallUrl,  int width,  int height,  String? id,  bool takenDown)  $default,) {final _that = this;
switch (_that) {
case _ReviewPhoto():
return $default(_that.url,_that.smallUrl,_that.width,_that.height,_that.id,_that.takenDown);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String url,  String smallUrl,  int width,  int height,  String? id,  bool takenDown)?  $default,) {final _that = this;
switch (_that) {
case _ReviewPhoto() when $default != null:
return $default(_that.url,_that.smallUrl,_that.width,_that.height,_that.id,_that.takenDown);case _:
  return null;

}
}

}

/// @nodoc


class _ReviewPhoto implements ReviewPhoto {
  const _ReviewPhoto({required this.url, required this.smallUrl, required this.width, required this.height, this.id, this.takenDown = false});
  

/// The large version, up to 2048 px.
@override final  String url;
/// The small version, up to 800 px, for the thumbnails.
@override final  String smallUrl;
@override final  int width;
@override final  int height;
/// Null in the public reads, which never say which photo is which.
@override final  String? id;
/// Taken down by Horélia; only the author sees it, marked as such.
@override@JsonKey() final  bool takenDown;

/// Create a copy of ReviewPhoto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReviewPhotoCopyWith<_ReviewPhoto> get copyWith => __$ReviewPhotoCopyWithImpl<_ReviewPhoto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReviewPhoto&&(identical(other.url, url) || other.url == url)&&(identical(other.smallUrl, smallUrl) || other.smallUrl == smallUrl)&&(identical(other.width, width) || other.width == width)&&(identical(other.height, height) || other.height == height)&&(identical(other.id, id) || other.id == id)&&(identical(other.takenDown, takenDown) || other.takenDown == takenDown));
}


@override
int get hashCode {
    return Object.hash(runtimeType,url,smallUrl,width,height,id,takenDown);
}

@override
String toString() {
    return 'ReviewPhoto(url: $url, smallUrl: $smallUrl, width: $width, height: $height, id: $id, takenDown: $takenDown)';
}


}

/// @nodoc
abstract mixin class _$ReviewPhotoCopyWith<$Res> implements $ReviewPhotoCopyWith<$Res> {
  factory _$ReviewPhotoCopyWith(_ReviewPhoto value, $Res Function(_ReviewPhoto) _then) = __$ReviewPhotoCopyWithImpl;
@override @useResult
$Res call({
 String url, String smallUrl, int width, int height, String? id, bool takenDown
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
@override @pragma('vm:prefer-inline') $Res call({Object? url = null,Object? smallUrl = null,Object? width = null,Object? height = null,Object? id = freezed,Object? takenDown = null,}) {
  return _then(_ReviewPhoto(
url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,smallUrl: null == smallUrl ? _self.smallUrl : smallUrl // ignore: cast_nullable_to_non_nullable
as String,width: null == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as int,height: null == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as int,id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,takenDown: null == takenDown ? _self.takenDown : takenDown // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
