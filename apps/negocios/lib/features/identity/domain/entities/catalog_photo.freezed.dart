// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'catalog_photo.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PhotoTakenDown {

 String get reason; DateTime? get at;
/// Create a copy of PhotoTakenDown
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PhotoTakenDownCopyWith<PhotoTakenDown> get copyWith => _$PhotoTakenDownCopyWithImpl<PhotoTakenDown>(this as PhotoTakenDown, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PhotoTakenDown;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PhotoTakenDown&&(identical(other.reason, _this.reason) || other.reason == _this.reason)&&(identical(other.at, _this.at) || other.at == _this.at));
}


@override
int get hashCode {
  final _this = this as PhotoTakenDown;
  return Object.hash(runtimeType,_this.reason,_this.at);
}

@override
String toString() {
  final _this = this as PhotoTakenDown;
  return 'PhotoTakenDown(reason: ${_this.reason}, at: ${_this.at})';
}


}

/// @nodoc
abstract mixin class $PhotoTakenDownCopyWith<$Res>  {
  factory $PhotoTakenDownCopyWith(PhotoTakenDown value, $Res Function(PhotoTakenDown) _then) = _$PhotoTakenDownCopyWithImpl;
@useResult
$Res call({
 String reason, DateTime? at
});




}
/// @nodoc
class _$PhotoTakenDownCopyWithImpl<$Res>
    implements $PhotoTakenDownCopyWith<$Res> {
  _$PhotoTakenDownCopyWithImpl(this._self, this._then);

  final PhotoTakenDown _self;
  final $Res Function(PhotoTakenDown) _then;

/// Create a copy of PhotoTakenDown
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? reason = null,Object? at = freezed,}) {
  return _then(PhotoTakenDown(
reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String,at: freezed == at ? _self.at : at // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [PhotoTakenDown].
extension PhotoTakenDownPatterns on PhotoTakenDown {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PhotoTakenDown value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PhotoTakenDown() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PhotoTakenDown value)  $default,){
final _that = this;
switch (_that) {
case _PhotoTakenDown():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PhotoTakenDown value)?  $default,){
final _that = this;
switch (_that) {
case _PhotoTakenDown() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String reason,  DateTime? at)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PhotoTakenDown() when $default != null:
return $default(_that.reason,_that.at);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String reason,  DateTime? at)  $default,) {final _that = this;
switch (_that) {
case _PhotoTakenDown():
return $default(_that.reason,_that.at);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String reason,  DateTime? at)?  $default,) {final _that = this;
switch (_that) {
case _PhotoTakenDown() when $default != null:
return $default(_that.reason,_that.at);case _:
  return null;

}
}

}

/// @nodoc


class _PhotoTakenDown implements PhotoTakenDown {
  const _PhotoTakenDown({required this.reason, this.at});
  

@override final  String reason;
@override final  DateTime? at;

/// Create a copy of PhotoTakenDown
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PhotoTakenDownCopyWith<_PhotoTakenDown> get copyWith => __$PhotoTakenDownCopyWithImpl<_PhotoTakenDown>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PhotoTakenDown&&(identical(other.reason, reason) || other.reason == reason)&&(identical(other.at, at) || other.at == at));
}


@override
int get hashCode {
    return Object.hash(runtimeType,reason,at);
}

@override
String toString() {
    return 'PhotoTakenDown(reason: $reason, at: $at)';
}


}

/// @nodoc
abstract mixin class _$PhotoTakenDownCopyWith<$Res> implements $PhotoTakenDownCopyWith<$Res> {
  factory _$PhotoTakenDownCopyWith(_PhotoTakenDown value, $Res Function(_PhotoTakenDown) _then) = __$PhotoTakenDownCopyWithImpl;
@override @useResult
$Res call({
 String reason, DateTime? at
});




}
/// @nodoc
class __$PhotoTakenDownCopyWithImpl<$Res>
    implements _$PhotoTakenDownCopyWith<$Res> {
  __$PhotoTakenDownCopyWithImpl(this._self, this._then);

  final _PhotoTakenDown _self;
  final $Res Function(_PhotoTakenDown) _then;

/// Create a copy of PhotoTakenDown
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? reason = null,Object? at = freezed,}) {
  return _then(_PhotoTakenDown(
reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String,at: freezed == at ? _self.at : at // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

/// @nodoc
mixin _$CatalogPhoto {

 String get id; String get path; String get smallPath;/// The public addresses of both files; null when they cannot be built
/// (the screen draws the neutral image).
 String? get url; String? get smallUrl;/// For the screen reader.
 String? get description;/// Portfolio only.
 String? get title; String? get tag; String? get serviceId; int get position; PhotoTakenDown? get takenDown;
/// Create a copy of CatalogPhoto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CatalogPhotoCopyWith<CatalogPhoto> get copyWith => _$CatalogPhotoCopyWithImpl<CatalogPhoto>(this as CatalogPhoto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as CatalogPhoto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CatalogPhoto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.path, _this.path) || other.path == _this.path)&&(identical(other.smallPath, _this.smallPath) || other.smallPath == _this.smallPath)&&(identical(other.url, _this.url) || other.url == _this.url)&&(identical(other.smallUrl, _this.smallUrl) || other.smallUrl == _this.smallUrl)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.tag, _this.tag) || other.tag == _this.tag)&&(identical(other.serviceId, _this.serviceId) || other.serviceId == _this.serviceId)&&(identical(other.position, _this.position) || other.position == _this.position)&&(identical(other.takenDown, _this.takenDown) || other.takenDown == _this.takenDown));
}


@override
int get hashCode {
  final _this = this as CatalogPhoto;
  return Object.hash(runtimeType,_this.id,_this.path,_this.smallPath,_this.url,_this.smallUrl,_this.description,_this.title,_this.tag,_this.serviceId,_this.position,_this.takenDown);
}

@override
String toString() {
  final _this = this as CatalogPhoto;
  return 'CatalogPhoto(id: ${_this.id}, path: ${_this.path}, smallPath: ${_this.smallPath}, url: ${_this.url}, smallUrl: ${_this.smallUrl}, description: ${_this.description}, title: ${_this.title}, tag: ${_this.tag}, serviceId: ${_this.serviceId}, position: ${_this.position}, takenDown: ${_this.takenDown})';
}


}

/// @nodoc
abstract mixin class $CatalogPhotoCopyWith<$Res>  {
  factory $CatalogPhotoCopyWith(CatalogPhoto value, $Res Function(CatalogPhoto) _then) = _$CatalogPhotoCopyWithImpl;
@useResult
$Res call({
 String id, String path, String smallPath, String? url, String? smallUrl, String? description, String? title, String? tag, String? serviceId, int position, PhotoTakenDown? takenDown
});


$PhotoTakenDownCopyWith<$Res>? get takenDown;

}
/// @nodoc
class _$CatalogPhotoCopyWithImpl<$Res>
    implements $CatalogPhotoCopyWith<$Res> {
  _$CatalogPhotoCopyWithImpl(this._self, this._then);

  final CatalogPhoto _self;
  final $Res Function(CatalogPhoto) _then;

/// Create a copy of CatalogPhoto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? path = null,Object? smallPath = null,Object? url = freezed,Object? smallUrl = freezed,Object? description = freezed,Object? title = freezed,Object? tag = freezed,Object? serviceId = freezed,Object? position = null,Object? takenDown = freezed,}) {
  return _then(CatalogPhoto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,path: null == path ? _self.path : path // ignore: cast_nullable_to_non_nullable
as String,smallPath: null == smallPath ? _self.smallPath : smallPath // ignore: cast_nullable_to_non_nullable
as String,url: freezed == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String?,smallUrl: freezed == smallUrl ? _self.smallUrl : smallUrl // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,tag: freezed == tag ? _self.tag : tag // ignore: cast_nullable_to_non_nullable
as String?,serviceId: freezed == serviceId ? _self.serviceId : serviceId // ignore: cast_nullable_to_non_nullable
as String?,position: null == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as int,takenDown: freezed == takenDown ? _self.takenDown : takenDown // ignore: cast_nullable_to_non_nullable
as PhotoTakenDown?,
  ));
}
/// Create a copy of CatalogPhoto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PhotoTakenDownCopyWith<$Res>? get takenDown {
    if (_self.takenDown == null) {
    return null;
  }

  return $PhotoTakenDownCopyWith<$Res>(_self.takenDown!, (value) {
    return _then(_self.copyWith(takenDown: value));
  });
}
}


/// Adds pattern-matching-related methods to [CatalogPhoto].
extension CatalogPhotoPatterns on CatalogPhoto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CatalogPhoto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CatalogPhoto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CatalogPhoto value)  $default,){
final _that = this;
switch (_that) {
case _CatalogPhoto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CatalogPhoto value)?  $default,){
final _that = this;
switch (_that) {
case _CatalogPhoto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String path,  String smallPath,  String? url,  String? smallUrl,  String? description,  String? title,  String? tag,  String? serviceId,  int position,  PhotoTakenDown? takenDown)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CatalogPhoto() when $default != null:
return $default(_that.id,_that.path,_that.smallPath,_that.url,_that.smallUrl,_that.description,_that.title,_that.tag,_that.serviceId,_that.position,_that.takenDown);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String path,  String smallPath,  String? url,  String? smallUrl,  String? description,  String? title,  String? tag,  String? serviceId,  int position,  PhotoTakenDown? takenDown)  $default,) {final _that = this;
switch (_that) {
case _CatalogPhoto():
return $default(_that.id,_that.path,_that.smallPath,_that.url,_that.smallUrl,_that.description,_that.title,_that.tag,_that.serviceId,_that.position,_that.takenDown);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String path,  String smallPath,  String? url,  String? smallUrl,  String? description,  String? title,  String? tag,  String? serviceId,  int position,  PhotoTakenDown? takenDown)?  $default,) {final _that = this;
switch (_that) {
case _CatalogPhoto() when $default != null:
return $default(_that.id,_that.path,_that.smallPath,_that.url,_that.smallUrl,_that.description,_that.title,_that.tag,_that.serviceId,_that.position,_that.takenDown);case _:
  return null;

}
}

}

/// @nodoc


class _CatalogPhoto extends CatalogPhoto {
  const _CatalogPhoto({required this.id, required this.path, required this.smallPath, this.url, this.smallUrl, this.description, this.title, this.tag, this.serviceId, this.position = 0, this.takenDown}): super._();
  

@override final  String id;
@override final  String path;
@override final  String smallPath;
/// The public addresses of both files; null when they cannot be built
/// (the screen draws the neutral image).
@override final  String? url;
@override final  String? smallUrl;
/// For the screen reader.
@override final  String? description;
/// Portfolio only.
@override final  String? title;
@override final  String? tag;
@override final  String? serviceId;
@override@JsonKey() final  int position;
@override final  PhotoTakenDown? takenDown;

/// Create a copy of CatalogPhoto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CatalogPhotoCopyWith<_CatalogPhoto> get copyWith => __$CatalogPhotoCopyWithImpl<_CatalogPhoto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CatalogPhoto&&(identical(other.id, id) || other.id == id)&&(identical(other.path, path) || other.path == path)&&(identical(other.smallPath, smallPath) || other.smallPath == smallPath)&&(identical(other.url, url) || other.url == url)&&(identical(other.smallUrl, smallUrl) || other.smallUrl == smallUrl)&&(identical(other.description, description) || other.description == description)&&(identical(other.title, title) || other.title == title)&&(identical(other.tag, tag) || other.tag == tag)&&(identical(other.serviceId, serviceId) || other.serviceId == serviceId)&&(identical(other.position, position) || other.position == position)&&(identical(other.takenDown, takenDown) || other.takenDown == takenDown));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,path,smallPath,url,smallUrl,description,title,tag,serviceId,position,takenDown);
}

@override
String toString() {
    return 'CatalogPhoto(id: $id, path: $path, smallPath: $smallPath, url: $url, smallUrl: $smallUrl, description: $description, title: $title, tag: $tag, serviceId: $serviceId, position: $position, takenDown: $takenDown)';
}


}

/// @nodoc
abstract mixin class _$CatalogPhotoCopyWith<$Res> implements $CatalogPhotoCopyWith<$Res> {
  factory _$CatalogPhotoCopyWith(_CatalogPhoto value, $Res Function(_CatalogPhoto) _then) = __$CatalogPhotoCopyWithImpl;
@override @useResult
$Res call({
 String id, String path, String smallPath, String? url, String? smallUrl, String? description, String? title, String? tag, String? serviceId, int position, PhotoTakenDown? takenDown
});


@override $PhotoTakenDownCopyWith<$Res>? get takenDown;

}
/// @nodoc
class __$CatalogPhotoCopyWithImpl<$Res>
    implements _$CatalogPhotoCopyWith<$Res> {
  __$CatalogPhotoCopyWithImpl(this._self, this._then);

  final _CatalogPhoto _self;
  final $Res Function(_CatalogPhoto) _then;

/// Create a copy of CatalogPhoto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? path = null,Object? smallPath = null,Object? url = freezed,Object? smallUrl = freezed,Object? description = freezed,Object? title = freezed,Object? tag = freezed,Object? serviceId = freezed,Object? position = null,Object? takenDown = freezed,}) {
  return _then(_CatalogPhoto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,path: null == path ? _self.path : path // ignore: cast_nullable_to_non_nullable
as String,smallPath: null == smallPath ? _self.smallPath : smallPath // ignore: cast_nullable_to_non_nullable
as String,url: freezed == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String?,smallUrl: freezed == smallUrl ? _self.smallUrl : smallUrl // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,tag: freezed == tag ? _self.tag : tag // ignore: cast_nullable_to_non_nullable
as String?,serviceId: freezed == serviceId ? _self.serviceId : serviceId // ignore: cast_nullable_to_non_nullable
as String?,position: null == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as int,takenDown: freezed == takenDown ? _self.takenDown : takenDown // ignore: cast_nullable_to_non_nullable
as PhotoTakenDown?,
  ));
}

/// Create a copy of CatalogPhoto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PhotoTakenDownCopyWith<$Res>? get takenDown {
    if (_self.takenDown == null) {
    return null;
  }

  return $PhotoTakenDownCopyWith<$Res>(_self.takenDown!, (value) {
    return _then(_self.copyWith(takenDown: value));
  });
}
}

/// @nodoc
mixin _$PhotoLimits {

 int get gallery; int get portfolio; int get service;
/// Create a copy of PhotoLimits
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PhotoLimitsCopyWith<PhotoLimits> get copyWith => _$PhotoLimitsCopyWithImpl<PhotoLimits>(this as PhotoLimits, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PhotoLimits;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PhotoLimits&&(identical(other.gallery, _this.gallery) || other.gallery == _this.gallery)&&(identical(other.portfolio, _this.portfolio) || other.portfolio == _this.portfolio)&&(identical(other.service, _this.service) || other.service == _this.service));
}


@override
int get hashCode {
  final _this = this as PhotoLimits;
  return Object.hash(runtimeType,_this.gallery,_this.portfolio,_this.service);
}

@override
String toString() {
  final _this = this as PhotoLimits;
  return 'PhotoLimits(gallery: ${_this.gallery}, portfolio: ${_this.portfolio}, service: ${_this.service})';
}


}

/// @nodoc
abstract mixin class $PhotoLimitsCopyWith<$Res>  {
  factory $PhotoLimitsCopyWith(PhotoLimits value, $Res Function(PhotoLimits) _then) = _$PhotoLimitsCopyWithImpl;
@useResult
$Res call({
 int gallery, int portfolio, int service
});




}
/// @nodoc
class _$PhotoLimitsCopyWithImpl<$Res>
    implements $PhotoLimitsCopyWith<$Res> {
  _$PhotoLimitsCopyWithImpl(this._self, this._then);

  final PhotoLimits _self;
  final $Res Function(PhotoLimits) _then;

/// Create a copy of PhotoLimits
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? gallery = null,Object? portfolio = null,Object? service = null,}) {
  return _then(PhotoLimits(
gallery: null == gallery ? _self.gallery : gallery // ignore: cast_nullable_to_non_nullable
as int,portfolio: null == portfolio ? _self.portfolio : portfolio // ignore: cast_nullable_to_non_nullable
as int,service: null == service ? _self.service : service // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [PhotoLimits].
extension PhotoLimitsPatterns on PhotoLimits {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PhotoLimits value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PhotoLimits() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PhotoLimits value)  $default,){
final _that = this;
switch (_that) {
case _PhotoLimits():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PhotoLimits value)?  $default,){
final _that = this;
switch (_that) {
case _PhotoLimits() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int gallery,  int portfolio,  int service)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PhotoLimits() when $default != null:
return $default(_that.gallery,_that.portfolio,_that.service);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int gallery,  int portfolio,  int service)  $default,) {final _that = this;
switch (_that) {
case _PhotoLimits():
return $default(_that.gallery,_that.portfolio,_that.service);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int gallery,  int portfolio,  int service)?  $default,) {final _that = this;
switch (_that) {
case _PhotoLimits() when $default != null:
return $default(_that.gallery,_that.portfolio,_that.service);case _:
  return null;

}
}

}

/// @nodoc


class _PhotoLimits implements PhotoLimits {
  const _PhotoLimits({this.gallery = 12, this.portfolio = 30, this.service = 1});
  

@override@JsonKey() final  int gallery;
@override@JsonKey() final  int portfolio;
@override@JsonKey() final  int service;

/// Create a copy of PhotoLimits
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PhotoLimitsCopyWith<_PhotoLimits> get copyWith => __$PhotoLimitsCopyWithImpl<_PhotoLimits>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PhotoLimits&&(identical(other.gallery, gallery) || other.gallery == gallery)&&(identical(other.portfolio, portfolio) || other.portfolio == portfolio)&&(identical(other.service, service) || other.service == service));
}


@override
int get hashCode {
    return Object.hash(runtimeType,gallery,portfolio,service);
}

@override
String toString() {
    return 'PhotoLimits(gallery: $gallery, portfolio: $portfolio, service: $service)';
}


}

/// @nodoc
abstract mixin class _$PhotoLimitsCopyWith<$Res> implements $PhotoLimitsCopyWith<$Res> {
  factory _$PhotoLimitsCopyWith(_PhotoLimits value, $Res Function(_PhotoLimits) _then) = __$PhotoLimitsCopyWithImpl;
@override @useResult
$Res call({
 int gallery, int portfolio, int service
});




}
/// @nodoc
class __$PhotoLimitsCopyWithImpl<$Res>
    implements _$PhotoLimitsCopyWith<$Res> {
  __$PhotoLimitsCopyWithImpl(this._self, this._then);

  final _PhotoLimits _self;
  final $Res Function(_PhotoLimits) _then;

/// Create a copy of PhotoLimits
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? gallery = null,Object? portfolio = null,Object? service = null,}) {
  return _then(_PhotoLimits(
gallery: null == gallery ? _self.gallery : gallery // ignore: cast_nullable_to_non_nullable
as int,portfolio: null == portfolio ? _self.portfolio : portfolio // ignore: cast_nullable_to_non_nullable
as int,service: null == service ? _self.service : service // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
