// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'photo_slots.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ServicePhotoSlot {

 String get serviceId; String get name; CatalogPhoto? get photo;
/// Create a copy of ServicePhotoSlot
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ServicePhotoSlotCopyWith<ServicePhotoSlot> get copyWith => _$ServicePhotoSlotCopyWithImpl<ServicePhotoSlot>(this as ServicePhotoSlot, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ServicePhotoSlot;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ServicePhotoSlot&&(identical(other.serviceId, _this.serviceId) || other.serviceId == _this.serviceId)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.photo, _this.photo) || other.photo == _this.photo));
}


@override
int get hashCode {
  final _this = this as ServicePhotoSlot;
  return Object.hash(runtimeType,_this.serviceId,_this.name,_this.photo);
}

@override
String toString() {
  final _this = this as ServicePhotoSlot;
  return 'ServicePhotoSlot(serviceId: ${_this.serviceId}, name: ${_this.name}, photo: ${_this.photo})';
}


}

/// @nodoc
abstract mixin class $ServicePhotoSlotCopyWith<$Res>  {
  factory $ServicePhotoSlotCopyWith(ServicePhotoSlot value, $Res Function(ServicePhotoSlot) _then) = _$ServicePhotoSlotCopyWithImpl;
@useResult
$Res call({
 String serviceId, String name, CatalogPhoto? photo
});


$CatalogPhotoCopyWith<$Res>? get photo;

}
/// @nodoc
class _$ServicePhotoSlotCopyWithImpl<$Res>
    implements $ServicePhotoSlotCopyWith<$Res> {
  _$ServicePhotoSlotCopyWithImpl(this._self, this._then);

  final ServicePhotoSlot _self;
  final $Res Function(ServicePhotoSlot) _then;

/// Create a copy of ServicePhotoSlot
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? serviceId = null,Object? name = null,Object? photo = freezed,}) {
  return _then(ServicePhotoSlot(
serviceId: null == serviceId ? _self.serviceId : serviceId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,photo: freezed == photo ? _self.photo : photo // ignore: cast_nullable_to_non_nullable
as CatalogPhoto?,
  ));
}
/// Create a copy of ServicePhotoSlot
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CatalogPhotoCopyWith<$Res>? get photo {
    if (_self.photo == null) {
    return null;
  }

  return $CatalogPhotoCopyWith<$Res>(_self.photo!, (value) {
    return _then(_self.copyWith(photo: value));
  });
}
}


/// Adds pattern-matching-related methods to [ServicePhotoSlot].
extension ServicePhotoSlotPatterns on ServicePhotoSlot {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ServicePhotoSlot value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ServicePhotoSlot() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ServicePhotoSlot value)  $default,){
final _that = this;
switch (_that) {
case _ServicePhotoSlot():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ServicePhotoSlot value)?  $default,){
final _that = this;
switch (_that) {
case _ServicePhotoSlot() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String serviceId,  String name,  CatalogPhoto? photo)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ServicePhotoSlot() when $default != null:
return $default(_that.serviceId,_that.name,_that.photo);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String serviceId,  String name,  CatalogPhoto? photo)  $default,) {final _that = this;
switch (_that) {
case _ServicePhotoSlot():
return $default(_that.serviceId,_that.name,_that.photo);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String serviceId,  String name,  CatalogPhoto? photo)?  $default,) {final _that = this;
switch (_that) {
case _ServicePhotoSlot() when $default != null:
return $default(_that.serviceId,_that.name,_that.photo);case _:
  return null;

}
}

}

/// @nodoc


class _ServicePhotoSlot implements ServicePhotoSlot {
  const _ServicePhotoSlot({required this.serviceId, required this.name, this.photo});
  

@override final  String serviceId;
@override final  String name;
@override final  CatalogPhoto? photo;

/// Create a copy of ServicePhotoSlot
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ServicePhotoSlotCopyWith<_ServicePhotoSlot> get copyWith => __$ServicePhotoSlotCopyWithImpl<_ServicePhotoSlot>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ServicePhotoSlot&&(identical(other.serviceId, serviceId) || other.serviceId == serviceId)&&(identical(other.name, name) || other.name == name)&&(identical(other.photo, photo) || other.photo == photo));
}


@override
int get hashCode {
    return Object.hash(runtimeType,serviceId,name,photo);
}

@override
String toString() {
    return 'ServicePhotoSlot(serviceId: $serviceId, name: $name, photo: $photo)';
}


}

/// @nodoc
abstract mixin class _$ServicePhotoSlotCopyWith<$Res> implements $ServicePhotoSlotCopyWith<$Res> {
  factory _$ServicePhotoSlotCopyWith(_ServicePhotoSlot value, $Res Function(_ServicePhotoSlot) _then) = __$ServicePhotoSlotCopyWithImpl;
@override @useResult
$Res call({
 String serviceId, String name, CatalogPhoto? photo
});


@override $CatalogPhotoCopyWith<$Res>? get photo;

}
/// @nodoc
class __$ServicePhotoSlotCopyWithImpl<$Res>
    implements _$ServicePhotoSlotCopyWith<$Res> {
  __$ServicePhotoSlotCopyWithImpl(this._self, this._then);

  final _ServicePhotoSlot _self;
  final $Res Function(_ServicePhotoSlot) _then;

/// Create a copy of ServicePhotoSlot
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? serviceId = null,Object? name = null,Object? photo = freezed,}) {
  return _then(_ServicePhotoSlot(
serviceId: null == serviceId ? _self.serviceId : serviceId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,photo: freezed == photo ? _self.photo : photo // ignore: cast_nullable_to_non_nullable
as CatalogPhoto?,
  ));
}

/// Create a copy of ServicePhotoSlot
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CatalogPhotoCopyWith<$Res>? get photo {
    if (_self.photo == null) {
    return null;
  }

  return $CatalogPhotoCopyWith<$Res>(_self.photo!, (value) {
    return _then(_self.copyWith(photo: value));
  });
}
}

/// @nodoc
mixin _$StaffPhotoSlot {

 String get staffMemberId; String get name; CatalogPhoto? get photo; int get portfolioCount; List<String> get serviceIds; bool get active;/// She may change this professional's photo and portfolio: the owner,
/// or the professional herself (`can_edit_profile`).
 bool get canEdit;
/// Create a copy of StaffPhotoSlot
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StaffPhotoSlotCopyWith<StaffPhotoSlot> get copyWith => _$StaffPhotoSlotCopyWithImpl<StaffPhotoSlot>(this as StaffPhotoSlot, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StaffPhotoSlot;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StaffPhotoSlot&&(identical(other.staffMemberId, _this.staffMemberId) || other.staffMemberId == _this.staffMemberId)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.photo, _this.photo) || other.photo == _this.photo)&&(identical(other.portfolioCount, _this.portfolioCount) || other.portfolioCount == _this.portfolioCount)&&const DeepCollectionEquality().equals(other.serviceIds, _this.serviceIds)&&(identical(other.active, _this.active) || other.active == _this.active)&&(identical(other.canEdit, _this.canEdit) || other.canEdit == _this.canEdit));
}


@override
int get hashCode {
  final _this = this as StaffPhotoSlot;
  return Object.hash(runtimeType,_this.staffMemberId,_this.name,_this.photo,_this.portfolioCount,const DeepCollectionEquality().hash(_this.serviceIds),_this.active,_this.canEdit);
}

@override
String toString() {
  final _this = this as StaffPhotoSlot;
  return 'StaffPhotoSlot(staffMemberId: ${_this.staffMemberId}, name: ${_this.name}, photo: ${_this.photo}, portfolioCount: ${_this.portfolioCount}, serviceIds: ${_this.serviceIds}, active: ${_this.active}, canEdit: ${_this.canEdit})';
}


}

/// @nodoc
abstract mixin class $StaffPhotoSlotCopyWith<$Res>  {
  factory $StaffPhotoSlotCopyWith(StaffPhotoSlot value, $Res Function(StaffPhotoSlot) _then) = _$StaffPhotoSlotCopyWithImpl;
@useResult
$Res call({
 String staffMemberId, String name, CatalogPhoto? photo, int portfolioCount, List<String> serviceIds, bool active, bool canEdit
});


$CatalogPhotoCopyWith<$Res>? get photo;

}
/// @nodoc
class _$StaffPhotoSlotCopyWithImpl<$Res>
    implements $StaffPhotoSlotCopyWith<$Res> {
  _$StaffPhotoSlotCopyWithImpl(this._self, this._then);

  final StaffPhotoSlot _self;
  final $Res Function(StaffPhotoSlot) _then;

/// Create a copy of StaffPhotoSlot
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? staffMemberId = null,Object? name = null,Object? photo = freezed,Object? portfolioCount = null,Object? serviceIds = null,Object? active = null,Object? canEdit = null,}) {
  return _then(StaffPhotoSlot(
staffMemberId: null == staffMemberId ? _self.staffMemberId : staffMemberId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,photo: freezed == photo ? _self.photo : photo // ignore: cast_nullable_to_non_nullable
as CatalogPhoto?,portfolioCount: null == portfolioCount ? _self.portfolioCount : portfolioCount // ignore: cast_nullable_to_non_nullable
as int,serviceIds: null == serviceIds ? _self.serviceIds : serviceIds // ignore: cast_nullable_to_non_nullable
as List<String>,active: null == active ? _self.active : active // ignore: cast_nullable_to_non_nullable
as bool,canEdit: null == canEdit ? _self.canEdit : canEdit // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of StaffPhotoSlot
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CatalogPhotoCopyWith<$Res>? get photo {
    if (_self.photo == null) {
    return null;
  }

  return $CatalogPhotoCopyWith<$Res>(_self.photo!, (value) {
    return _then(_self.copyWith(photo: value));
  });
}
}


/// Adds pattern-matching-related methods to [StaffPhotoSlot].
extension StaffPhotoSlotPatterns on StaffPhotoSlot {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StaffPhotoSlot value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StaffPhotoSlot() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StaffPhotoSlot value)  $default,){
final _that = this;
switch (_that) {
case _StaffPhotoSlot():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StaffPhotoSlot value)?  $default,){
final _that = this;
switch (_that) {
case _StaffPhotoSlot() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String staffMemberId,  String name,  CatalogPhoto? photo,  int portfolioCount,  List<String> serviceIds,  bool active,  bool canEdit)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StaffPhotoSlot() when $default != null:
return $default(_that.staffMemberId,_that.name,_that.photo,_that.portfolioCount,_that.serviceIds,_that.active,_that.canEdit);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String staffMemberId,  String name,  CatalogPhoto? photo,  int portfolioCount,  List<String> serviceIds,  bool active,  bool canEdit)  $default,) {final _that = this;
switch (_that) {
case _StaffPhotoSlot():
return $default(_that.staffMemberId,_that.name,_that.photo,_that.portfolioCount,_that.serviceIds,_that.active,_that.canEdit);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String staffMemberId,  String name,  CatalogPhoto? photo,  int portfolioCount,  List<String> serviceIds,  bool active,  bool canEdit)?  $default,) {final _that = this;
switch (_that) {
case _StaffPhotoSlot() when $default != null:
return $default(_that.staffMemberId,_that.name,_that.photo,_that.portfolioCount,_that.serviceIds,_that.active,_that.canEdit);case _:
  return null;

}
}

}

/// @nodoc


class _StaffPhotoSlot implements StaffPhotoSlot {
  const _StaffPhotoSlot({required this.staffMemberId, required this.name, this.photo, this.portfolioCount = 0,  List<String> serviceIds = const [], this.active = true, this.canEdit = false}): _serviceIds = serviceIds;
  

@override final  String staffMemberId;
@override final  String name;
@override final  CatalogPhoto? photo;
@override@JsonKey() final  int portfolioCount;
 final  List<String> _serviceIds;
@override@JsonKey() List<String> get serviceIds {
  if (_serviceIds is EqualUnmodifiableListView) return _serviceIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_serviceIds);
}

@override@JsonKey() final  bool active;
/// She may change this professional's photo and portfolio: the owner,
/// or the professional herself (`can_edit_profile`).
@override@JsonKey() final  bool canEdit;

/// Create a copy of StaffPhotoSlot
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StaffPhotoSlotCopyWith<_StaffPhotoSlot> get copyWith => __$StaffPhotoSlotCopyWithImpl<_StaffPhotoSlot>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StaffPhotoSlot&&(identical(other.staffMemberId, staffMemberId) || other.staffMemberId == staffMemberId)&&(identical(other.name, name) || other.name == name)&&(identical(other.photo, photo) || other.photo == photo)&&(identical(other.portfolioCount, portfolioCount) || other.portfolioCount == portfolioCount)&&const DeepCollectionEquality().equals(other.serviceIds, _serviceIds)&&(identical(other.active, active) || other.active == active)&&(identical(other.canEdit, canEdit) || other.canEdit == canEdit));
}


@override
int get hashCode {
    return Object.hash(runtimeType,staffMemberId,name,photo,portfolioCount,const DeepCollectionEquality().hash(_serviceIds),active,canEdit);
}

@override
String toString() {
    return 'StaffPhotoSlot(staffMemberId: $staffMemberId, name: $name, photo: $photo, portfolioCount: $portfolioCount, serviceIds: $serviceIds, active: $active, canEdit: $canEdit)';
}


}

/// @nodoc
abstract mixin class _$StaffPhotoSlotCopyWith<$Res> implements $StaffPhotoSlotCopyWith<$Res> {
  factory _$StaffPhotoSlotCopyWith(_StaffPhotoSlot value, $Res Function(_StaffPhotoSlot) _then) = __$StaffPhotoSlotCopyWithImpl;
@override @useResult
$Res call({
 String staffMemberId, String name, CatalogPhoto? photo, int portfolioCount, List<String> serviceIds, bool active, bool canEdit
});


@override $CatalogPhotoCopyWith<$Res>? get photo;

}
/// @nodoc
class __$StaffPhotoSlotCopyWithImpl<$Res>
    implements _$StaffPhotoSlotCopyWith<$Res> {
  __$StaffPhotoSlotCopyWithImpl(this._self, this._then);

  final _StaffPhotoSlot _self;
  final $Res Function(_StaffPhotoSlot) _then;

/// Create a copy of StaffPhotoSlot
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? staffMemberId = null,Object? name = null,Object? photo = freezed,Object? portfolioCount = null,Object? serviceIds = null,Object? active = null,Object? canEdit = null,}) {
  return _then(_StaffPhotoSlot(
staffMemberId: null == staffMemberId ? _self.staffMemberId : staffMemberId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,photo: freezed == photo ? _self.photo : photo // ignore: cast_nullable_to_non_nullable
as CatalogPhoto?,portfolioCount: null == portfolioCount ? _self.portfolioCount : portfolioCount // ignore: cast_nullable_to_non_nullable
as int,serviceIds: null == serviceIds ? _self._serviceIds : serviceIds // ignore: cast_nullable_to_non_nullable
as List<String>,active: null == active ? _self.active : active // ignore: cast_nullable_to_non_nullable
as bool,canEdit: null == canEdit ? _self.canEdit : canEdit // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of StaffPhotoSlot
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CatalogPhotoCopyWith<$Res>? get photo {
    if (_self.photo == null) {
    return null;
  }

  return $CatalogPhotoCopyWith<$Res>(_self.photo!, (value) {
    return _then(_self.copyWith(photo: value));
  });
}
}

/// @nodoc
mixin _$SalonPhotos {

/// The owner changes the gallery and the photos of the services.
 bool get canEdit; List<CatalogPhoto> get gallery; List<ServicePhotoSlot> get services; List<StaffPhotoSlot> get team; PhotoLimits get limits;
/// Create a copy of SalonPhotos
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SalonPhotosCopyWith<SalonPhotos> get copyWith => _$SalonPhotosCopyWithImpl<SalonPhotos>(this as SalonPhotos, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SalonPhotos;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SalonPhotos&&(identical(other.canEdit, _this.canEdit) || other.canEdit == _this.canEdit)&&const DeepCollectionEquality().equals(other.gallery, _this.gallery)&&const DeepCollectionEquality().equals(other.services, _this.services)&&const DeepCollectionEquality().equals(other.team, _this.team)&&(identical(other.limits, _this.limits) || other.limits == _this.limits));
}


@override
int get hashCode {
  final _this = this as SalonPhotos;
  return Object.hash(runtimeType,_this.canEdit,const DeepCollectionEquality().hash(_this.gallery),const DeepCollectionEquality().hash(_this.services),const DeepCollectionEquality().hash(_this.team),_this.limits);
}

@override
String toString() {
  final _this = this as SalonPhotos;
  return 'SalonPhotos(canEdit: ${_this.canEdit}, gallery: ${_this.gallery}, services: ${_this.services}, team: ${_this.team}, limits: ${_this.limits})';
}


}

/// @nodoc
abstract mixin class $SalonPhotosCopyWith<$Res>  {
  factory $SalonPhotosCopyWith(SalonPhotos value, $Res Function(SalonPhotos) _then) = _$SalonPhotosCopyWithImpl;
@useResult
$Res call({
 bool canEdit, List<CatalogPhoto> gallery, List<ServicePhotoSlot> services, List<StaffPhotoSlot> team, PhotoLimits limits
});


$PhotoLimitsCopyWith<$Res> get limits;

}
/// @nodoc
class _$SalonPhotosCopyWithImpl<$Res>
    implements $SalonPhotosCopyWith<$Res> {
  _$SalonPhotosCopyWithImpl(this._self, this._then);

  final SalonPhotos _self;
  final $Res Function(SalonPhotos) _then;

/// Create a copy of SalonPhotos
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? canEdit = null,Object? gallery = null,Object? services = null,Object? team = null,Object? limits = null,}) {
  return _then(SalonPhotos(
canEdit: null == canEdit ? _self.canEdit : canEdit // ignore: cast_nullable_to_non_nullable
as bool,gallery: null == gallery ? _self.gallery : gallery // ignore: cast_nullable_to_non_nullable
as List<CatalogPhoto>,services: null == services ? _self.services : services // ignore: cast_nullable_to_non_nullable
as List<ServicePhotoSlot>,team: null == team ? _self.team : team // ignore: cast_nullable_to_non_nullable
as List<StaffPhotoSlot>,limits: null == limits ? _self.limits : limits // ignore: cast_nullable_to_non_nullable
as PhotoLimits,
  ));
}
/// Create a copy of SalonPhotos
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PhotoLimitsCopyWith<$Res> get limits {
  
  return $PhotoLimitsCopyWith<$Res>(_self.limits, (value) {
    return _then(_self.copyWith(limits: value));
  });
}
}


/// Adds pattern-matching-related methods to [SalonPhotos].
extension SalonPhotosPatterns on SalonPhotos {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SalonPhotos value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SalonPhotos() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SalonPhotos value)  $default,){
final _that = this;
switch (_that) {
case _SalonPhotos():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SalonPhotos value)?  $default,){
final _that = this;
switch (_that) {
case _SalonPhotos() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool canEdit,  List<CatalogPhoto> gallery,  List<ServicePhotoSlot> services,  List<StaffPhotoSlot> team,  PhotoLimits limits)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SalonPhotos() when $default != null:
return $default(_that.canEdit,_that.gallery,_that.services,_that.team,_that.limits);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool canEdit,  List<CatalogPhoto> gallery,  List<ServicePhotoSlot> services,  List<StaffPhotoSlot> team,  PhotoLimits limits)  $default,) {final _that = this;
switch (_that) {
case _SalonPhotos():
return $default(_that.canEdit,_that.gallery,_that.services,_that.team,_that.limits);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool canEdit,  List<CatalogPhoto> gallery,  List<ServicePhotoSlot> services,  List<StaffPhotoSlot> team,  PhotoLimits limits)?  $default,) {final _that = this;
switch (_that) {
case _SalonPhotos() when $default != null:
return $default(_that.canEdit,_that.gallery,_that.services,_that.team,_that.limits);case _:
  return null;

}
}

}

/// @nodoc


class _SalonPhotos extends SalonPhotos {
  const _SalonPhotos({required this.canEdit,  List<CatalogPhoto> gallery = const [],  List<ServicePhotoSlot> services = const [],  List<StaffPhotoSlot> team = const [], this.limits = const PhotoLimits()}): _gallery = gallery,_services = services,_team = team,super._();
  

/// The owner changes the gallery and the photos of the services.
@override final  bool canEdit;
 final  List<CatalogPhoto> _gallery;
@override@JsonKey() List<CatalogPhoto> get gallery {
  if (_gallery is EqualUnmodifiableListView) return _gallery;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_gallery);
}

 final  List<ServicePhotoSlot> _services;
@override@JsonKey() List<ServicePhotoSlot> get services {
  if (_services is EqualUnmodifiableListView) return _services;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_services);
}

 final  List<StaffPhotoSlot> _team;
@override@JsonKey() List<StaffPhotoSlot> get team {
  if (_team is EqualUnmodifiableListView) return _team;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_team);
}

@override@JsonKey() final  PhotoLimits limits;

/// Create a copy of SalonPhotos
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SalonPhotosCopyWith<_SalonPhotos> get copyWith => __$SalonPhotosCopyWithImpl<_SalonPhotos>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SalonPhotos&&(identical(other.canEdit, canEdit) || other.canEdit == canEdit)&&const DeepCollectionEquality().equals(other.gallery, _gallery)&&const DeepCollectionEquality().equals(other.services, _services)&&const DeepCollectionEquality().equals(other.team, _team)&&(identical(other.limits, limits) || other.limits == limits));
}


@override
int get hashCode {
    return Object.hash(runtimeType,canEdit,const DeepCollectionEquality().hash(_gallery),const DeepCollectionEquality().hash(_services),const DeepCollectionEquality().hash(_team),limits);
}

@override
String toString() {
    return 'SalonPhotos(canEdit: $canEdit, gallery: $gallery, services: $services, team: $team, limits: $limits)';
}


}

/// @nodoc
abstract mixin class _$SalonPhotosCopyWith<$Res> implements $SalonPhotosCopyWith<$Res> {
  factory _$SalonPhotosCopyWith(_SalonPhotos value, $Res Function(_SalonPhotos) _then) = __$SalonPhotosCopyWithImpl;
@override @useResult
$Res call({
 bool canEdit, List<CatalogPhoto> gallery, List<ServicePhotoSlot> services, List<StaffPhotoSlot> team, PhotoLimits limits
});


@override $PhotoLimitsCopyWith<$Res> get limits;

}
/// @nodoc
class __$SalonPhotosCopyWithImpl<$Res>
    implements _$SalonPhotosCopyWith<$Res> {
  __$SalonPhotosCopyWithImpl(this._self, this._then);

  final _SalonPhotos _self;
  final $Res Function(_SalonPhotos) _then;

/// Create a copy of SalonPhotos
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? canEdit = null,Object? gallery = null,Object? services = null,Object? team = null,Object? limits = null,}) {
  return _then(_SalonPhotos(
canEdit: null == canEdit ? _self.canEdit : canEdit // ignore: cast_nullable_to_non_nullable
as bool,gallery: null == gallery ? _self._gallery : gallery // ignore: cast_nullable_to_non_nullable
as List<CatalogPhoto>,services: null == services ? _self._services : services // ignore: cast_nullable_to_non_nullable
as List<ServicePhotoSlot>,team: null == team ? _self._team : team // ignore: cast_nullable_to_non_nullable
as List<StaffPhotoSlot>,limits: null == limits ? _self.limits : limits // ignore: cast_nullable_to_non_nullable
as PhotoLimits,
  ));
}

/// Create a copy of SalonPhotos
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PhotoLimitsCopyWith<$Res> get limits {
  
  return $PhotoLimitsCopyWith<$Res>(_self.limits, (value) {
    return _then(_self.copyWith(limits: value));
  });
}
}

// dart format on
