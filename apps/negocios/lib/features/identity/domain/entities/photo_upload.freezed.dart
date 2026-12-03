// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'photo_upload.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PickedPhoto {

 String get name; Uint8List get bytes;/// The type the browser gives, when it gives one.
 String? get mimeType;
/// Create a copy of PickedPhoto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PickedPhotoCopyWith<PickedPhoto> get copyWith => _$PickedPhotoCopyWithImpl<PickedPhoto>(this as PickedPhoto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PickedPhoto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PickedPhoto&&(identical(other.name, _this.name) || other.name == _this.name)&&const DeepCollectionEquality().equals(other.bytes, _this.bytes)&&(identical(other.mimeType, _this.mimeType) || other.mimeType == _this.mimeType));
}


@override
int get hashCode {
  final _this = this as PickedPhoto;
  return Object.hash(runtimeType,_this.name,const DeepCollectionEquality().hash(_this.bytes),_this.mimeType);
}

@override
String toString() {
  final _this = this as PickedPhoto;
  return 'PickedPhoto(name: ${_this.name}, bytes: ${_this.bytes}, mimeType: ${_this.mimeType})';
}


}

/// @nodoc
abstract mixin class $PickedPhotoCopyWith<$Res>  {
  factory $PickedPhotoCopyWith(PickedPhoto value, $Res Function(PickedPhoto) _then) = _$PickedPhotoCopyWithImpl;
@useResult
$Res call({
 String name, Uint8List bytes, String? mimeType
});




}
/// @nodoc
class _$PickedPhotoCopyWithImpl<$Res>
    implements $PickedPhotoCopyWith<$Res> {
  _$PickedPhotoCopyWithImpl(this._self, this._then);

  final PickedPhoto _self;
  final $Res Function(PickedPhoto) _then;

/// Create a copy of PickedPhoto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? bytes = null,Object? mimeType = freezed,}) {
  return _then(PickedPhoto(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,bytes: null == bytes ? _self.bytes : bytes // ignore: cast_nullable_to_non_nullable
as Uint8List,mimeType: freezed == mimeType ? _self.mimeType : mimeType // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [PickedPhoto].
extension PickedPhotoPatterns on PickedPhoto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PickedPhoto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PickedPhoto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PickedPhoto value)  $default,){
final _that = this;
switch (_that) {
case _PickedPhoto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PickedPhoto value)?  $default,){
final _that = this;
switch (_that) {
case _PickedPhoto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  Uint8List bytes,  String? mimeType)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PickedPhoto() when $default != null:
return $default(_that.name,_that.bytes,_that.mimeType);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  Uint8List bytes,  String? mimeType)  $default,) {final _that = this;
switch (_that) {
case _PickedPhoto():
return $default(_that.name,_that.bytes,_that.mimeType);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  Uint8List bytes,  String? mimeType)?  $default,) {final _that = this;
switch (_that) {
case _PickedPhoto() when $default != null:
return $default(_that.name,_that.bytes,_that.mimeType);case _:
  return null;

}
}

}

/// @nodoc


class _PickedPhoto extends PickedPhoto {
  const _PickedPhoto({required this.name, required this.bytes, this.mimeType}): super._();
  

@override final  String name;
@override final  Uint8List bytes;
/// The type the browser gives, when it gives one.
@override final  String? mimeType;

/// Create a copy of PickedPhoto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PickedPhotoCopyWith<_PickedPhoto> get copyWith => __$PickedPhotoCopyWithImpl<_PickedPhoto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PickedPhoto&&(identical(other.name, name) || other.name == name)&&const DeepCollectionEquality().equals(other.bytes, bytes)&&(identical(other.mimeType, mimeType) || other.mimeType == mimeType));
}


@override
int get hashCode {
    return Object.hash(runtimeType,name,const DeepCollectionEquality().hash(bytes),mimeType);
}

@override
String toString() {
    return 'PickedPhoto(name: $name, bytes: $bytes, mimeType: $mimeType)';
}


}

/// @nodoc
abstract mixin class _$PickedPhotoCopyWith<$Res> implements $PickedPhotoCopyWith<$Res> {
  factory _$PickedPhotoCopyWith(_PickedPhoto value, $Res Function(_PickedPhoto) _then) = __$PickedPhotoCopyWithImpl;
@override @useResult
$Res call({
 String name, Uint8List bytes, String? mimeType
});




}
/// @nodoc
class __$PickedPhotoCopyWithImpl<$Res>
    implements _$PickedPhotoCopyWith<$Res> {
  __$PickedPhotoCopyWithImpl(this._self, this._then);

  final _PickedPhoto _self;
  final $Res Function(_PickedPhoto) _then;

/// Create a copy of PickedPhoto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? bytes = null,Object? mimeType = freezed,}) {
  return _then(_PickedPhoto(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,bytes: null == bytes ? _self.bytes : bytes // ignore: cast_nullable_to_non_nullable
as Uint8List,mimeType: freezed == mimeType ? _self.mimeType : mimeType // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$PreparedPhoto {

 String get name; int get sourceBytes; Uint8List get large; int get width; int get height; Uint8List get small;
/// Create a copy of PreparedPhoto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PreparedPhotoCopyWith<PreparedPhoto> get copyWith => _$PreparedPhotoCopyWithImpl<PreparedPhoto>(this as PreparedPhoto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PreparedPhoto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PreparedPhoto&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.sourceBytes, _this.sourceBytes) || other.sourceBytes == _this.sourceBytes)&&const DeepCollectionEquality().equals(other.large, _this.large)&&(identical(other.width, _this.width) || other.width == _this.width)&&(identical(other.height, _this.height) || other.height == _this.height)&&const DeepCollectionEquality().equals(other.small, _this.small));
}


@override
int get hashCode {
  final _this = this as PreparedPhoto;
  return Object.hash(runtimeType,_this.name,_this.sourceBytes,const DeepCollectionEquality().hash(_this.large),_this.width,_this.height,const DeepCollectionEquality().hash(_this.small));
}

@override
String toString() {
  final _this = this as PreparedPhoto;
  return 'PreparedPhoto(name: ${_this.name}, sourceBytes: ${_this.sourceBytes}, large: ${_this.large}, width: ${_this.width}, height: ${_this.height}, small: ${_this.small})';
}


}

/// @nodoc
abstract mixin class $PreparedPhotoCopyWith<$Res>  {
  factory $PreparedPhotoCopyWith(PreparedPhoto value, $Res Function(PreparedPhoto) _then) = _$PreparedPhotoCopyWithImpl;
@useResult
$Res call({
 String name, int sourceBytes, Uint8List large, int width, int height, Uint8List small
});




}
/// @nodoc
class _$PreparedPhotoCopyWithImpl<$Res>
    implements $PreparedPhotoCopyWith<$Res> {
  _$PreparedPhotoCopyWithImpl(this._self, this._then);

  final PreparedPhoto _self;
  final $Res Function(PreparedPhoto) _then;

/// Create a copy of PreparedPhoto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? sourceBytes = null,Object? large = null,Object? width = null,Object? height = null,Object? small = null,}) {
  return _then(PreparedPhoto(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,sourceBytes: null == sourceBytes ? _self.sourceBytes : sourceBytes // ignore: cast_nullable_to_non_nullable
as int,large: null == large ? _self.large : large // ignore: cast_nullable_to_non_nullable
as Uint8List,width: null == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as int,height: null == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as int,small: null == small ? _self.small : small // ignore: cast_nullable_to_non_nullable
as Uint8List,
  ));
}

}


/// Adds pattern-matching-related methods to [PreparedPhoto].
extension PreparedPhotoPatterns on PreparedPhoto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PreparedPhoto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PreparedPhoto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PreparedPhoto value)  $default,){
final _that = this;
switch (_that) {
case _PreparedPhoto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PreparedPhoto value)?  $default,){
final _that = this;
switch (_that) {
case _PreparedPhoto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  int sourceBytes,  Uint8List large,  int width,  int height,  Uint8List small)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PreparedPhoto() when $default != null:
return $default(_that.name,_that.sourceBytes,_that.large,_that.width,_that.height,_that.small);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  int sourceBytes,  Uint8List large,  int width,  int height,  Uint8List small)  $default,) {final _that = this;
switch (_that) {
case _PreparedPhoto():
return $default(_that.name,_that.sourceBytes,_that.large,_that.width,_that.height,_that.small);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  int sourceBytes,  Uint8List large,  int width,  int height,  Uint8List small)?  $default,) {final _that = this;
switch (_that) {
case _PreparedPhoto() when $default != null:
return $default(_that.name,_that.sourceBytes,_that.large,_that.width,_that.height,_that.small);case _:
  return null;

}
}

}

/// @nodoc


class _PreparedPhoto implements PreparedPhoto {
  const _PreparedPhoto({required this.name, required this.sourceBytes, required this.large, required this.width, required this.height, required this.small});
  

@override final  String name;
@override final  int sourceBytes;
@override final  Uint8List large;
@override final  int width;
@override final  int height;
@override final  Uint8List small;

/// Create a copy of PreparedPhoto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PreparedPhotoCopyWith<_PreparedPhoto> get copyWith => __$PreparedPhotoCopyWithImpl<_PreparedPhoto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PreparedPhoto&&(identical(other.name, name) || other.name == name)&&(identical(other.sourceBytes, sourceBytes) || other.sourceBytes == sourceBytes)&&const DeepCollectionEquality().equals(other.large, large)&&(identical(other.width, width) || other.width == width)&&(identical(other.height, height) || other.height == height)&&const DeepCollectionEquality().equals(other.small, small));
}


@override
int get hashCode {
    return Object.hash(runtimeType,name,sourceBytes,const DeepCollectionEquality().hash(large),width,height,const DeepCollectionEquality().hash(small));
}

@override
String toString() {
    return 'PreparedPhoto(name: $name, sourceBytes: $sourceBytes, large: $large, width: $width, height: $height, small: $small)';
}


}

/// @nodoc
abstract mixin class _$PreparedPhotoCopyWith<$Res> implements $PreparedPhotoCopyWith<$Res> {
  factory _$PreparedPhotoCopyWith(_PreparedPhoto value, $Res Function(_PreparedPhoto) _then) = __$PreparedPhotoCopyWithImpl;
@override @useResult
$Res call({
 String name, int sourceBytes, Uint8List large, int width, int height, Uint8List small
});




}
/// @nodoc
class __$PreparedPhotoCopyWithImpl<$Res>
    implements _$PreparedPhotoCopyWith<$Res> {
  __$PreparedPhotoCopyWithImpl(this._self, this._then);

  final _PreparedPhoto _self;
  final $Res Function(_PreparedPhoto) _then;

/// Create a copy of PreparedPhoto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? sourceBytes = null,Object? large = null,Object? width = null,Object? height = null,Object? small = null,}) {
  return _then(_PreparedPhoto(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,sourceBytes: null == sourceBytes ? _self.sourceBytes : sourceBytes // ignore: cast_nullable_to_non_nullable
as int,large: null == large ? _self.large : large // ignore: cast_nullable_to_non_nullable
as Uint8List,width: null == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as int,height: null == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as int,small: null == small ? _self.small : small // ignore: cast_nullable_to_non_nullable
as Uint8List,
  ));
}


}

/// @nodoc
mixin _$PhotoTarget {

 PhotoKind get kind; String? get serviceId; String? get staffMemberId;
/// Create a copy of PhotoTarget
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PhotoTargetCopyWith<PhotoTarget> get copyWith => _$PhotoTargetCopyWithImpl<PhotoTarget>(this as PhotoTarget, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PhotoTarget;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PhotoTarget&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.serviceId, _this.serviceId) || other.serviceId == _this.serviceId)&&(identical(other.staffMemberId, _this.staffMemberId) || other.staffMemberId == _this.staffMemberId));
}


@override
int get hashCode {
  final _this = this as PhotoTarget;
  return Object.hash(runtimeType,_this.kind,_this.serviceId,_this.staffMemberId);
}

@override
String toString() {
  final _this = this as PhotoTarget;
  return 'PhotoTarget(kind: ${_this.kind}, serviceId: ${_this.serviceId}, staffMemberId: ${_this.staffMemberId})';
}


}

/// @nodoc
abstract mixin class $PhotoTargetCopyWith<$Res>  {
  factory $PhotoTargetCopyWith(PhotoTarget value, $Res Function(PhotoTarget) _then) = _$PhotoTargetCopyWithImpl;
@useResult
$Res call({
 PhotoKind kind, String? serviceId, String? staffMemberId
});




}
/// @nodoc
class _$PhotoTargetCopyWithImpl<$Res>
    implements $PhotoTargetCopyWith<$Res> {
  _$PhotoTargetCopyWithImpl(this._self, this._then);

  final PhotoTarget _self;
  final $Res Function(PhotoTarget) _then;

/// Create a copy of PhotoTarget
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? kind = null,Object? serviceId = freezed,Object? staffMemberId = freezed,}) {
  return _then(PhotoTarget(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as PhotoKind,serviceId: freezed == serviceId ? _self.serviceId : serviceId // ignore: cast_nullable_to_non_nullable
as String?,staffMemberId: freezed == staffMemberId ? _self.staffMemberId : staffMemberId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [PhotoTarget].
extension PhotoTargetPatterns on PhotoTarget {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PhotoTarget value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PhotoTarget() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PhotoTarget value)  $default,){
final _that = this;
switch (_that) {
case _PhotoTarget():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PhotoTarget value)?  $default,){
final _that = this;
switch (_that) {
case _PhotoTarget() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( PhotoKind kind,  String? serviceId,  String? staffMemberId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PhotoTarget() when $default != null:
return $default(_that.kind,_that.serviceId,_that.staffMemberId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( PhotoKind kind,  String? serviceId,  String? staffMemberId)  $default,) {final _that = this;
switch (_that) {
case _PhotoTarget():
return $default(_that.kind,_that.serviceId,_that.staffMemberId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( PhotoKind kind,  String? serviceId,  String? staffMemberId)?  $default,) {final _that = this;
switch (_that) {
case _PhotoTarget() when $default != null:
return $default(_that.kind,_that.serviceId,_that.staffMemberId);case _:
  return null;

}
}

}

/// @nodoc


class _PhotoTarget extends PhotoTarget {
  const _PhotoTarget({required this.kind, this.serviceId, this.staffMemberId}): super._();
  

@override final  PhotoKind kind;
@override final  String? serviceId;
@override final  String? staffMemberId;

/// Create a copy of PhotoTarget
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PhotoTargetCopyWith<_PhotoTarget> get copyWith => __$PhotoTargetCopyWithImpl<_PhotoTarget>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PhotoTarget&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.serviceId, serviceId) || other.serviceId == serviceId)&&(identical(other.staffMemberId, staffMemberId) || other.staffMemberId == staffMemberId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,kind,serviceId,staffMemberId);
}

@override
String toString() {
    return 'PhotoTarget(kind: $kind, serviceId: $serviceId, staffMemberId: $staffMemberId)';
}


}

/// @nodoc
abstract mixin class _$PhotoTargetCopyWith<$Res> implements $PhotoTargetCopyWith<$Res> {
  factory _$PhotoTargetCopyWith(_PhotoTarget value, $Res Function(_PhotoTarget) _then) = __$PhotoTargetCopyWithImpl;
@override @useResult
$Res call({
 PhotoKind kind, String? serviceId, String? staffMemberId
});




}
/// @nodoc
class __$PhotoTargetCopyWithImpl<$Res>
    implements _$PhotoTargetCopyWith<$Res> {
  __$PhotoTargetCopyWithImpl(this._self, this._then);

  final _PhotoTarget _self;
  final $Res Function(_PhotoTarget) _then;

/// Create a copy of PhotoTarget
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? kind = null,Object? serviceId = freezed,Object? staffMemberId = freezed,}) {
  return _then(_PhotoTarget(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as PhotoKind,serviceId: freezed == serviceId ? _self.serviceId : serviceId // ignore: cast_nullable_to_non_nullable
as String?,staffMemberId: freezed == staffMemberId ? _self.staffMemberId : staffMemberId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$PhotoDetails {

 String get description; String get title; String get tag; String? get serviceId;/// "Tenho autorização de quem aparece nesta foto" (FR-038).
 bool get authorized;
/// Create a copy of PhotoDetails
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PhotoDetailsCopyWith<PhotoDetails> get copyWith => _$PhotoDetailsCopyWithImpl<PhotoDetails>(this as PhotoDetails, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PhotoDetails;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PhotoDetails&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.tag, _this.tag) || other.tag == _this.tag)&&(identical(other.serviceId, _this.serviceId) || other.serviceId == _this.serviceId)&&(identical(other.authorized, _this.authorized) || other.authorized == _this.authorized));
}


@override
int get hashCode {
  final _this = this as PhotoDetails;
  return Object.hash(runtimeType,_this.description,_this.title,_this.tag,_this.serviceId,_this.authorized);
}

@override
String toString() {
  final _this = this as PhotoDetails;
  return 'PhotoDetails(description: ${_this.description}, title: ${_this.title}, tag: ${_this.tag}, serviceId: ${_this.serviceId}, authorized: ${_this.authorized})';
}


}

/// @nodoc
abstract mixin class $PhotoDetailsCopyWith<$Res>  {
  factory $PhotoDetailsCopyWith(PhotoDetails value, $Res Function(PhotoDetails) _then) = _$PhotoDetailsCopyWithImpl;
@useResult
$Res call({
 String description, String title, String tag, String? serviceId, bool authorized
});




}
/// @nodoc
class _$PhotoDetailsCopyWithImpl<$Res>
    implements $PhotoDetailsCopyWith<$Res> {
  _$PhotoDetailsCopyWithImpl(this._self, this._then);

  final PhotoDetails _self;
  final $Res Function(PhotoDetails) _then;

/// Create a copy of PhotoDetails
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? description = null,Object? title = null,Object? tag = null,Object? serviceId = freezed,Object? authorized = null,}) {
  return _then(PhotoDetails(
description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,tag: null == tag ? _self.tag : tag // ignore: cast_nullable_to_non_nullable
as String,serviceId: freezed == serviceId ? _self.serviceId : serviceId // ignore: cast_nullable_to_non_nullable
as String?,authorized: null == authorized ? _self.authorized : authorized // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [PhotoDetails].
extension PhotoDetailsPatterns on PhotoDetails {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PhotoDetails value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PhotoDetails() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PhotoDetails value)  $default,){
final _that = this;
switch (_that) {
case _PhotoDetails():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PhotoDetails value)?  $default,){
final _that = this;
switch (_that) {
case _PhotoDetails() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String description,  String title,  String tag,  String? serviceId,  bool authorized)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PhotoDetails() when $default != null:
return $default(_that.description,_that.title,_that.tag,_that.serviceId,_that.authorized);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String description,  String title,  String tag,  String? serviceId,  bool authorized)  $default,) {final _that = this;
switch (_that) {
case _PhotoDetails():
return $default(_that.description,_that.title,_that.tag,_that.serviceId,_that.authorized);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String description,  String title,  String tag,  String? serviceId,  bool authorized)?  $default,) {final _that = this;
switch (_that) {
case _PhotoDetails() when $default != null:
return $default(_that.description,_that.title,_that.tag,_that.serviceId,_that.authorized);case _:
  return null;

}
}

}

/// @nodoc


class _PhotoDetails implements PhotoDetails {
  const _PhotoDetails({this.description = '', this.title = '', this.tag = '', this.serviceId, this.authorized = false});
  

@override@JsonKey() final  String description;
@override@JsonKey() final  String title;
@override@JsonKey() final  String tag;
@override final  String? serviceId;
/// "Tenho autorização de quem aparece nesta foto" (FR-038).
@override@JsonKey() final  bool authorized;

/// Create a copy of PhotoDetails
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PhotoDetailsCopyWith<_PhotoDetails> get copyWith => __$PhotoDetailsCopyWithImpl<_PhotoDetails>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PhotoDetails&&(identical(other.description, description) || other.description == description)&&(identical(other.title, title) || other.title == title)&&(identical(other.tag, tag) || other.tag == tag)&&(identical(other.serviceId, serviceId) || other.serviceId == serviceId)&&(identical(other.authorized, authorized) || other.authorized == authorized));
}


@override
int get hashCode {
    return Object.hash(runtimeType,description,title,tag,serviceId,authorized);
}

@override
String toString() {
    return 'PhotoDetails(description: $description, title: $title, tag: $tag, serviceId: $serviceId, authorized: $authorized)';
}


}

/// @nodoc
abstract mixin class _$PhotoDetailsCopyWith<$Res> implements $PhotoDetailsCopyWith<$Res> {
  factory _$PhotoDetailsCopyWith(_PhotoDetails value, $Res Function(_PhotoDetails) _then) = __$PhotoDetailsCopyWithImpl;
@override @useResult
$Res call({
 String description, String title, String tag, String? serviceId, bool authorized
});




}
/// @nodoc
class __$PhotoDetailsCopyWithImpl<$Res>
    implements _$PhotoDetailsCopyWith<$Res> {
  __$PhotoDetailsCopyWithImpl(this._self, this._then);

  final _PhotoDetails _self;
  final $Res Function(_PhotoDetails) _then;

/// Create a copy of PhotoDetails
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? description = null,Object? title = null,Object? tag = null,Object? serviceId = freezed,Object? authorized = null,}) {
  return _then(_PhotoDetails(
description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,tag: null == tag ? _self.tag : tag // ignore: cast_nullable_to_non_nullable
as String,serviceId: freezed == serviceId ? _self.serviceId : serviceId // ignore: cast_nullable_to_non_nullable
as String?,authorized: null == authorized ? _self.authorized : authorized // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
mixin _$UploadedPhoto {

 String get path; String get smallPath; int get width; int get height; int get byteSize;
/// Create a copy of UploadedPhoto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UploadedPhotoCopyWith<UploadedPhoto> get copyWith => _$UploadedPhotoCopyWithImpl<UploadedPhoto>(this as UploadedPhoto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as UploadedPhoto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UploadedPhoto&&(identical(other.path, _this.path) || other.path == _this.path)&&(identical(other.smallPath, _this.smallPath) || other.smallPath == _this.smallPath)&&(identical(other.width, _this.width) || other.width == _this.width)&&(identical(other.height, _this.height) || other.height == _this.height)&&(identical(other.byteSize, _this.byteSize) || other.byteSize == _this.byteSize));
}


@override
int get hashCode {
  final _this = this as UploadedPhoto;
  return Object.hash(runtimeType,_this.path,_this.smallPath,_this.width,_this.height,_this.byteSize);
}

@override
String toString() {
  final _this = this as UploadedPhoto;
  return 'UploadedPhoto(path: ${_this.path}, smallPath: ${_this.smallPath}, width: ${_this.width}, height: ${_this.height}, byteSize: ${_this.byteSize})';
}


}

/// @nodoc
abstract mixin class $UploadedPhotoCopyWith<$Res>  {
  factory $UploadedPhotoCopyWith(UploadedPhoto value, $Res Function(UploadedPhoto) _then) = _$UploadedPhotoCopyWithImpl;
@useResult
$Res call({
 String path, String smallPath, int width, int height, int byteSize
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
@pragma('vm:prefer-inline') @override $Res call({Object? path = null,Object? smallPath = null,Object? width = null,Object? height = null,Object? byteSize = null,}) {
  return _then(UploadedPhoto(
path: null == path ? _self.path : path // ignore: cast_nullable_to_non_nullable
as String,smallPath: null == smallPath ? _self.smallPath : smallPath // ignore: cast_nullable_to_non_nullable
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String path,  String smallPath,  int width,  int height,  int byteSize)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UploadedPhoto() when $default != null:
return $default(_that.path,_that.smallPath,_that.width,_that.height,_that.byteSize);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String path,  String smallPath,  int width,  int height,  int byteSize)  $default,) {final _that = this;
switch (_that) {
case _UploadedPhoto():
return $default(_that.path,_that.smallPath,_that.width,_that.height,_that.byteSize);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String path,  String smallPath,  int width,  int height,  int byteSize)?  $default,) {final _that = this;
switch (_that) {
case _UploadedPhoto() when $default != null:
return $default(_that.path,_that.smallPath,_that.width,_that.height,_that.byteSize);case _:
  return null;

}
}

}

/// @nodoc


class _UploadedPhoto implements UploadedPhoto {
  const _UploadedPhoto({required this.path, required this.smallPath, required this.width, required this.height, required this.byteSize});
  

@override final  String path;
@override final  String smallPath;
@override final  int width;
@override final  int height;
@override final  int byteSize;

/// Create a copy of UploadedPhoto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UploadedPhotoCopyWith<_UploadedPhoto> get copyWith => __$UploadedPhotoCopyWithImpl<_UploadedPhoto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _UploadedPhoto&&(identical(other.path, path) || other.path == path)&&(identical(other.smallPath, smallPath) || other.smallPath == smallPath)&&(identical(other.width, width) || other.width == width)&&(identical(other.height, height) || other.height == height)&&(identical(other.byteSize, byteSize) || other.byteSize == byteSize));
}


@override
int get hashCode {
    return Object.hash(runtimeType,path,smallPath,width,height,byteSize);
}

@override
String toString() {
    return 'UploadedPhoto(path: $path, smallPath: $smallPath, width: $width, height: $height, byteSize: $byteSize)';
}


}

/// @nodoc
abstract mixin class _$UploadedPhotoCopyWith<$Res> implements $UploadedPhotoCopyWith<$Res> {
  factory _$UploadedPhotoCopyWith(_UploadedPhoto value, $Res Function(_UploadedPhoto) _then) = __$UploadedPhotoCopyWithImpl;
@override @useResult
$Res call({
 String path, String smallPath, int width, int height, int byteSize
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
@override @pragma('vm:prefer-inline') $Res call({Object? path = null,Object? smallPath = null,Object? width = null,Object? height = null,Object? byteSize = null,}) {
  return _then(_UploadedPhoto(
path: null == path ? _self.path : path // ignore: cast_nullable_to_non_nullable
as String,smallPath: null == smallPath ? _self.smallPath : smallPath // ignore: cast_nullable_to_non_nullable
as String,width: null == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as int,height: null == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as int,byteSize: null == byteSize ? _self.byteSize : byteSize // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc
mixin _$AddedPhoto {

 String get id; List<String> get replacedPaths;
/// Create a copy of AddedPhoto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AddedPhotoCopyWith<AddedPhoto> get copyWith => _$AddedPhotoCopyWithImpl<AddedPhoto>(this as AddedPhoto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AddedPhoto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AddedPhoto&&(identical(other.id, _this.id) || other.id == _this.id)&&const DeepCollectionEquality().equals(other.replacedPaths, _this.replacedPaths));
}


@override
int get hashCode {
  final _this = this as AddedPhoto;
  return Object.hash(runtimeType,_this.id,const DeepCollectionEquality().hash(_this.replacedPaths));
}

@override
String toString() {
  final _this = this as AddedPhoto;
  return 'AddedPhoto(id: ${_this.id}, replacedPaths: ${_this.replacedPaths})';
}


}

/// @nodoc
abstract mixin class $AddedPhotoCopyWith<$Res>  {
  factory $AddedPhotoCopyWith(AddedPhoto value, $Res Function(AddedPhoto) _then) = _$AddedPhotoCopyWithImpl;
@useResult
$Res call({
 String id, List<String> replacedPaths
});




}
/// @nodoc
class _$AddedPhotoCopyWithImpl<$Res>
    implements $AddedPhotoCopyWith<$Res> {
  _$AddedPhotoCopyWithImpl(this._self, this._then);

  final AddedPhoto _self;
  final $Res Function(AddedPhoto) _then;

/// Create a copy of AddedPhoto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? replacedPaths = null,}) {
  return _then(AddedPhoto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,replacedPaths: null == replacedPaths ? _self.replacedPaths : replacedPaths // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [AddedPhoto].
extension AddedPhotoPatterns on AddedPhoto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AddedPhoto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AddedPhoto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AddedPhoto value)  $default,){
final _that = this;
switch (_that) {
case _AddedPhoto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AddedPhoto value)?  $default,){
final _that = this;
switch (_that) {
case _AddedPhoto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  List<String> replacedPaths)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AddedPhoto() when $default != null:
return $default(_that.id,_that.replacedPaths);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  List<String> replacedPaths)  $default,) {final _that = this;
switch (_that) {
case _AddedPhoto():
return $default(_that.id,_that.replacedPaths);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  List<String> replacedPaths)?  $default,) {final _that = this;
switch (_that) {
case _AddedPhoto() when $default != null:
return $default(_that.id,_that.replacedPaths);case _:
  return null;

}
}

}

/// @nodoc


class _AddedPhoto implements AddedPhoto {
  const _AddedPhoto({required this.id,  List<String> replacedPaths = const []}): _replacedPaths = replacedPaths;
  

@override final  String id;
 final  List<String> _replacedPaths;
@override@JsonKey() List<String> get replacedPaths {
  if (_replacedPaths is EqualUnmodifiableListView) return _replacedPaths;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_replacedPaths);
}


/// Create a copy of AddedPhoto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AddedPhotoCopyWith<_AddedPhoto> get copyWith => __$AddedPhotoCopyWithImpl<_AddedPhoto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AddedPhoto&&(identical(other.id, id) || other.id == id)&&const DeepCollectionEquality().equals(other.replacedPaths, _replacedPaths));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,const DeepCollectionEquality().hash(_replacedPaths));
}

@override
String toString() {
    return 'AddedPhoto(id: $id, replacedPaths: $replacedPaths)';
}


}

/// @nodoc
abstract mixin class _$AddedPhotoCopyWith<$Res> implements $AddedPhotoCopyWith<$Res> {
  factory _$AddedPhotoCopyWith(_AddedPhoto value, $Res Function(_AddedPhoto) _then) = __$AddedPhotoCopyWithImpl;
@override @useResult
$Res call({
 String id, List<String> replacedPaths
});




}
/// @nodoc
class __$AddedPhotoCopyWithImpl<$Res>
    implements _$AddedPhotoCopyWith<$Res> {
  __$AddedPhotoCopyWithImpl(this._self, this._then);

  final _AddedPhoto _self;
  final $Res Function(_AddedPhoto) _then;

/// Create a copy of AddedPhoto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? replacedPaths = null,}) {
  return _then(_AddedPhoto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,replacedPaths: null == replacedPaths ? _self._replacedPaths : replacedPaths // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}

// dart format on
