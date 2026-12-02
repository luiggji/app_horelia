// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'review_photo_draft.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ReviewPhotoDraft {

/// A random uuid v4, chosen once: the name of both files, so that
/// trying again overwrites nothing and never names the account.
 String get id;/// The large version, up to 2048 px on the longer side.
 Uint8List get large;/// The small version, up to 800 px on the longer side.
 Uint8List get small;/// Of the large version.
 int get width; int get height;/// Set once both versions are in the storage, so trying again does not
/// send them a second time.
 UploadedPhoto? get uploaded;
/// Create a copy of ReviewPhotoDraft
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReviewPhotoDraftCopyWith<ReviewPhotoDraft> get copyWith => _$ReviewPhotoDraftCopyWithImpl<ReviewPhotoDraft>(this as ReviewPhotoDraft, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ReviewPhotoDraft;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReviewPhotoDraft&&(identical(other.id, _this.id) || other.id == _this.id)&&const DeepCollectionEquality().equals(other.large, _this.large)&&const DeepCollectionEquality().equals(other.small, _this.small)&&(identical(other.width, _this.width) || other.width == _this.width)&&(identical(other.height, _this.height) || other.height == _this.height)&&(identical(other.uploaded, _this.uploaded) || other.uploaded == _this.uploaded));
}


@override
int get hashCode {
  final _this = this as ReviewPhotoDraft;
  return Object.hash(runtimeType,_this.id,const DeepCollectionEquality().hash(_this.large),const DeepCollectionEquality().hash(_this.small),_this.width,_this.height,_this.uploaded);
}

@override
String toString() {
  final _this = this as ReviewPhotoDraft;
  return 'ReviewPhotoDraft(id: ${_this.id}, large: ${_this.large}, small: ${_this.small}, width: ${_this.width}, height: ${_this.height}, uploaded: ${_this.uploaded})';
}


}

/// @nodoc
abstract mixin class $ReviewPhotoDraftCopyWith<$Res>  {
  factory $ReviewPhotoDraftCopyWith(ReviewPhotoDraft value, $Res Function(ReviewPhotoDraft) _then) = _$ReviewPhotoDraftCopyWithImpl;
@useResult
$Res call({
 String id, Uint8List large, Uint8List small, int width, int height, UploadedPhoto? uploaded
});


$UploadedPhotoCopyWith<$Res>? get uploaded;

}
/// @nodoc
class _$ReviewPhotoDraftCopyWithImpl<$Res>
    implements $ReviewPhotoDraftCopyWith<$Res> {
  _$ReviewPhotoDraftCopyWithImpl(this._self, this._then);

  final ReviewPhotoDraft _self;
  final $Res Function(ReviewPhotoDraft) _then;

/// Create a copy of ReviewPhotoDraft
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? large = null,Object? small = null,Object? width = null,Object? height = null,Object? uploaded = freezed,}) {
  return _then(ReviewPhotoDraft(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,large: null == large ? _self.large : large // ignore: cast_nullable_to_non_nullable
as Uint8List,small: null == small ? _self.small : small // ignore: cast_nullable_to_non_nullable
as Uint8List,width: null == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as int,height: null == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as int,uploaded: freezed == uploaded ? _self.uploaded : uploaded // ignore: cast_nullable_to_non_nullable
as UploadedPhoto?,
  ));
}
/// Create a copy of ReviewPhotoDraft
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$UploadedPhotoCopyWith<$Res>? get uploaded {
    if (_self.uploaded == null) {
    return null;
  }

  return $UploadedPhotoCopyWith<$Res>(_self.uploaded!, (value) {
    return _then(_self.copyWith(uploaded: value));
  });
}
}


/// Adds pattern-matching-related methods to [ReviewPhotoDraft].
extension ReviewPhotoDraftPatterns on ReviewPhotoDraft {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ReviewPhotoDraft value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReviewPhotoDraft() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ReviewPhotoDraft value)  $default,){
final _that = this;
switch (_that) {
case _ReviewPhotoDraft():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ReviewPhotoDraft value)?  $default,){
final _that = this;
switch (_that) {
case _ReviewPhotoDraft() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  Uint8List large,  Uint8List small,  int width,  int height,  UploadedPhoto? uploaded)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ReviewPhotoDraft() when $default != null:
return $default(_that.id,_that.large,_that.small,_that.width,_that.height,_that.uploaded);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  Uint8List large,  Uint8List small,  int width,  int height,  UploadedPhoto? uploaded)  $default,) {final _that = this;
switch (_that) {
case _ReviewPhotoDraft():
return $default(_that.id,_that.large,_that.small,_that.width,_that.height,_that.uploaded);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  Uint8List large,  Uint8List small,  int width,  int height,  UploadedPhoto? uploaded)?  $default,) {final _that = this;
switch (_that) {
case _ReviewPhotoDraft() when $default != null:
return $default(_that.id,_that.large,_that.small,_that.width,_that.height,_that.uploaded);case _:
  return null;

}
}

}

/// @nodoc


class _ReviewPhotoDraft extends ReviewPhotoDraft {
  const _ReviewPhotoDraft({required this.id, required this.large, required this.small, required this.width, required this.height, this.uploaded}): super._();
  

/// A random uuid v4, chosen once: the name of both files, so that
/// trying again overwrites nothing and never names the account.
@override final  String id;
/// The large version, up to 2048 px on the longer side.
@override final  Uint8List large;
/// The small version, up to 800 px on the longer side.
@override final  Uint8List small;
/// Of the large version.
@override final  int width;
@override final  int height;
/// Set once both versions are in the storage, so trying again does not
/// send them a second time.
@override final  UploadedPhoto? uploaded;

/// Create a copy of ReviewPhotoDraft
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReviewPhotoDraftCopyWith<_ReviewPhotoDraft> get copyWith => __$ReviewPhotoDraftCopyWithImpl<_ReviewPhotoDraft>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReviewPhotoDraft&&(identical(other.id, id) || other.id == id)&&const DeepCollectionEquality().equals(other.large, large)&&const DeepCollectionEquality().equals(other.small, small)&&(identical(other.width, width) || other.width == width)&&(identical(other.height, height) || other.height == height)&&(identical(other.uploaded, uploaded) || other.uploaded == uploaded));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,const DeepCollectionEquality().hash(large),const DeepCollectionEquality().hash(small),width,height,uploaded);
}

@override
String toString() {
    return 'ReviewPhotoDraft(id: $id, large: $large, small: $small, width: $width, height: $height, uploaded: $uploaded)';
}


}

/// @nodoc
abstract mixin class _$ReviewPhotoDraftCopyWith<$Res> implements $ReviewPhotoDraftCopyWith<$Res> {
  factory _$ReviewPhotoDraftCopyWith(_ReviewPhotoDraft value, $Res Function(_ReviewPhotoDraft) _then) = __$ReviewPhotoDraftCopyWithImpl;
@override @useResult
$Res call({
 String id, Uint8List large, Uint8List small, int width, int height, UploadedPhoto? uploaded
});


@override $UploadedPhotoCopyWith<$Res>? get uploaded;

}
/// @nodoc
class __$ReviewPhotoDraftCopyWithImpl<$Res>
    implements _$ReviewPhotoDraftCopyWith<$Res> {
  __$ReviewPhotoDraftCopyWithImpl(this._self, this._then);

  final _ReviewPhotoDraft _self;
  final $Res Function(_ReviewPhotoDraft) _then;

/// Create a copy of ReviewPhotoDraft
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? large = null,Object? small = null,Object? width = null,Object? height = null,Object? uploaded = freezed,}) {
  return _then(_ReviewPhotoDraft(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,large: null == large ? _self.large : large // ignore: cast_nullable_to_non_nullable
as Uint8List,small: null == small ? _self.small : small // ignore: cast_nullable_to_non_nullable
as Uint8List,width: null == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as int,height: null == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as int,uploaded: freezed == uploaded ? _self.uploaded : uploaded // ignore: cast_nullable_to_non_nullable
as UploadedPhoto?,
  ));
}

/// Create a copy of ReviewPhotoDraft
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$UploadedPhotoCopyWith<$Res>? get uploaded {
    if (_self.uploaded == null) {
    return null;
  }

  return $UploadedPhotoCopyWith<$Res>(_self.uploaded!, (value) {
    return _then(_self.copyWith(uploaded: value));
  });
}
}

/// @nodoc
mixin _$UploadedPhoto {

/// `<uuid v4>.jpg`; the small version is `<uuid v4>.sm.jpg`.
 String get path; int get width; int get height;/// Of the large version.
 int get byteSize;
/// Create a copy of UploadedPhoto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UploadedPhotoCopyWith<UploadedPhoto> get copyWith => _$UploadedPhotoCopyWithImpl<UploadedPhoto>(this as UploadedPhoto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as UploadedPhoto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UploadedPhoto&&(identical(other.path, _this.path) || other.path == _this.path)&&(identical(other.width, _this.width) || other.width == _this.width)&&(identical(other.height, _this.height) || other.height == _this.height)&&(identical(other.byteSize, _this.byteSize) || other.byteSize == _this.byteSize));
}


@override
int get hashCode {
  final _this = this as UploadedPhoto;
  return Object.hash(runtimeType,_this.path,_this.width,_this.height,_this.byteSize);
}

@override
String toString() {
  final _this = this as UploadedPhoto;
  return 'UploadedPhoto(path: ${_this.path}, width: ${_this.width}, height: ${_this.height}, byteSize: ${_this.byteSize})';
}


}

/// @nodoc
abstract mixin class $UploadedPhotoCopyWith<$Res>  {
  factory $UploadedPhotoCopyWith(UploadedPhoto value, $Res Function(UploadedPhoto) _then) = _$UploadedPhotoCopyWithImpl;
@useResult
$Res call({
 String path, int width, int height, int byteSize
});




}
/// @nodoc
class _$UploadedPhotoCopyWithImpl<$Res>
    implements $UploadedPhotoCopyWith<$Res> {
  _$UploadedPhotoCopyWithImpl(this._self, this._then);

  final UploadedPhoto _self;
  final $Res Function(UploadedPhoto) _then;

/// Create a copy of UploadedPhoto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? path = null,Object? width = null,Object? height = null,Object? byteSize = null,}) {
  return _then(UploadedPhoto(
path: null == path ? _self.path : path // ignore: cast_nullable_to_non_nullable
as String,width: null == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as int,height: null == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as int,byteSize: null == byteSize ? _self.byteSize : byteSize // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [UploadedPhoto].
extension UploadedPhotoPatterns on UploadedPhoto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UploadedPhoto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UploadedPhoto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UploadedPhoto value)  $default,){
final _that = this;
switch (_that) {
case _UploadedPhoto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UploadedPhoto value)?  $default,){
final _that = this;
switch (_that) {
case _UploadedPhoto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String path,  int width,  int height,  int byteSize)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UploadedPhoto() when $default != null:
return $default(_that.path,_that.width,_that.height,_that.byteSize);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String path,  int width,  int height,  int byteSize)  $default,) {final _that = this;
switch (_that) {
case _UploadedPhoto():
return $default(_that.path,_that.width,_that.height,_that.byteSize);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String path,  int width,  int height,  int byteSize)?  $default,) {final _that = this;
switch (_that) {
case _UploadedPhoto() when $default != null:
return $default(_that.path,_that.width,_that.height,_that.byteSize);case _:
  return null;

}
}

}

/// @nodoc


class _UploadedPhoto implements UploadedPhoto {
  const _UploadedPhoto({required this.path, required this.width, required this.height, required this.byteSize});
  

/// `<uuid v4>.jpg`; the small version is `<uuid v4>.sm.jpg`.
@override final  String path;
@override final  int width;
@override final  int height;
/// Of the large version.
@override final  int byteSize;

/// Create a copy of UploadedPhoto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UploadedPhotoCopyWith<_UploadedPhoto> get copyWith => __$UploadedPhotoCopyWithImpl<_UploadedPhoto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _UploadedPhoto&&(identical(other.path, path) || other.path == path)&&(identical(other.width, width) || other.width == width)&&(identical(other.height, height) || other.height == height)&&(identical(other.byteSize, byteSize) || other.byteSize == byteSize));
}


@override
int get hashCode {
    return Object.hash(runtimeType,path,width,height,byteSize);
}

@override
String toString() {
    return 'UploadedPhoto(path: $path, width: $width, height: $height, byteSize: $byteSize)';
}


}

/// @nodoc
abstract mixin class _$UploadedPhotoCopyWith<$Res> implements $UploadedPhotoCopyWith<$Res> {
  factory _$UploadedPhotoCopyWith(_UploadedPhoto value, $Res Function(_UploadedPhoto) _then) = __$UploadedPhotoCopyWithImpl;
@override @useResult
$Res call({
 String path, int width, int height, int byteSize
});




}
/// @nodoc
class __$UploadedPhotoCopyWithImpl<$Res>
    implements _$UploadedPhotoCopyWith<$Res> {
  __$UploadedPhotoCopyWithImpl(this._self, this._then);

  final _UploadedPhoto _self;
  final $Res Function(_UploadedPhoto) _then;

/// Create a copy of UploadedPhoto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? path = null,Object? width = null,Object? height = null,Object? byteSize = null,}) {
  return _then(_UploadedPhoto(
path: null == path ? _self.path : path // ignore: cast_nullable_to_non_nullable
as String,width: null == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as int,height: null == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as int,byteSize: null == byteSize ? _self.byteSize : byteSize // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
