// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'identity_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CatalogPhotoDto {

 String? get id; String? get path; String? get smallPath; String? get description; String? get title; String? get tag; String? get serviceId; int? get position; String? get takenDownReason; DateTime? get takenDownAt; bool get takenDown;
/// Create a copy of CatalogPhotoDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CatalogPhotoDtoCopyWith<CatalogPhotoDto> get copyWith => _$CatalogPhotoDtoCopyWithImpl<CatalogPhotoDto>(this as CatalogPhotoDto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as CatalogPhotoDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CatalogPhotoDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.path, _this.path) || other.path == _this.path)&&(identical(other.smallPath, _this.smallPath) || other.smallPath == _this.smallPath)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.tag, _this.tag) || other.tag == _this.tag)&&(identical(other.serviceId, _this.serviceId) || other.serviceId == _this.serviceId)&&(identical(other.position, _this.position) || other.position == _this.position)&&(identical(other.takenDownReason, _this.takenDownReason) || other.takenDownReason == _this.takenDownReason)&&(identical(other.takenDownAt, _this.takenDownAt) || other.takenDownAt == _this.takenDownAt)&&(identical(other.takenDown, _this.takenDown) || other.takenDown == _this.takenDown));
}


@override
int get hashCode {
  final _this = this as CatalogPhotoDto;
  return Object.hash(runtimeType,_this.id,_this.path,_this.smallPath,_this.description,_this.title,_this.tag,_this.serviceId,_this.position,_this.takenDownReason,_this.takenDownAt,_this.takenDown);
}

@override
String toString() {
  final _this = this as CatalogPhotoDto;
  return 'CatalogPhotoDto(id: ${_this.id}, path: ${_this.path}, smallPath: ${_this.smallPath}, description: ${_this.description}, title: ${_this.title}, tag: ${_this.tag}, serviceId: ${_this.serviceId}, position: ${_this.position}, takenDownReason: ${_this.takenDownReason}, takenDownAt: ${_this.takenDownAt}, takenDown: ${_this.takenDown})';
}


}

/// @nodoc
abstract mixin class $CatalogPhotoDtoCopyWith<$Res>  {
  factory $CatalogPhotoDtoCopyWith(CatalogPhotoDto value, $Res Function(CatalogPhotoDto) _then) = _$CatalogPhotoDtoCopyWithImpl;
@useResult
$Res call({
 String? id, String? path, String? smallPath, String? description, String? title, String? tag, String? serviceId, int? position, String? takenDownReason, DateTime? takenDownAt, bool takenDown
});




}
/// @nodoc
class _$CatalogPhotoDtoCopyWithImpl<$Res>
    implements $CatalogPhotoDtoCopyWith<$Res> {
  _$CatalogPhotoDtoCopyWithImpl(this._self, this._then);

  final CatalogPhotoDto _self;
  final $Res Function(CatalogPhotoDto) _then;

/// Create a copy of CatalogPhotoDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? path = freezed,Object? smallPath = freezed,Object? description = freezed,Object? title = freezed,Object? tag = freezed,Object? serviceId = freezed,Object? position = freezed,Object? takenDownReason = freezed,Object? takenDownAt = freezed,Object? takenDown = null,}) {
  return _then(CatalogPhotoDto(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,path: freezed == path ? _self.path : path // ignore: cast_nullable_to_non_nullable
as String?,smallPath: freezed == smallPath ? _self.smallPath : smallPath // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,tag: freezed == tag ? _self.tag : tag // ignore: cast_nullable_to_non_nullable
as String?,serviceId: freezed == serviceId ? _self.serviceId : serviceId // ignore: cast_nullable_to_non_nullable
as String?,position: freezed == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as int?,takenDownReason: freezed == takenDownReason ? _self.takenDownReason : takenDownReason // ignore: cast_nullable_to_non_nullable
as String?,takenDownAt: freezed == takenDownAt ? _self.takenDownAt : takenDownAt // ignore: cast_nullable_to_non_nullable
as DateTime?,takenDown: null == takenDown ? _self.takenDown : takenDown // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [CatalogPhotoDto].
extension CatalogPhotoDtoPatterns on CatalogPhotoDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CatalogPhotoDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CatalogPhotoDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CatalogPhotoDto value)  $default,){
final _that = this;
switch (_that) {
case _CatalogPhotoDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CatalogPhotoDto value)?  $default,){
final _that = this;
switch (_that) {
case _CatalogPhotoDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? id,  String? path,  String? smallPath,  String? description,  String? title,  String? tag,  String? serviceId,  int? position,  String? takenDownReason,  DateTime? takenDownAt,  bool takenDown)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CatalogPhotoDto() when $default != null:
return $default(_that.id,_that.path,_that.smallPath,_that.description,_that.title,_that.tag,_that.serviceId,_that.position,_that.takenDownReason,_that.takenDownAt,_that.takenDown);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? id,  String? path,  String? smallPath,  String? description,  String? title,  String? tag,  String? serviceId,  int? position,  String? takenDownReason,  DateTime? takenDownAt,  bool takenDown)  $default,) {final _that = this;
switch (_that) {
case _CatalogPhotoDto():
return $default(_that.id,_that.path,_that.smallPath,_that.description,_that.title,_that.tag,_that.serviceId,_that.position,_that.takenDownReason,_that.takenDownAt,_that.takenDown);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? id,  String? path,  String? smallPath,  String? description,  String? title,  String? tag,  String? serviceId,  int? position,  String? takenDownReason,  DateTime? takenDownAt,  bool takenDown)?  $default,) {final _that = this;
switch (_that) {
case _CatalogPhotoDto() when $default != null:
return $default(_that.id,_that.path,_that.smallPath,_that.description,_that.title,_that.tag,_that.serviceId,_that.position,_that.takenDownReason,_that.takenDownAt,_that.takenDown);case _:
  return null;

}
}

}

/// @nodoc


class _CatalogPhotoDto implements CatalogPhotoDto {
  const _CatalogPhotoDto({this.id, this.path, this.smallPath, this.description, this.title, this.tag, this.serviceId, this.position, this.takenDownReason, this.takenDownAt, this.takenDown = false});
  

@override final  String? id;
@override final  String? path;
@override final  String? smallPath;
@override final  String? description;
@override final  String? title;
@override final  String? tag;
@override final  String? serviceId;
@override final  int? position;
@override final  String? takenDownReason;
@override final  DateTime? takenDownAt;
@override@JsonKey() final  bool takenDown;

/// Create a copy of CatalogPhotoDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CatalogPhotoDtoCopyWith<_CatalogPhotoDto> get copyWith => __$CatalogPhotoDtoCopyWithImpl<_CatalogPhotoDto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CatalogPhotoDto&&(identical(other.id, id) || other.id == id)&&(identical(other.path, path) || other.path == path)&&(identical(other.smallPath, smallPath) || other.smallPath == smallPath)&&(identical(other.description, description) || other.description == description)&&(identical(other.title, title) || other.title == title)&&(identical(other.tag, tag) || other.tag == tag)&&(identical(other.serviceId, serviceId) || other.serviceId == serviceId)&&(identical(other.position, position) || other.position == position)&&(identical(other.takenDownReason, takenDownReason) || other.takenDownReason == takenDownReason)&&(identical(other.takenDownAt, takenDownAt) || other.takenDownAt == takenDownAt)&&(identical(other.takenDown, takenDown) || other.takenDown == takenDown));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,path,smallPath,description,title,tag,serviceId,position,takenDownReason,takenDownAt,takenDown);
}

@override
String toString() {
    return 'CatalogPhotoDto(id: $id, path: $path, smallPath: $smallPath, description: $description, title: $title, tag: $tag, serviceId: $serviceId, position: $position, takenDownReason: $takenDownReason, takenDownAt: $takenDownAt, takenDown: $takenDown)';
}


}

/// @nodoc
abstract mixin class _$CatalogPhotoDtoCopyWith<$Res> implements $CatalogPhotoDtoCopyWith<$Res> {
  factory _$CatalogPhotoDtoCopyWith(_CatalogPhotoDto value, $Res Function(_CatalogPhotoDto) _then) = __$CatalogPhotoDtoCopyWithImpl;
@override @useResult
$Res call({
 String? id, String? path, String? smallPath, String? description, String? title, String? tag, String? serviceId, int? position, String? takenDownReason, DateTime? takenDownAt, bool takenDown
});




}
/// @nodoc
class __$CatalogPhotoDtoCopyWithImpl<$Res>
    implements _$CatalogPhotoDtoCopyWith<$Res> {
  __$CatalogPhotoDtoCopyWithImpl(this._self, this._then);

  final _CatalogPhotoDto _self;
  final $Res Function(_CatalogPhotoDto) _then;

/// Create a copy of CatalogPhotoDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? path = freezed,Object? smallPath = freezed,Object? description = freezed,Object? title = freezed,Object? tag = freezed,Object? serviceId = freezed,Object? position = freezed,Object? takenDownReason = freezed,Object? takenDownAt = freezed,Object? takenDown = null,}) {
  return _then(_CatalogPhotoDto(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,path: freezed == path ? _self.path : path // ignore: cast_nullable_to_non_nullable
as String?,smallPath: freezed == smallPath ? _self.smallPath : smallPath // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,tag: freezed == tag ? _self.tag : tag // ignore: cast_nullable_to_non_nullable
as String?,serviceId: freezed == serviceId ? _self.serviceId : serviceId // ignore: cast_nullable_to_non_nullable
as String?,position: freezed == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as int?,takenDownReason: freezed == takenDownReason ? _self.takenDownReason : takenDownReason // ignore: cast_nullable_to_non_nullable
as String?,takenDownAt: freezed == takenDownAt ? _self.takenDownAt : takenDownAt // ignore: cast_nullable_to_non_nullable
as DateTime?,takenDown: null == takenDown ? _self.takenDown : takenDown // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
mixin _$SalonIdentityDto {

 bool get canEdit; String? get name; String? get accentColor; String? get tagline; String? get initials; String? get suggestedInitials; String? get description; String? get instagramHandle; List<String> get amenities; List<String> get paymentMethods; CatalogPhotoDto? get logo; CatalogPhotoDto? get cover; List<CatalogPhotoDto> get gallery; int? get galleryLimit; int? get portfolioLimit; int? get serviceLimit;
/// Create a copy of SalonIdentityDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SalonIdentityDtoCopyWith<SalonIdentityDto> get copyWith => _$SalonIdentityDtoCopyWithImpl<SalonIdentityDto>(this as SalonIdentityDto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SalonIdentityDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SalonIdentityDto&&(identical(other.canEdit, _this.canEdit) || other.canEdit == _this.canEdit)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.accentColor, _this.accentColor) || other.accentColor == _this.accentColor)&&(identical(other.tagline, _this.tagline) || other.tagline == _this.tagline)&&(identical(other.initials, _this.initials) || other.initials == _this.initials)&&(identical(other.suggestedInitials, _this.suggestedInitials) || other.suggestedInitials == _this.suggestedInitials)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.instagramHandle, _this.instagramHandle) || other.instagramHandle == _this.instagramHandle)&&const DeepCollectionEquality().equals(other.amenities, _this.amenities)&&const DeepCollectionEquality().equals(other.paymentMethods, _this.paymentMethods)&&(identical(other.logo, _this.logo) || other.logo == _this.logo)&&(identical(other.cover, _this.cover) || other.cover == _this.cover)&&const DeepCollectionEquality().equals(other.gallery, _this.gallery)&&(identical(other.galleryLimit, _this.galleryLimit) || other.galleryLimit == _this.galleryLimit)&&(identical(other.portfolioLimit, _this.portfolioLimit) || other.portfolioLimit == _this.portfolioLimit)&&(identical(other.serviceLimit, _this.serviceLimit) || other.serviceLimit == _this.serviceLimit));
}


@override
int get hashCode {
  final _this = this as SalonIdentityDto;
  return Object.hash(runtimeType,_this.canEdit,_this.name,_this.accentColor,_this.tagline,_this.initials,_this.suggestedInitials,_this.description,_this.instagramHandle,const DeepCollectionEquality().hash(_this.amenities),const DeepCollectionEquality().hash(_this.paymentMethods),_this.logo,_this.cover,const DeepCollectionEquality().hash(_this.gallery),_this.galleryLimit,_this.portfolioLimit,_this.serviceLimit);
}

@override
String toString() {
  final _this = this as SalonIdentityDto;
  return 'SalonIdentityDto(canEdit: ${_this.canEdit}, name: ${_this.name}, accentColor: ${_this.accentColor}, tagline: ${_this.tagline}, initials: ${_this.initials}, suggestedInitials: ${_this.suggestedInitials}, description: ${_this.description}, instagramHandle: ${_this.instagramHandle}, amenities: ${_this.amenities}, paymentMethods: ${_this.paymentMethods}, logo: ${_this.logo}, cover: ${_this.cover}, gallery: ${_this.gallery}, galleryLimit: ${_this.galleryLimit}, portfolioLimit: ${_this.portfolioLimit}, serviceLimit: ${_this.serviceLimit})';
}


}

/// @nodoc
abstract mixin class $SalonIdentityDtoCopyWith<$Res>  {
  factory $SalonIdentityDtoCopyWith(SalonIdentityDto value, $Res Function(SalonIdentityDto) _then) = _$SalonIdentityDtoCopyWithImpl;
@useResult
$Res call({
 bool canEdit, String? name, String? accentColor, String? tagline, String? initials, String? suggestedInitials, String? description, String? instagramHandle, List<String> amenities, List<String> paymentMethods, CatalogPhotoDto? logo, CatalogPhotoDto? cover, List<CatalogPhotoDto> gallery, int? galleryLimit, int? portfolioLimit, int? serviceLimit
});


$CatalogPhotoDtoCopyWith<$Res>? get logo;$CatalogPhotoDtoCopyWith<$Res>? get cover;

}
/// @nodoc
class _$SalonIdentityDtoCopyWithImpl<$Res>
    implements $SalonIdentityDtoCopyWith<$Res> {
  _$SalonIdentityDtoCopyWithImpl(this._self, this._then);

  final SalonIdentityDto _self;
  final $Res Function(SalonIdentityDto) _then;

/// Create a copy of SalonIdentityDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? canEdit = null,Object? name = freezed,Object? accentColor = freezed,Object? tagline = freezed,Object? initials = freezed,Object? suggestedInitials = freezed,Object? description = freezed,Object? instagramHandle = freezed,Object? amenities = null,Object? paymentMethods = null,Object? logo = freezed,Object? cover = freezed,Object? gallery = null,Object? galleryLimit = freezed,Object? portfolioLimit = freezed,Object? serviceLimit = freezed,}) {
  return _then(SalonIdentityDto(
canEdit: null == canEdit ? _self.canEdit : canEdit // ignore: cast_nullable_to_non_nullable
as bool,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,accentColor: freezed == accentColor ? _self.accentColor : accentColor // ignore: cast_nullable_to_non_nullable
as String?,tagline: freezed == tagline ? _self.tagline : tagline // ignore: cast_nullable_to_non_nullable
as String?,initials: freezed == initials ? _self.initials : initials // ignore: cast_nullable_to_non_nullable
as String?,suggestedInitials: freezed == suggestedInitials ? _self.suggestedInitials : suggestedInitials // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,instagramHandle: freezed == instagramHandle ? _self.instagramHandle : instagramHandle // ignore: cast_nullable_to_non_nullable
as String?,amenities: null == amenities ? _self.amenities : amenities // ignore: cast_nullable_to_non_nullable
as List<String>,paymentMethods: null == paymentMethods ? _self.paymentMethods : paymentMethods // ignore: cast_nullable_to_non_nullable
as List<String>,logo: freezed == logo ? _self.logo : logo // ignore: cast_nullable_to_non_nullable
as CatalogPhotoDto?,cover: freezed == cover ? _self.cover : cover // ignore: cast_nullable_to_non_nullable
as CatalogPhotoDto?,gallery: null == gallery ? _self.gallery : gallery // ignore: cast_nullable_to_non_nullable
as List<CatalogPhotoDto>,galleryLimit: freezed == galleryLimit ? _self.galleryLimit : galleryLimit // ignore: cast_nullable_to_non_nullable
as int?,portfolioLimit: freezed == portfolioLimit ? _self.portfolioLimit : portfolioLimit // ignore: cast_nullable_to_non_nullable
as int?,serviceLimit: freezed == serviceLimit ? _self.serviceLimit : serviceLimit // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}
/// Create a copy of SalonIdentityDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CatalogPhotoDtoCopyWith<$Res>? get logo {
    if (_self.logo == null) {
    return null;
  }

  return $CatalogPhotoDtoCopyWith<$Res>(_self.logo!, (value) {
    return _then(_self.copyWith(logo: value));
  });
}/// Create a copy of SalonIdentityDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CatalogPhotoDtoCopyWith<$Res>? get cover {
    if (_self.cover == null) {
    return null;
  }

  return $CatalogPhotoDtoCopyWith<$Res>(_self.cover!, (value) {
    return _then(_self.copyWith(cover: value));
  });
}
}


/// Adds pattern-matching-related methods to [SalonIdentityDto].
extension SalonIdentityDtoPatterns on SalonIdentityDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SalonIdentityDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SalonIdentityDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SalonIdentityDto value)  $default,){
final _that = this;
switch (_that) {
case _SalonIdentityDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SalonIdentityDto value)?  $default,){
final _that = this;
switch (_that) {
case _SalonIdentityDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool canEdit,  String? name,  String? accentColor,  String? tagline,  String? initials,  String? suggestedInitials,  String? description,  String? instagramHandle,  List<String> amenities,  List<String> paymentMethods,  CatalogPhotoDto? logo,  CatalogPhotoDto? cover,  List<CatalogPhotoDto> gallery,  int? galleryLimit,  int? portfolioLimit,  int? serviceLimit)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SalonIdentityDto() when $default != null:
return $default(_that.canEdit,_that.name,_that.accentColor,_that.tagline,_that.initials,_that.suggestedInitials,_that.description,_that.instagramHandle,_that.amenities,_that.paymentMethods,_that.logo,_that.cover,_that.gallery,_that.galleryLimit,_that.portfolioLimit,_that.serviceLimit);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool canEdit,  String? name,  String? accentColor,  String? tagline,  String? initials,  String? suggestedInitials,  String? description,  String? instagramHandle,  List<String> amenities,  List<String> paymentMethods,  CatalogPhotoDto? logo,  CatalogPhotoDto? cover,  List<CatalogPhotoDto> gallery,  int? galleryLimit,  int? portfolioLimit,  int? serviceLimit)  $default,) {final _that = this;
switch (_that) {
case _SalonIdentityDto():
return $default(_that.canEdit,_that.name,_that.accentColor,_that.tagline,_that.initials,_that.suggestedInitials,_that.description,_that.instagramHandle,_that.amenities,_that.paymentMethods,_that.logo,_that.cover,_that.gallery,_that.galleryLimit,_that.portfolioLimit,_that.serviceLimit);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool canEdit,  String? name,  String? accentColor,  String? tagline,  String? initials,  String? suggestedInitials,  String? description,  String? instagramHandle,  List<String> amenities,  List<String> paymentMethods,  CatalogPhotoDto? logo,  CatalogPhotoDto? cover,  List<CatalogPhotoDto> gallery,  int? galleryLimit,  int? portfolioLimit,  int? serviceLimit)?  $default,) {final _that = this;
switch (_that) {
case _SalonIdentityDto() when $default != null:
return $default(_that.canEdit,_that.name,_that.accentColor,_that.tagline,_that.initials,_that.suggestedInitials,_that.description,_that.instagramHandle,_that.amenities,_that.paymentMethods,_that.logo,_that.cover,_that.gallery,_that.galleryLimit,_that.portfolioLimit,_that.serviceLimit);case _:
  return null;

}
}

}

/// @nodoc


class _SalonIdentityDto implements SalonIdentityDto {
  const _SalonIdentityDto({this.canEdit = false, this.name, this.accentColor, this.tagline, this.initials, this.suggestedInitials, this.description, this.instagramHandle,  List<String> amenities = const [],  List<String> paymentMethods = const [], this.logo, this.cover,  List<CatalogPhotoDto> gallery = const [], this.galleryLimit, this.portfolioLimit, this.serviceLimit}): _amenities = amenities,_paymentMethods = paymentMethods,_gallery = gallery;
  

@override@JsonKey() final  bool canEdit;
@override final  String? name;
@override final  String? accentColor;
@override final  String? tagline;
@override final  String? initials;
@override final  String? suggestedInitials;
@override final  String? description;
@override final  String? instagramHandle;
 final  List<String> _amenities;
@override@JsonKey() List<String> get amenities {
  if (_amenities is EqualUnmodifiableListView) return _amenities;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_amenities);
}

 final  List<String> _paymentMethods;
@override@JsonKey() List<String> get paymentMethods {
  if (_paymentMethods is EqualUnmodifiableListView) return _paymentMethods;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_paymentMethods);
}

@override final  CatalogPhotoDto? logo;
@override final  CatalogPhotoDto? cover;
 final  List<CatalogPhotoDto> _gallery;
@override@JsonKey() List<CatalogPhotoDto> get gallery {
  if (_gallery is EqualUnmodifiableListView) return _gallery;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_gallery);
}

@override final  int? galleryLimit;
@override final  int? portfolioLimit;
@override final  int? serviceLimit;

/// Create a copy of SalonIdentityDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SalonIdentityDtoCopyWith<_SalonIdentityDto> get copyWith => __$SalonIdentityDtoCopyWithImpl<_SalonIdentityDto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SalonIdentityDto&&(identical(other.canEdit, canEdit) || other.canEdit == canEdit)&&(identical(other.name, name) || other.name == name)&&(identical(other.accentColor, accentColor) || other.accentColor == accentColor)&&(identical(other.tagline, tagline) || other.tagline == tagline)&&(identical(other.initials, initials) || other.initials == initials)&&(identical(other.suggestedInitials, suggestedInitials) || other.suggestedInitials == suggestedInitials)&&(identical(other.description, description) || other.description == description)&&(identical(other.instagramHandle, instagramHandle) || other.instagramHandle == instagramHandle)&&const DeepCollectionEquality().equals(other.amenities, _amenities)&&const DeepCollectionEquality().equals(other.paymentMethods, _paymentMethods)&&(identical(other.logo, logo) || other.logo == logo)&&(identical(other.cover, cover) || other.cover == cover)&&const DeepCollectionEquality().equals(other.gallery, _gallery)&&(identical(other.galleryLimit, galleryLimit) || other.galleryLimit == galleryLimit)&&(identical(other.portfolioLimit, portfolioLimit) || other.portfolioLimit == portfolioLimit)&&(identical(other.serviceLimit, serviceLimit) || other.serviceLimit == serviceLimit));
}


@override
int get hashCode {
    return Object.hash(runtimeType,canEdit,name,accentColor,tagline,initials,suggestedInitials,description,instagramHandle,const DeepCollectionEquality().hash(_amenities),const DeepCollectionEquality().hash(_paymentMethods),logo,cover,const DeepCollectionEquality().hash(_gallery),galleryLimit,portfolioLimit,serviceLimit);
}

@override
String toString() {
    return 'SalonIdentityDto(canEdit: $canEdit, name: $name, accentColor: $accentColor, tagline: $tagline, initials: $initials, suggestedInitials: $suggestedInitials, description: $description, instagramHandle: $instagramHandle, amenities: $amenities, paymentMethods: $paymentMethods, logo: $logo, cover: $cover, gallery: $gallery, galleryLimit: $galleryLimit, portfolioLimit: $portfolioLimit, serviceLimit: $serviceLimit)';
}


}

/// @nodoc
abstract mixin class _$SalonIdentityDtoCopyWith<$Res> implements $SalonIdentityDtoCopyWith<$Res> {
  factory _$SalonIdentityDtoCopyWith(_SalonIdentityDto value, $Res Function(_SalonIdentityDto) _then) = __$SalonIdentityDtoCopyWithImpl;
@override @useResult
$Res call({
 bool canEdit, String? name, String? accentColor, String? tagline, String? initials, String? suggestedInitials, String? description, String? instagramHandle, List<String> amenities, List<String> paymentMethods, CatalogPhotoDto? logo, CatalogPhotoDto? cover, List<CatalogPhotoDto> gallery, int? galleryLimit, int? portfolioLimit, int? serviceLimit
});


@override $CatalogPhotoDtoCopyWith<$Res>? get logo;@override $CatalogPhotoDtoCopyWith<$Res>? get cover;

}
/// @nodoc
class __$SalonIdentityDtoCopyWithImpl<$Res>
    implements _$SalonIdentityDtoCopyWith<$Res> {
  __$SalonIdentityDtoCopyWithImpl(this._self, this._then);

  final _SalonIdentityDto _self;
  final $Res Function(_SalonIdentityDto) _then;

/// Create a copy of SalonIdentityDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? canEdit = null,Object? name = freezed,Object? accentColor = freezed,Object? tagline = freezed,Object? initials = freezed,Object? suggestedInitials = freezed,Object? description = freezed,Object? instagramHandle = freezed,Object? amenities = null,Object? paymentMethods = null,Object? logo = freezed,Object? cover = freezed,Object? gallery = null,Object? galleryLimit = freezed,Object? portfolioLimit = freezed,Object? serviceLimit = freezed,}) {
  return _then(_SalonIdentityDto(
canEdit: null == canEdit ? _self.canEdit : canEdit // ignore: cast_nullable_to_non_nullable
as bool,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,accentColor: freezed == accentColor ? _self.accentColor : accentColor // ignore: cast_nullable_to_non_nullable
as String?,tagline: freezed == tagline ? _self.tagline : tagline // ignore: cast_nullable_to_non_nullable
as String?,initials: freezed == initials ? _self.initials : initials // ignore: cast_nullable_to_non_nullable
as String?,suggestedInitials: freezed == suggestedInitials ? _self.suggestedInitials : suggestedInitials // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,instagramHandle: freezed == instagramHandle ? _self.instagramHandle : instagramHandle // ignore: cast_nullable_to_non_nullable
as String?,amenities: null == amenities ? _self._amenities : amenities // ignore: cast_nullable_to_non_nullable
as List<String>,paymentMethods: null == paymentMethods ? _self._paymentMethods : paymentMethods // ignore: cast_nullable_to_non_nullable
as List<String>,logo: freezed == logo ? _self.logo : logo // ignore: cast_nullable_to_non_nullable
as CatalogPhotoDto?,cover: freezed == cover ? _self.cover : cover // ignore: cast_nullable_to_non_nullable
as CatalogPhotoDto?,gallery: null == gallery ? _self._gallery : gallery // ignore: cast_nullable_to_non_nullable
as List<CatalogPhotoDto>,galleryLimit: freezed == galleryLimit ? _self.galleryLimit : galleryLimit // ignore: cast_nullable_to_non_nullable
as int?,portfolioLimit: freezed == portfolioLimit ? _self.portfolioLimit : portfolioLimit // ignore: cast_nullable_to_non_nullable
as int?,serviceLimit: freezed == serviceLimit ? _self.serviceLimit : serviceLimit // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

/// Create a copy of SalonIdentityDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CatalogPhotoDtoCopyWith<$Res>? get logo {
    if (_self.logo == null) {
    return null;
  }

  return $CatalogPhotoDtoCopyWith<$Res>(_self.logo!, (value) {
    return _then(_self.copyWith(logo: value));
  });
}/// Create a copy of SalonIdentityDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CatalogPhotoDtoCopyWith<$Res>? get cover {
    if (_self.cover == null) {
    return null;
  }

  return $CatalogPhotoDtoCopyWith<$Res>(_self.cover!, (value) {
    return _then(_self.copyWith(cover: value));
  });
}
}

/// @nodoc
mixin _$ColorSuggestionDto {

 String? get chosen; bool get valid; String? get suggested;
/// Create a copy of ColorSuggestionDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ColorSuggestionDtoCopyWith<ColorSuggestionDto> get copyWith => _$ColorSuggestionDtoCopyWithImpl<ColorSuggestionDto>(this as ColorSuggestionDto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ColorSuggestionDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ColorSuggestionDto&&(identical(other.chosen, _this.chosen) || other.chosen == _this.chosen)&&(identical(other.valid, _this.valid) || other.valid == _this.valid)&&(identical(other.suggested, _this.suggested) || other.suggested == _this.suggested));
}


@override
int get hashCode {
  final _this = this as ColorSuggestionDto;
  return Object.hash(runtimeType,_this.chosen,_this.valid,_this.suggested);
}

@override
String toString() {
  final _this = this as ColorSuggestionDto;
  return 'ColorSuggestionDto(chosen: ${_this.chosen}, valid: ${_this.valid}, suggested: ${_this.suggested})';
}


}

/// @nodoc
abstract mixin class $ColorSuggestionDtoCopyWith<$Res>  {
  factory $ColorSuggestionDtoCopyWith(ColorSuggestionDto value, $Res Function(ColorSuggestionDto) _then) = _$ColorSuggestionDtoCopyWithImpl;
@useResult
$Res call({
 String? chosen, bool valid, String? suggested
});




}
/// @nodoc
class _$ColorSuggestionDtoCopyWithImpl<$Res>
    implements $ColorSuggestionDtoCopyWith<$Res> {
  _$ColorSuggestionDtoCopyWithImpl(this._self, this._then);

  final ColorSuggestionDto _self;
  final $Res Function(ColorSuggestionDto) _then;

/// Create a copy of ColorSuggestionDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? chosen = freezed,Object? valid = null,Object? suggested = freezed,}) {
  return _then(ColorSuggestionDto(
chosen: freezed == chosen ? _self.chosen : chosen // ignore: cast_nullable_to_non_nullable
as String?,valid: null == valid ? _self.valid : valid // ignore: cast_nullable_to_non_nullable
as bool,suggested: freezed == suggested ? _self.suggested : suggested // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ColorSuggestionDto].
extension ColorSuggestionDtoPatterns on ColorSuggestionDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ColorSuggestionDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ColorSuggestionDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ColorSuggestionDto value)  $default,){
final _that = this;
switch (_that) {
case _ColorSuggestionDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ColorSuggestionDto value)?  $default,){
final _that = this;
switch (_that) {
case _ColorSuggestionDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? chosen,  bool valid,  String? suggested)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ColorSuggestionDto() when $default != null:
return $default(_that.chosen,_that.valid,_that.suggested);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? chosen,  bool valid,  String? suggested)  $default,) {final _that = this;
switch (_that) {
case _ColorSuggestionDto():
return $default(_that.chosen,_that.valid,_that.suggested);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? chosen,  bool valid,  String? suggested)?  $default,) {final _that = this;
switch (_that) {
case _ColorSuggestionDto() when $default != null:
return $default(_that.chosen,_that.valid,_that.suggested);case _:
  return null;

}
}

}

/// @nodoc


class _ColorSuggestionDto implements ColorSuggestionDto {
  const _ColorSuggestionDto({this.chosen, this.valid = false, this.suggested});
  

@override final  String? chosen;
@override@JsonKey() final  bool valid;
@override final  String? suggested;

/// Create a copy of ColorSuggestionDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ColorSuggestionDtoCopyWith<_ColorSuggestionDto> get copyWith => __$ColorSuggestionDtoCopyWithImpl<_ColorSuggestionDto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ColorSuggestionDto&&(identical(other.chosen, chosen) || other.chosen == chosen)&&(identical(other.valid, valid) || other.valid == valid)&&(identical(other.suggested, suggested) || other.suggested == suggested));
}


@override
int get hashCode {
    return Object.hash(runtimeType,chosen,valid,suggested);
}

@override
String toString() {
    return 'ColorSuggestionDto(chosen: $chosen, valid: $valid, suggested: $suggested)';
}


}

/// @nodoc
abstract mixin class _$ColorSuggestionDtoCopyWith<$Res> implements $ColorSuggestionDtoCopyWith<$Res> {
  factory _$ColorSuggestionDtoCopyWith(_ColorSuggestionDto value, $Res Function(_ColorSuggestionDto) _then) = __$ColorSuggestionDtoCopyWithImpl;
@override @useResult
$Res call({
 String? chosen, bool valid, String? suggested
});




}
/// @nodoc
class __$ColorSuggestionDtoCopyWithImpl<$Res>
    implements _$ColorSuggestionDtoCopyWith<$Res> {
  __$ColorSuggestionDtoCopyWithImpl(this._self, this._then);

  final _ColorSuggestionDto _self;
  final $Res Function(_ColorSuggestionDto) _then;

/// Create a copy of ColorSuggestionDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? chosen = freezed,Object? valid = null,Object? suggested = freezed,}) {
  return _then(_ColorSuggestionDto(
chosen: freezed == chosen ? _self.chosen : chosen // ignore: cast_nullable_to_non_nullable
as String?,valid: null == valid ? _self.valid : valid // ignore: cast_nullable_to_non_nullable
as bool,suggested: freezed == suggested ? _self.suggested : suggested // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$ServicePhotoDto {

 String? get id; String? get name; String? get status; CatalogPhotoDto? get photo;
/// Create a copy of ServicePhotoDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ServicePhotoDtoCopyWith<ServicePhotoDto> get copyWith => _$ServicePhotoDtoCopyWithImpl<ServicePhotoDto>(this as ServicePhotoDto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ServicePhotoDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ServicePhotoDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.photo, _this.photo) || other.photo == _this.photo));
}


@override
int get hashCode {
  final _this = this as ServicePhotoDto;
  return Object.hash(runtimeType,_this.id,_this.name,_this.status,_this.photo);
}

@override
String toString() {
  final _this = this as ServicePhotoDto;
  return 'ServicePhotoDto(id: ${_this.id}, name: ${_this.name}, status: ${_this.status}, photo: ${_this.photo})';
}


}

/// @nodoc
abstract mixin class $ServicePhotoDtoCopyWith<$Res>  {
  factory $ServicePhotoDtoCopyWith(ServicePhotoDto value, $Res Function(ServicePhotoDto) _then) = _$ServicePhotoDtoCopyWithImpl;
@useResult
$Res call({
 String? id, String? name, String? status, CatalogPhotoDto? photo
});


$CatalogPhotoDtoCopyWith<$Res>? get photo;

}
/// @nodoc
class _$ServicePhotoDtoCopyWithImpl<$Res>
    implements $ServicePhotoDtoCopyWith<$Res> {
  _$ServicePhotoDtoCopyWithImpl(this._self, this._then);

  final ServicePhotoDto _self;
  final $Res Function(ServicePhotoDto) _then;

/// Create a copy of ServicePhotoDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? name = freezed,Object? status = freezed,Object? photo = freezed,}) {
  return _then(ServicePhotoDto(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String?,photo: freezed == photo ? _self.photo : photo // ignore: cast_nullable_to_non_nullable
as CatalogPhotoDto?,
  ));
}
/// Create a copy of ServicePhotoDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CatalogPhotoDtoCopyWith<$Res>? get photo {
    if (_self.photo == null) {
    return null;
  }

  return $CatalogPhotoDtoCopyWith<$Res>(_self.photo!, (value) {
    return _then(_self.copyWith(photo: value));
  });
}
}


/// Adds pattern-matching-related methods to [ServicePhotoDto].
extension ServicePhotoDtoPatterns on ServicePhotoDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ServicePhotoDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ServicePhotoDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ServicePhotoDto value)  $default,){
final _that = this;
switch (_that) {
case _ServicePhotoDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ServicePhotoDto value)?  $default,){
final _that = this;
switch (_that) {
case _ServicePhotoDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? id,  String? name,  String? status,  CatalogPhotoDto? photo)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ServicePhotoDto() when $default != null:
return $default(_that.id,_that.name,_that.status,_that.photo);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? id,  String? name,  String? status,  CatalogPhotoDto? photo)  $default,) {final _that = this;
switch (_that) {
case _ServicePhotoDto():
return $default(_that.id,_that.name,_that.status,_that.photo);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? id,  String? name,  String? status,  CatalogPhotoDto? photo)?  $default,) {final _that = this;
switch (_that) {
case _ServicePhotoDto() when $default != null:
return $default(_that.id,_that.name,_that.status,_that.photo);case _:
  return null;

}
}

}

/// @nodoc


class _ServicePhotoDto implements ServicePhotoDto {
  const _ServicePhotoDto({this.id, this.name, this.status, this.photo});
  

@override final  String? id;
@override final  String? name;
@override final  String? status;
@override final  CatalogPhotoDto? photo;

/// Create a copy of ServicePhotoDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ServicePhotoDtoCopyWith<_ServicePhotoDto> get copyWith => __$ServicePhotoDtoCopyWithImpl<_ServicePhotoDto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ServicePhotoDto&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.status, status) || other.status == status)&&(identical(other.photo, photo) || other.photo == photo));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,name,status,photo);
}

@override
String toString() {
    return 'ServicePhotoDto(id: $id, name: $name, status: $status, photo: $photo)';
}


}

/// @nodoc
abstract mixin class _$ServicePhotoDtoCopyWith<$Res> implements $ServicePhotoDtoCopyWith<$Res> {
  factory _$ServicePhotoDtoCopyWith(_ServicePhotoDto value, $Res Function(_ServicePhotoDto) _then) = __$ServicePhotoDtoCopyWithImpl;
@override @useResult
$Res call({
 String? id, String? name, String? status, CatalogPhotoDto? photo
});


@override $CatalogPhotoDtoCopyWith<$Res>? get photo;

}
/// @nodoc
class __$ServicePhotoDtoCopyWithImpl<$Res>
    implements _$ServicePhotoDtoCopyWith<$Res> {
  __$ServicePhotoDtoCopyWithImpl(this._self, this._then);

  final _ServicePhotoDto _self;
  final $Res Function(_ServicePhotoDto) _then;

/// Create a copy of ServicePhotoDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? name = freezed,Object? status = freezed,Object? photo = freezed,}) {
  return _then(_ServicePhotoDto(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String?,photo: freezed == photo ? _self.photo : photo // ignore: cast_nullable_to_non_nullable
as CatalogPhotoDto?,
  ));
}

/// Create a copy of ServicePhotoDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CatalogPhotoDtoCopyWith<$Res>? get photo {
    if (_self.photo == null) {
    return null;
  }

  return $CatalogPhotoDtoCopyWith<$Res>(_self.photo!, (value) {
    return _then(_self.copyWith(photo: value));
  });
}
}

/// @nodoc
mixin _$StaffPhotoDto {

 String? get id; String? get displayName; CatalogPhotoDto? get photo; int? get portfolioCount; List<String> get serviceIds; bool get active; bool get canEditProfile; List<CatalogPhotoDto> get portfolio;
/// Create a copy of StaffPhotoDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StaffPhotoDtoCopyWith<StaffPhotoDto> get copyWith => _$StaffPhotoDtoCopyWithImpl<StaffPhotoDto>(this as StaffPhotoDto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StaffPhotoDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StaffPhotoDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.displayName, _this.displayName) || other.displayName == _this.displayName)&&(identical(other.photo, _this.photo) || other.photo == _this.photo)&&(identical(other.portfolioCount, _this.portfolioCount) || other.portfolioCount == _this.portfolioCount)&&const DeepCollectionEquality().equals(other.serviceIds, _this.serviceIds)&&(identical(other.active, _this.active) || other.active == _this.active)&&(identical(other.canEditProfile, _this.canEditProfile) || other.canEditProfile == _this.canEditProfile)&&const DeepCollectionEquality().equals(other.portfolio, _this.portfolio));
}


@override
int get hashCode {
  final _this = this as StaffPhotoDto;
  return Object.hash(runtimeType,_this.id,_this.displayName,_this.photo,_this.portfolioCount,const DeepCollectionEquality().hash(_this.serviceIds),_this.active,_this.canEditProfile,const DeepCollectionEquality().hash(_this.portfolio));
}

@override
String toString() {
  final _this = this as StaffPhotoDto;
  return 'StaffPhotoDto(id: ${_this.id}, displayName: ${_this.displayName}, photo: ${_this.photo}, portfolioCount: ${_this.portfolioCount}, serviceIds: ${_this.serviceIds}, active: ${_this.active}, canEditProfile: ${_this.canEditProfile}, portfolio: ${_this.portfolio})';
}


}

/// @nodoc
abstract mixin class $StaffPhotoDtoCopyWith<$Res>  {
  factory $StaffPhotoDtoCopyWith(StaffPhotoDto value, $Res Function(StaffPhotoDto) _then) = _$StaffPhotoDtoCopyWithImpl;
@useResult
$Res call({
 String? id, String? displayName, CatalogPhotoDto? photo, int? portfolioCount, List<String> serviceIds, bool active, bool canEditProfile, List<CatalogPhotoDto> portfolio
});


$CatalogPhotoDtoCopyWith<$Res>? get photo;

}
/// @nodoc
class _$StaffPhotoDtoCopyWithImpl<$Res>
    implements $StaffPhotoDtoCopyWith<$Res> {
  _$StaffPhotoDtoCopyWithImpl(this._self, this._then);

  final StaffPhotoDto _self;
  final $Res Function(StaffPhotoDto) _then;

/// Create a copy of StaffPhotoDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? displayName = freezed,Object? photo = freezed,Object? portfolioCount = freezed,Object? serviceIds = null,Object? active = null,Object? canEditProfile = null,Object? portfolio = null,}) {
  return _then(StaffPhotoDto(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,displayName: freezed == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String?,photo: freezed == photo ? _self.photo : photo // ignore: cast_nullable_to_non_nullable
as CatalogPhotoDto?,portfolioCount: freezed == portfolioCount ? _self.portfolioCount : portfolioCount // ignore: cast_nullable_to_non_nullable
as int?,serviceIds: null == serviceIds ? _self.serviceIds : serviceIds // ignore: cast_nullable_to_non_nullable
as List<String>,active: null == active ? _self.active : active // ignore: cast_nullable_to_non_nullable
as bool,canEditProfile: null == canEditProfile ? _self.canEditProfile : canEditProfile // ignore: cast_nullable_to_non_nullable
as bool,portfolio: null == portfolio ? _self.portfolio : portfolio // ignore: cast_nullable_to_non_nullable
as List<CatalogPhotoDto>,
  ));
}
/// Create a copy of StaffPhotoDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CatalogPhotoDtoCopyWith<$Res>? get photo {
    if (_self.photo == null) {
    return null;
  }

  return $CatalogPhotoDtoCopyWith<$Res>(_self.photo!, (value) {
    return _then(_self.copyWith(photo: value));
  });
}
}


/// Adds pattern-matching-related methods to [StaffPhotoDto].
extension StaffPhotoDtoPatterns on StaffPhotoDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StaffPhotoDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StaffPhotoDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StaffPhotoDto value)  $default,){
final _that = this;
switch (_that) {
case _StaffPhotoDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StaffPhotoDto value)?  $default,){
final _that = this;
switch (_that) {
case _StaffPhotoDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? id,  String? displayName,  CatalogPhotoDto? photo,  int? portfolioCount,  List<String> serviceIds,  bool active,  bool canEditProfile,  List<CatalogPhotoDto> portfolio)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StaffPhotoDto() when $default != null:
return $default(_that.id,_that.displayName,_that.photo,_that.portfolioCount,_that.serviceIds,_that.active,_that.canEditProfile,_that.portfolio);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? id,  String? displayName,  CatalogPhotoDto? photo,  int? portfolioCount,  List<String> serviceIds,  bool active,  bool canEditProfile,  List<CatalogPhotoDto> portfolio)  $default,) {final _that = this;
switch (_that) {
case _StaffPhotoDto():
return $default(_that.id,_that.displayName,_that.photo,_that.portfolioCount,_that.serviceIds,_that.active,_that.canEditProfile,_that.portfolio);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? id,  String? displayName,  CatalogPhotoDto? photo,  int? portfolioCount,  List<String> serviceIds,  bool active,  bool canEditProfile,  List<CatalogPhotoDto> portfolio)?  $default,) {final _that = this;
switch (_that) {
case _StaffPhotoDto() when $default != null:
return $default(_that.id,_that.displayName,_that.photo,_that.portfolioCount,_that.serviceIds,_that.active,_that.canEditProfile,_that.portfolio);case _:
  return null;

}
}

}

/// @nodoc


class _StaffPhotoDto implements StaffPhotoDto {
  const _StaffPhotoDto({this.id, this.displayName, this.photo, this.portfolioCount,  List<String> serviceIds = const [], this.active = true, this.canEditProfile = false,  List<CatalogPhotoDto> portfolio = const []}): _serviceIds = serviceIds,_portfolio = portfolio;
  

@override final  String? id;
@override final  String? displayName;
@override final  CatalogPhotoDto? photo;
@override final  int? portfolioCount;
 final  List<String> _serviceIds;
@override@JsonKey() List<String> get serviceIds {
  if (_serviceIds is EqualUnmodifiableListView) return _serviceIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_serviceIds);
}

@override@JsonKey() final  bool active;
@override@JsonKey() final  bool canEditProfile;
 final  List<CatalogPhotoDto> _portfolio;
@override@JsonKey() List<CatalogPhotoDto> get portfolio {
  if (_portfolio is EqualUnmodifiableListView) return _portfolio;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_portfolio);
}


/// Create a copy of StaffPhotoDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StaffPhotoDtoCopyWith<_StaffPhotoDto> get copyWith => __$StaffPhotoDtoCopyWithImpl<_StaffPhotoDto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StaffPhotoDto&&(identical(other.id, id) || other.id == id)&&(identical(other.displayName, displayName) || other.displayName == displayName)&&(identical(other.photo, photo) || other.photo == photo)&&(identical(other.portfolioCount, portfolioCount) || other.portfolioCount == portfolioCount)&&const DeepCollectionEquality().equals(other.serviceIds, _serviceIds)&&(identical(other.active, active) || other.active == active)&&(identical(other.canEditProfile, canEditProfile) || other.canEditProfile == canEditProfile)&&const DeepCollectionEquality().equals(other.portfolio, _portfolio));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,displayName,photo,portfolioCount,const DeepCollectionEquality().hash(_serviceIds),active,canEditProfile,const DeepCollectionEquality().hash(_portfolio));
}

@override
String toString() {
    return 'StaffPhotoDto(id: $id, displayName: $displayName, photo: $photo, portfolioCount: $portfolioCount, serviceIds: $serviceIds, active: $active, canEditProfile: $canEditProfile, portfolio: $portfolio)';
}


}

/// @nodoc
abstract mixin class _$StaffPhotoDtoCopyWith<$Res> implements $StaffPhotoDtoCopyWith<$Res> {
  factory _$StaffPhotoDtoCopyWith(_StaffPhotoDto value, $Res Function(_StaffPhotoDto) _then) = __$StaffPhotoDtoCopyWithImpl;
@override @useResult
$Res call({
 String? id, String? displayName, CatalogPhotoDto? photo, int? portfolioCount, List<String> serviceIds, bool active, bool canEditProfile, List<CatalogPhotoDto> portfolio
});


@override $CatalogPhotoDtoCopyWith<$Res>? get photo;

}
/// @nodoc
class __$StaffPhotoDtoCopyWithImpl<$Res>
    implements _$StaffPhotoDtoCopyWith<$Res> {
  __$StaffPhotoDtoCopyWithImpl(this._self, this._then);

  final _StaffPhotoDto _self;
  final $Res Function(_StaffPhotoDto) _then;

/// Create a copy of StaffPhotoDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? displayName = freezed,Object? photo = freezed,Object? portfolioCount = freezed,Object? serviceIds = null,Object? active = null,Object? canEditProfile = null,Object? portfolio = null,}) {
  return _then(_StaffPhotoDto(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,displayName: freezed == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String?,photo: freezed == photo ? _self.photo : photo // ignore: cast_nullable_to_non_nullable
as CatalogPhotoDto?,portfolioCount: freezed == portfolioCount ? _self.portfolioCount : portfolioCount // ignore: cast_nullable_to_non_nullable
as int?,serviceIds: null == serviceIds ? _self._serviceIds : serviceIds // ignore: cast_nullable_to_non_nullable
as List<String>,active: null == active ? _self.active : active // ignore: cast_nullable_to_non_nullable
as bool,canEditProfile: null == canEditProfile ? _self.canEditProfile : canEditProfile // ignore: cast_nullable_to_non_nullable
as bool,portfolio: null == portfolio ? _self._portfolio : portfolio // ignore: cast_nullable_to_non_nullable
as List<CatalogPhotoDto>,
  ));
}

/// Create a copy of StaffPhotoDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CatalogPhotoDtoCopyWith<$Res>? get photo {
    if (_self.photo == null) {
    return null;
  }

  return $CatalogPhotoDtoCopyWith<$Res>(_self.photo!, (value) {
    return _then(_self.copyWith(photo: value));
  });
}
}

/// @nodoc
mixin _$AddedPhotoDto {

 String? get photoId; List<String> get replacedPaths;
/// Create a copy of AddedPhotoDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AddedPhotoDtoCopyWith<AddedPhotoDto> get copyWith => _$AddedPhotoDtoCopyWithImpl<AddedPhotoDto>(this as AddedPhotoDto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AddedPhotoDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AddedPhotoDto&&(identical(other.photoId, _this.photoId) || other.photoId == _this.photoId)&&const DeepCollectionEquality().equals(other.replacedPaths, _this.replacedPaths));
}


@override
int get hashCode {
  final _this = this as AddedPhotoDto;
  return Object.hash(runtimeType,_this.photoId,const DeepCollectionEquality().hash(_this.replacedPaths));
}

@override
String toString() {
  final _this = this as AddedPhotoDto;
  return 'AddedPhotoDto(photoId: ${_this.photoId}, replacedPaths: ${_this.replacedPaths})';
}


}

/// @nodoc
abstract mixin class $AddedPhotoDtoCopyWith<$Res>  {
  factory $AddedPhotoDtoCopyWith(AddedPhotoDto value, $Res Function(AddedPhotoDto) _then) = _$AddedPhotoDtoCopyWithImpl;
@useResult
$Res call({
 String? photoId, List<String> replacedPaths
});




}
/// @nodoc
class _$AddedPhotoDtoCopyWithImpl<$Res>
    implements $AddedPhotoDtoCopyWith<$Res> {
  _$AddedPhotoDtoCopyWithImpl(this._self, this._then);

  final AddedPhotoDto _self;
  final $Res Function(AddedPhotoDto) _then;

/// Create a copy of AddedPhotoDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? photoId = freezed,Object? replacedPaths = null,}) {
  return _then(AddedPhotoDto(
photoId: freezed == photoId ? _self.photoId : photoId // ignore: cast_nullable_to_non_nullable
as String?,replacedPaths: null == replacedPaths ? _self.replacedPaths : replacedPaths // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [AddedPhotoDto].
extension AddedPhotoDtoPatterns on AddedPhotoDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AddedPhotoDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AddedPhotoDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AddedPhotoDto value)  $default,){
final _that = this;
switch (_that) {
case _AddedPhotoDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AddedPhotoDto value)?  $default,){
final _that = this;
switch (_that) {
case _AddedPhotoDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? photoId,  List<String> replacedPaths)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AddedPhotoDto() when $default != null:
return $default(_that.photoId,_that.replacedPaths);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? photoId,  List<String> replacedPaths)  $default,) {final _that = this;
switch (_that) {
case _AddedPhotoDto():
return $default(_that.photoId,_that.replacedPaths);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? photoId,  List<String> replacedPaths)?  $default,) {final _that = this;
switch (_that) {
case _AddedPhotoDto() when $default != null:
return $default(_that.photoId,_that.replacedPaths);case _:
  return null;

}
}

}

/// @nodoc


class _AddedPhotoDto implements AddedPhotoDto {
  const _AddedPhotoDto({this.photoId,  List<String> replacedPaths = const []}): _replacedPaths = replacedPaths;
  

@override final  String? photoId;
 final  List<String> _replacedPaths;
@override@JsonKey() List<String> get replacedPaths {
  if (_replacedPaths is EqualUnmodifiableListView) return _replacedPaths;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_replacedPaths);
}


/// Create a copy of AddedPhotoDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AddedPhotoDtoCopyWith<_AddedPhotoDto> get copyWith => __$AddedPhotoDtoCopyWithImpl<_AddedPhotoDto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AddedPhotoDto&&(identical(other.photoId, photoId) || other.photoId == photoId)&&const DeepCollectionEquality().equals(other.replacedPaths, _replacedPaths));
}


@override
int get hashCode {
    return Object.hash(runtimeType,photoId,const DeepCollectionEquality().hash(_replacedPaths));
}

@override
String toString() {
    return 'AddedPhotoDto(photoId: $photoId, replacedPaths: $replacedPaths)';
}


}

/// @nodoc
abstract mixin class _$AddedPhotoDtoCopyWith<$Res> implements $AddedPhotoDtoCopyWith<$Res> {
  factory _$AddedPhotoDtoCopyWith(_AddedPhotoDto value, $Res Function(_AddedPhotoDto) _then) = __$AddedPhotoDtoCopyWithImpl;
@override @useResult
$Res call({
 String? photoId, List<String> replacedPaths
});




}
/// @nodoc
class __$AddedPhotoDtoCopyWithImpl<$Res>
    implements _$AddedPhotoDtoCopyWith<$Res> {
  __$AddedPhotoDtoCopyWithImpl(this._self, this._then);

  final _AddedPhotoDto _self;
  final $Res Function(_AddedPhotoDto) _then;

/// Create a copy of AddedPhotoDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? photoId = freezed,Object? replacedPaths = null,}) {
  return _then(_AddedPhotoDto(
photoId: freezed == photoId ? _self.photoId : photoId // ignore: cast_nullable_to_non_nullable
as String?,replacedPaths: null == replacedPaths ? _self._replacedPaths : replacedPaths // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}

// dart format on
