// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'salon_services_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ServiceItemDto {

 String? get id; String? get name; int? get durationMinutes; int? get priceCents;
/// Create a copy of ServiceItemDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ServiceItemDtoCopyWith<ServiceItemDto> get copyWith => _$ServiceItemDtoCopyWithImpl<ServiceItemDto>(this as ServiceItemDto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ServiceItemDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ServiceItemDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.durationMinutes, _this.durationMinutes) || other.durationMinutes == _this.durationMinutes)&&(identical(other.priceCents, _this.priceCents) || other.priceCents == _this.priceCents));
}


@override
int get hashCode {
  final _this = this as ServiceItemDto;
  return Object.hash(runtimeType,_this.id,_this.name,_this.durationMinutes,_this.priceCents);
}

@override
String toString() {
  final _this = this as ServiceItemDto;
  return 'ServiceItemDto(id: ${_this.id}, name: ${_this.name}, durationMinutes: ${_this.durationMinutes}, priceCents: ${_this.priceCents})';
}


}

/// @nodoc
abstract mixin class $ServiceItemDtoCopyWith<$Res>  {
  factory $ServiceItemDtoCopyWith(ServiceItemDto value, $Res Function(ServiceItemDto) _then) = _$ServiceItemDtoCopyWithImpl;
@useResult
$Res call({
 String? id, String? name, int? durationMinutes, int? priceCents
});




}
/// @nodoc
class _$ServiceItemDtoCopyWithImpl<$Res>
    implements $ServiceItemDtoCopyWith<$Res> {
  _$ServiceItemDtoCopyWithImpl(this._self, this._then);

  final ServiceItemDto _self;
  final $Res Function(ServiceItemDto) _then;

/// Create a copy of ServiceItemDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? name = freezed,Object? durationMinutes = freezed,Object? priceCents = freezed,}) {
  return _then(ServiceItemDto(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,durationMinutes: freezed == durationMinutes ? _self.durationMinutes : durationMinutes // ignore: cast_nullable_to_non_nullable
as int?,priceCents: freezed == priceCents ? _self.priceCents : priceCents // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [ServiceItemDto].
extension ServiceItemDtoPatterns on ServiceItemDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ServiceItemDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ServiceItemDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ServiceItemDto value)  $default,){
final _that = this;
switch (_that) {
case _ServiceItemDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ServiceItemDto value)?  $default,){
final _that = this;
switch (_that) {
case _ServiceItemDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? id,  String? name,  int? durationMinutes,  int? priceCents)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ServiceItemDto() when $default != null:
return $default(_that.id,_that.name,_that.durationMinutes,_that.priceCents);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? id,  String? name,  int? durationMinutes,  int? priceCents)  $default,) {final _that = this;
switch (_that) {
case _ServiceItemDto():
return $default(_that.id,_that.name,_that.durationMinutes,_that.priceCents);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? id,  String? name,  int? durationMinutes,  int? priceCents)?  $default,) {final _that = this;
switch (_that) {
case _ServiceItemDto() when $default != null:
return $default(_that.id,_that.name,_that.durationMinutes,_that.priceCents);case _:
  return null;

}
}

}

/// @nodoc


class _ServiceItemDto implements ServiceItemDto {
  const _ServiceItemDto({this.id, this.name, this.durationMinutes, this.priceCents});
  

@override final  String? id;
@override final  String? name;
@override final  int? durationMinutes;
@override final  int? priceCents;

/// Create a copy of ServiceItemDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ServiceItemDtoCopyWith<_ServiceItemDto> get copyWith => __$ServiceItemDtoCopyWithImpl<_ServiceItemDto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ServiceItemDto&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.durationMinutes, durationMinutes) || other.durationMinutes == durationMinutes)&&(identical(other.priceCents, priceCents) || other.priceCents == priceCents));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,name,durationMinutes,priceCents);
}

@override
String toString() {
    return 'ServiceItemDto(id: $id, name: $name, durationMinutes: $durationMinutes, priceCents: $priceCents)';
}


}

/// @nodoc
abstract mixin class _$ServiceItemDtoCopyWith<$Res> implements $ServiceItemDtoCopyWith<$Res> {
  factory _$ServiceItemDtoCopyWith(_ServiceItemDto value, $Res Function(_ServiceItemDto) _then) = __$ServiceItemDtoCopyWithImpl;
@override @useResult
$Res call({
 String? id, String? name, int? durationMinutes, int? priceCents
});




}
/// @nodoc
class __$ServiceItemDtoCopyWithImpl<$Res>
    implements _$ServiceItemDtoCopyWith<$Res> {
  __$ServiceItemDtoCopyWithImpl(this._self, this._then);

  final _ServiceItemDto _self;
  final $Res Function(_ServiceItemDto) _then;

/// Create a copy of ServiceItemDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? name = freezed,Object? durationMinutes = freezed,Object? priceCents = freezed,}) {
  return _then(_ServiceItemDto(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,durationMinutes: freezed == durationMinutes ? _self.durationMinutes : durationMinutes // ignore: cast_nullable_to_non_nullable
as int?,priceCents: freezed == priceCents ? _self.priceCents : priceCents // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

/// @nodoc
mixin _$ServiceStaffDto {

 String? get id; String? get displayName; bool get active; String? get roleShort;
/// Create a copy of ServiceStaffDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ServiceStaffDtoCopyWith<ServiceStaffDto> get copyWith => _$ServiceStaffDtoCopyWithImpl<ServiceStaffDto>(this as ServiceStaffDto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ServiceStaffDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ServiceStaffDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.displayName, _this.displayName) || other.displayName == _this.displayName)&&(identical(other.active, _this.active) || other.active == _this.active)&&(identical(other.roleShort, _this.roleShort) || other.roleShort == _this.roleShort));
}


@override
int get hashCode {
  final _this = this as ServiceStaffDto;
  return Object.hash(runtimeType,_this.id,_this.displayName,_this.active,_this.roleShort);
}

@override
String toString() {
  final _this = this as ServiceStaffDto;
  return 'ServiceStaffDto(id: ${_this.id}, displayName: ${_this.displayName}, active: ${_this.active}, roleShort: ${_this.roleShort})';
}


}

/// @nodoc
abstract mixin class $ServiceStaffDtoCopyWith<$Res>  {
  factory $ServiceStaffDtoCopyWith(ServiceStaffDto value, $Res Function(ServiceStaffDto) _then) = _$ServiceStaffDtoCopyWithImpl;
@useResult
$Res call({
 String? id, String? displayName, bool active, String? roleShort
});




}
/// @nodoc
class _$ServiceStaffDtoCopyWithImpl<$Res>
    implements $ServiceStaffDtoCopyWith<$Res> {
  _$ServiceStaffDtoCopyWithImpl(this._self, this._then);

  final ServiceStaffDto _self;
  final $Res Function(ServiceStaffDto) _then;

/// Create a copy of ServiceStaffDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? displayName = freezed,Object? active = null,Object? roleShort = freezed,}) {
  return _then(ServiceStaffDto(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,displayName: freezed == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String?,active: null == active ? _self.active : active // ignore: cast_nullable_to_non_nullable
as bool,roleShort: freezed == roleShort ? _self.roleShort : roleShort // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ServiceStaffDto].
extension ServiceStaffDtoPatterns on ServiceStaffDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ServiceStaffDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ServiceStaffDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ServiceStaffDto value)  $default,){
final _that = this;
switch (_that) {
case _ServiceStaffDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ServiceStaffDto value)?  $default,){
final _that = this;
switch (_that) {
case _ServiceStaffDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? id,  String? displayName,  bool active,  String? roleShort)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ServiceStaffDto() when $default != null:
return $default(_that.id,_that.displayName,_that.active,_that.roleShort);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? id,  String? displayName,  bool active,  String? roleShort)  $default,) {final _that = this;
switch (_that) {
case _ServiceStaffDto():
return $default(_that.id,_that.displayName,_that.active,_that.roleShort);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? id,  String? displayName,  bool active,  String? roleShort)?  $default,) {final _that = this;
switch (_that) {
case _ServiceStaffDto() when $default != null:
return $default(_that.id,_that.displayName,_that.active,_that.roleShort);case _:
  return null;

}
}

}

/// @nodoc


class _ServiceStaffDto implements ServiceStaffDto {
  const _ServiceStaffDto({this.id, this.displayName, this.active = true, this.roleShort});
  

@override final  String? id;
@override final  String? displayName;
@override@JsonKey() final  bool active;
@override final  String? roleShort;

/// Create a copy of ServiceStaffDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ServiceStaffDtoCopyWith<_ServiceStaffDto> get copyWith => __$ServiceStaffDtoCopyWithImpl<_ServiceStaffDto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ServiceStaffDto&&(identical(other.id, id) || other.id == id)&&(identical(other.displayName, displayName) || other.displayName == displayName)&&(identical(other.active, active) || other.active == active)&&(identical(other.roleShort, roleShort) || other.roleShort == roleShort));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,displayName,active,roleShort);
}

@override
String toString() {
    return 'ServiceStaffDto(id: $id, displayName: $displayName, active: $active, roleShort: $roleShort)';
}


}

/// @nodoc
abstract mixin class _$ServiceStaffDtoCopyWith<$Res> implements $ServiceStaffDtoCopyWith<$Res> {
  factory _$ServiceStaffDtoCopyWith(_ServiceStaffDto value, $Res Function(_ServiceStaffDto) _then) = __$ServiceStaffDtoCopyWithImpl;
@override @useResult
$Res call({
 String? id, String? displayName, bool active, String? roleShort
});




}
/// @nodoc
class __$ServiceStaffDtoCopyWithImpl<$Res>
    implements _$ServiceStaffDtoCopyWith<$Res> {
  __$ServiceStaffDtoCopyWithImpl(this._self, this._then);

  final _ServiceStaffDto _self;
  final $Res Function(_ServiceStaffDto) _then;

/// Create a copy of ServiceStaffDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? displayName = freezed,Object? active = null,Object? roleShort = freezed,}) {
  return _then(_ServiceStaffDto(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,displayName: freezed == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String?,active: null == active ? _self.active : active // ignore: cast_nullable_to_non_nullable
as bool,roleShort: freezed == roleShort ? _self.roleShort : roleShort // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$SalonServiceDto {

 String? get id; String? get name; String? get serviceTypeId; String? get serviceTypeName; String? get status; String? get takenDownReason; DateTime? get takenDownAt; String? get priceMode; int? get priceCents; int? get priceFromCents; int? get durationMinutes; String? get photoPath; List<ServiceStaffDto> get staff; List<String> get warnings; String? get description; String? get preparationNote; String? get optionsTitle; int? get bufferAfterMinutes; int? get maintenanceCycleDays; List<ServiceItemDto> get variants; List<ServiceItemDto> get addons;
/// Create a copy of SalonServiceDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SalonServiceDtoCopyWith<SalonServiceDto> get copyWith => _$SalonServiceDtoCopyWithImpl<SalonServiceDto>(this as SalonServiceDto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SalonServiceDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SalonServiceDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.serviceTypeId, _this.serviceTypeId) || other.serviceTypeId == _this.serviceTypeId)&&(identical(other.serviceTypeName, _this.serviceTypeName) || other.serviceTypeName == _this.serviceTypeName)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.takenDownReason, _this.takenDownReason) || other.takenDownReason == _this.takenDownReason)&&(identical(other.takenDownAt, _this.takenDownAt) || other.takenDownAt == _this.takenDownAt)&&(identical(other.priceMode, _this.priceMode) || other.priceMode == _this.priceMode)&&(identical(other.priceCents, _this.priceCents) || other.priceCents == _this.priceCents)&&(identical(other.priceFromCents, _this.priceFromCents) || other.priceFromCents == _this.priceFromCents)&&(identical(other.durationMinutes, _this.durationMinutes) || other.durationMinutes == _this.durationMinutes)&&(identical(other.photoPath, _this.photoPath) || other.photoPath == _this.photoPath)&&const DeepCollectionEquality().equals(other.staff, _this.staff)&&const DeepCollectionEquality().equals(other.warnings, _this.warnings)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.preparationNote, _this.preparationNote) || other.preparationNote == _this.preparationNote)&&(identical(other.optionsTitle, _this.optionsTitle) || other.optionsTitle == _this.optionsTitle)&&(identical(other.bufferAfterMinutes, _this.bufferAfterMinutes) || other.bufferAfterMinutes == _this.bufferAfterMinutes)&&(identical(other.maintenanceCycleDays, _this.maintenanceCycleDays) || other.maintenanceCycleDays == _this.maintenanceCycleDays)&&const DeepCollectionEquality().equals(other.variants, _this.variants)&&const DeepCollectionEquality().equals(other.addons, _this.addons));
}


@override
int get hashCode {
  final _this = this as SalonServiceDto;
  return Object.hashAll([runtimeType,_this.id,_this.name,_this.serviceTypeId,_this.serviceTypeName,_this.status,_this.takenDownReason,_this.takenDownAt,_this.priceMode,_this.priceCents,_this.priceFromCents,_this.durationMinutes,_this.photoPath,const DeepCollectionEquality().hash(_this.staff),const DeepCollectionEquality().hash(_this.warnings),_this.description,_this.preparationNote,_this.optionsTitle,_this.bufferAfterMinutes,_this.maintenanceCycleDays,const DeepCollectionEquality().hash(_this.variants),const DeepCollectionEquality().hash(_this.addons)]);
}

@override
String toString() {
  final _this = this as SalonServiceDto;
  return 'SalonServiceDto(id: ${_this.id}, name: ${_this.name}, serviceTypeId: ${_this.serviceTypeId}, serviceTypeName: ${_this.serviceTypeName}, status: ${_this.status}, takenDownReason: ${_this.takenDownReason}, takenDownAt: ${_this.takenDownAt}, priceMode: ${_this.priceMode}, priceCents: ${_this.priceCents}, priceFromCents: ${_this.priceFromCents}, durationMinutes: ${_this.durationMinutes}, photoPath: ${_this.photoPath}, staff: ${_this.staff}, warnings: ${_this.warnings}, description: ${_this.description}, preparationNote: ${_this.preparationNote}, optionsTitle: ${_this.optionsTitle}, bufferAfterMinutes: ${_this.bufferAfterMinutes}, maintenanceCycleDays: ${_this.maintenanceCycleDays}, variants: ${_this.variants}, addons: ${_this.addons})';
}


}

/// @nodoc
abstract mixin class $SalonServiceDtoCopyWith<$Res>  {
  factory $SalonServiceDtoCopyWith(SalonServiceDto value, $Res Function(SalonServiceDto) _then) = _$SalonServiceDtoCopyWithImpl;
@useResult
$Res call({
 String? id, String? name, String? serviceTypeId, String? serviceTypeName, String? status, String? takenDownReason, DateTime? takenDownAt, String? priceMode, int? priceCents, int? priceFromCents, int? durationMinutes, String? photoPath, List<ServiceStaffDto> staff, List<String> warnings, String? description, String? preparationNote, String? optionsTitle, int? bufferAfterMinutes, int? maintenanceCycleDays, List<ServiceItemDto> variants, List<ServiceItemDto> addons
});




}
/// @nodoc
class _$SalonServiceDtoCopyWithImpl<$Res>
    implements $SalonServiceDtoCopyWith<$Res> {
  _$SalonServiceDtoCopyWithImpl(this._self, this._then);

  final SalonServiceDto _self;
  final $Res Function(SalonServiceDto) _then;

/// Create a copy of SalonServiceDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? name = freezed,Object? serviceTypeId = freezed,Object? serviceTypeName = freezed,Object? status = freezed,Object? takenDownReason = freezed,Object? takenDownAt = freezed,Object? priceMode = freezed,Object? priceCents = freezed,Object? priceFromCents = freezed,Object? durationMinutes = freezed,Object? photoPath = freezed,Object? staff = null,Object? warnings = null,Object? description = freezed,Object? preparationNote = freezed,Object? optionsTitle = freezed,Object? bufferAfterMinutes = freezed,Object? maintenanceCycleDays = freezed,Object? variants = null,Object? addons = null,}) {
  return _then(SalonServiceDto(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,serviceTypeId: freezed == serviceTypeId ? _self.serviceTypeId : serviceTypeId // ignore: cast_nullable_to_non_nullable
as String?,serviceTypeName: freezed == serviceTypeName ? _self.serviceTypeName : serviceTypeName // ignore: cast_nullable_to_non_nullable
as String?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String?,takenDownReason: freezed == takenDownReason ? _self.takenDownReason : takenDownReason // ignore: cast_nullable_to_non_nullable
as String?,takenDownAt: freezed == takenDownAt ? _self.takenDownAt : takenDownAt // ignore: cast_nullable_to_non_nullable
as DateTime?,priceMode: freezed == priceMode ? _self.priceMode : priceMode // ignore: cast_nullable_to_non_nullable
as String?,priceCents: freezed == priceCents ? _self.priceCents : priceCents // ignore: cast_nullable_to_non_nullable
as int?,priceFromCents: freezed == priceFromCents ? _self.priceFromCents : priceFromCents // ignore: cast_nullable_to_non_nullable
as int?,durationMinutes: freezed == durationMinutes ? _self.durationMinutes : durationMinutes // ignore: cast_nullable_to_non_nullable
as int?,photoPath: freezed == photoPath ? _self.photoPath : photoPath // ignore: cast_nullable_to_non_nullable
as String?,staff: null == staff ? _self.staff : staff // ignore: cast_nullable_to_non_nullable
as List<ServiceStaffDto>,warnings: null == warnings ? _self.warnings : warnings // ignore: cast_nullable_to_non_nullable
as List<String>,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,preparationNote: freezed == preparationNote ? _self.preparationNote : preparationNote // ignore: cast_nullable_to_non_nullable
as String?,optionsTitle: freezed == optionsTitle ? _self.optionsTitle : optionsTitle // ignore: cast_nullable_to_non_nullable
as String?,bufferAfterMinutes: freezed == bufferAfterMinutes ? _self.bufferAfterMinutes : bufferAfterMinutes // ignore: cast_nullable_to_non_nullable
as int?,maintenanceCycleDays: freezed == maintenanceCycleDays ? _self.maintenanceCycleDays : maintenanceCycleDays // ignore: cast_nullable_to_non_nullable
as int?,variants: null == variants ? _self.variants : variants // ignore: cast_nullable_to_non_nullable
as List<ServiceItemDto>,addons: null == addons ? _self.addons : addons // ignore: cast_nullable_to_non_nullable
as List<ServiceItemDto>,
  ));
}

}


/// Adds pattern-matching-related methods to [SalonServiceDto].
extension SalonServiceDtoPatterns on SalonServiceDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SalonServiceDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SalonServiceDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SalonServiceDto value)  $default,){
final _that = this;
switch (_that) {
case _SalonServiceDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SalonServiceDto value)?  $default,){
final _that = this;
switch (_that) {
case _SalonServiceDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? id,  String? name,  String? serviceTypeId,  String? serviceTypeName,  String? status,  String? takenDownReason,  DateTime? takenDownAt,  String? priceMode,  int? priceCents,  int? priceFromCents,  int? durationMinutes,  String? photoPath,  List<ServiceStaffDto> staff,  List<String> warnings,  String? description,  String? preparationNote,  String? optionsTitle,  int? bufferAfterMinutes,  int? maintenanceCycleDays,  List<ServiceItemDto> variants,  List<ServiceItemDto> addons)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SalonServiceDto() when $default != null:
return $default(_that.id,_that.name,_that.serviceTypeId,_that.serviceTypeName,_that.status,_that.takenDownReason,_that.takenDownAt,_that.priceMode,_that.priceCents,_that.priceFromCents,_that.durationMinutes,_that.photoPath,_that.staff,_that.warnings,_that.description,_that.preparationNote,_that.optionsTitle,_that.bufferAfterMinutes,_that.maintenanceCycleDays,_that.variants,_that.addons);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? id,  String? name,  String? serviceTypeId,  String? serviceTypeName,  String? status,  String? takenDownReason,  DateTime? takenDownAt,  String? priceMode,  int? priceCents,  int? priceFromCents,  int? durationMinutes,  String? photoPath,  List<ServiceStaffDto> staff,  List<String> warnings,  String? description,  String? preparationNote,  String? optionsTitle,  int? bufferAfterMinutes,  int? maintenanceCycleDays,  List<ServiceItemDto> variants,  List<ServiceItemDto> addons)  $default,) {final _that = this;
switch (_that) {
case _SalonServiceDto():
return $default(_that.id,_that.name,_that.serviceTypeId,_that.serviceTypeName,_that.status,_that.takenDownReason,_that.takenDownAt,_that.priceMode,_that.priceCents,_that.priceFromCents,_that.durationMinutes,_that.photoPath,_that.staff,_that.warnings,_that.description,_that.preparationNote,_that.optionsTitle,_that.bufferAfterMinutes,_that.maintenanceCycleDays,_that.variants,_that.addons);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? id,  String? name,  String? serviceTypeId,  String? serviceTypeName,  String? status,  String? takenDownReason,  DateTime? takenDownAt,  String? priceMode,  int? priceCents,  int? priceFromCents,  int? durationMinutes,  String? photoPath,  List<ServiceStaffDto> staff,  List<String> warnings,  String? description,  String? preparationNote,  String? optionsTitle,  int? bufferAfterMinutes,  int? maintenanceCycleDays,  List<ServiceItemDto> variants,  List<ServiceItemDto> addons)?  $default,) {final _that = this;
switch (_that) {
case _SalonServiceDto() when $default != null:
return $default(_that.id,_that.name,_that.serviceTypeId,_that.serviceTypeName,_that.status,_that.takenDownReason,_that.takenDownAt,_that.priceMode,_that.priceCents,_that.priceFromCents,_that.durationMinutes,_that.photoPath,_that.staff,_that.warnings,_that.description,_that.preparationNote,_that.optionsTitle,_that.bufferAfterMinutes,_that.maintenanceCycleDays,_that.variants,_that.addons);case _:
  return null;

}
}

}

/// @nodoc


class _SalonServiceDto implements SalonServiceDto {
  const _SalonServiceDto({this.id, this.name, this.serviceTypeId, this.serviceTypeName, this.status, this.takenDownReason, this.takenDownAt, this.priceMode, this.priceCents, this.priceFromCents, this.durationMinutes, this.photoPath,  List<ServiceStaffDto> staff = const [],  List<String> warnings = const [], this.description, this.preparationNote, this.optionsTitle, this.bufferAfterMinutes, this.maintenanceCycleDays,  List<ServiceItemDto> variants = const [],  List<ServiceItemDto> addons = const []}): _staff = staff,_warnings = warnings,_variants = variants,_addons = addons;
  

@override final  String? id;
@override final  String? name;
@override final  String? serviceTypeId;
@override final  String? serviceTypeName;
@override final  String? status;
@override final  String? takenDownReason;
@override final  DateTime? takenDownAt;
@override final  String? priceMode;
@override final  int? priceCents;
@override final  int? priceFromCents;
@override final  int? durationMinutes;
@override final  String? photoPath;
 final  List<ServiceStaffDto> _staff;
@override@JsonKey() List<ServiceStaffDto> get staff {
  if (_staff is EqualUnmodifiableListView) return _staff;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_staff);
}

 final  List<String> _warnings;
@override@JsonKey() List<String> get warnings {
  if (_warnings is EqualUnmodifiableListView) return _warnings;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_warnings);
}

@override final  String? description;
@override final  String? preparationNote;
@override final  String? optionsTitle;
@override final  int? bufferAfterMinutes;
@override final  int? maintenanceCycleDays;
 final  List<ServiceItemDto> _variants;
@override@JsonKey() List<ServiceItemDto> get variants {
  if (_variants is EqualUnmodifiableListView) return _variants;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_variants);
}

 final  List<ServiceItemDto> _addons;
@override@JsonKey() List<ServiceItemDto> get addons {
  if (_addons is EqualUnmodifiableListView) return _addons;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_addons);
}


/// Create a copy of SalonServiceDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SalonServiceDtoCopyWith<_SalonServiceDto> get copyWith => __$SalonServiceDtoCopyWithImpl<_SalonServiceDto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SalonServiceDto&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.serviceTypeId, serviceTypeId) || other.serviceTypeId == serviceTypeId)&&(identical(other.serviceTypeName, serviceTypeName) || other.serviceTypeName == serviceTypeName)&&(identical(other.status, status) || other.status == status)&&(identical(other.takenDownReason, takenDownReason) || other.takenDownReason == takenDownReason)&&(identical(other.takenDownAt, takenDownAt) || other.takenDownAt == takenDownAt)&&(identical(other.priceMode, priceMode) || other.priceMode == priceMode)&&(identical(other.priceCents, priceCents) || other.priceCents == priceCents)&&(identical(other.priceFromCents, priceFromCents) || other.priceFromCents == priceFromCents)&&(identical(other.durationMinutes, durationMinutes) || other.durationMinutes == durationMinutes)&&(identical(other.photoPath, photoPath) || other.photoPath == photoPath)&&const DeepCollectionEquality().equals(other.staff, _staff)&&const DeepCollectionEquality().equals(other.warnings, _warnings)&&(identical(other.description, description) || other.description == description)&&(identical(other.preparationNote, preparationNote) || other.preparationNote == preparationNote)&&(identical(other.optionsTitle, optionsTitle) || other.optionsTitle == optionsTitle)&&(identical(other.bufferAfterMinutes, bufferAfterMinutes) || other.bufferAfterMinutes == bufferAfterMinutes)&&(identical(other.maintenanceCycleDays, maintenanceCycleDays) || other.maintenanceCycleDays == maintenanceCycleDays)&&const DeepCollectionEquality().equals(other.variants, _variants)&&const DeepCollectionEquality().equals(other.addons, _addons));
}


@override
int get hashCode {
    return Object.hashAll([runtimeType,id,name,serviceTypeId,serviceTypeName,status,takenDownReason,takenDownAt,priceMode,priceCents,priceFromCents,durationMinutes,photoPath,const DeepCollectionEquality().hash(_staff),const DeepCollectionEquality().hash(_warnings),description,preparationNote,optionsTitle,bufferAfterMinutes,maintenanceCycleDays,const DeepCollectionEquality().hash(_variants),const DeepCollectionEquality().hash(_addons)]);
}

@override
String toString() {
    return 'SalonServiceDto(id: $id, name: $name, serviceTypeId: $serviceTypeId, serviceTypeName: $serviceTypeName, status: $status, takenDownReason: $takenDownReason, takenDownAt: $takenDownAt, priceMode: $priceMode, priceCents: $priceCents, priceFromCents: $priceFromCents, durationMinutes: $durationMinutes, photoPath: $photoPath, staff: $staff, warnings: $warnings, description: $description, preparationNote: $preparationNote, optionsTitle: $optionsTitle, bufferAfterMinutes: $bufferAfterMinutes, maintenanceCycleDays: $maintenanceCycleDays, variants: $variants, addons: $addons)';
}


}

/// @nodoc
abstract mixin class _$SalonServiceDtoCopyWith<$Res> implements $SalonServiceDtoCopyWith<$Res> {
  factory _$SalonServiceDtoCopyWith(_SalonServiceDto value, $Res Function(_SalonServiceDto) _then) = __$SalonServiceDtoCopyWithImpl;
@override @useResult
$Res call({
 String? id, String? name, String? serviceTypeId, String? serviceTypeName, String? status, String? takenDownReason, DateTime? takenDownAt, String? priceMode, int? priceCents, int? priceFromCents, int? durationMinutes, String? photoPath, List<ServiceStaffDto> staff, List<String> warnings, String? description, String? preparationNote, String? optionsTitle, int? bufferAfterMinutes, int? maintenanceCycleDays, List<ServiceItemDto> variants, List<ServiceItemDto> addons
});




}
/// @nodoc
class __$SalonServiceDtoCopyWithImpl<$Res>
    implements _$SalonServiceDtoCopyWith<$Res> {
  __$SalonServiceDtoCopyWithImpl(this._self, this._then);

  final _SalonServiceDto _self;
  final $Res Function(_SalonServiceDto) _then;

/// Create a copy of SalonServiceDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? name = freezed,Object? serviceTypeId = freezed,Object? serviceTypeName = freezed,Object? status = freezed,Object? takenDownReason = freezed,Object? takenDownAt = freezed,Object? priceMode = freezed,Object? priceCents = freezed,Object? priceFromCents = freezed,Object? durationMinutes = freezed,Object? photoPath = freezed,Object? staff = null,Object? warnings = null,Object? description = freezed,Object? preparationNote = freezed,Object? optionsTitle = freezed,Object? bufferAfterMinutes = freezed,Object? maintenanceCycleDays = freezed,Object? variants = null,Object? addons = null,}) {
  return _then(_SalonServiceDto(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,serviceTypeId: freezed == serviceTypeId ? _self.serviceTypeId : serviceTypeId // ignore: cast_nullable_to_non_nullable
as String?,serviceTypeName: freezed == serviceTypeName ? _self.serviceTypeName : serviceTypeName // ignore: cast_nullable_to_non_nullable
as String?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String?,takenDownReason: freezed == takenDownReason ? _self.takenDownReason : takenDownReason // ignore: cast_nullable_to_non_nullable
as String?,takenDownAt: freezed == takenDownAt ? _self.takenDownAt : takenDownAt // ignore: cast_nullable_to_non_nullable
as DateTime?,priceMode: freezed == priceMode ? _self.priceMode : priceMode // ignore: cast_nullable_to_non_nullable
as String?,priceCents: freezed == priceCents ? _self.priceCents : priceCents // ignore: cast_nullable_to_non_nullable
as int?,priceFromCents: freezed == priceFromCents ? _self.priceFromCents : priceFromCents // ignore: cast_nullable_to_non_nullable
as int?,durationMinutes: freezed == durationMinutes ? _self.durationMinutes : durationMinutes // ignore: cast_nullable_to_non_nullable
as int?,photoPath: freezed == photoPath ? _self.photoPath : photoPath // ignore: cast_nullable_to_non_nullable
as String?,staff: null == staff ? _self._staff : staff // ignore: cast_nullable_to_non_nullable
as List<ServiceStaffDto>,warnings: null == warnings ? _self._warnings : warnings // ignore: cast_nullable_to_non_nullable
as List<String>,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,preparationNote: freezed == preparationNote ? _self.preparationNote : preparationNote // ignore: cast_nullable_to_non_nullable
as String?,optionsTitle: freezed == optionsTitle ? _self.optionsTitle : optionsTitle // ignore: cast_nullable_to_non_nullable
as String?,bufferAfterMinutes: freezed == bufferAfterMinutes ? _self.bufferAfterMinutes : bufferAfterMinutes // ignore: cast_nullable_to_non_nullable
as int?,maintenanceCycleDays: freezed == maintenanceCycleDays ? _self.maintenanceCycleDays : maintenanceCycleDays // ignore: cast_nullable_to_non_nullable
as int?,variants: null == variants ? _self._variants : variants // ignore: cast_nullable_to_non_nullable
as List<ServiceItemDto>,addons: null == addons ? _self._addons : addons // ignore: cast_nullable_to_non_nullable
as List<ServiceItemDto>,
  ));
}


}

/// @nodoc
mixin _$ServiceCategoryDto {

 String? get nicheId; String? get nicheName; String? get nicheSlug; List<SalonServiceDto> get services;
/// Create a copy of ServiceCategoryDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ServiceCategoryDtoCopyWith<ServiceCategoryDto> get copyWith => _$ServiceCategoryDtoCopyWithImpl<ServiceCategoryDto>(this as ServiceCategoryDto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ServiceCategoryDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ServiceCategoryDto&&(identical(other.nicheId, _this.nicheId) || other.nicheId == _this.nicheId)&&(identical(other.nicheName, _this.nicheName) || other.nicheName == _this.nicheName)&&(identical(other.nicheSlug, _this.nicheSlug) || other.nicheSlug == _this.nicheSlug)&&const DeepCollectionEquality().equals(other.services, _this.services));
}


@override
int get hashCode {
  final _this = this as ServiceCategoryDto;
  return Object.hash(runtimeType,_this.nicheId,_this.nicheName,_this.nicheSlug,const DeepCollectionEquality().hash(_this.services));
}

@override
String toString() {
  final _this = this as ServiceCategoryDto;
  return 'ServiceCategoryDto(nicheId: ${_this.nicheId}, nicheName: ${_this.nicheName}, nicheSlug: ${_this.nicheSlug}, services: ${_this.services})';
}


}

/// @nodoc
abstract mixin class $ServiceCategoryDtoCopyWith<$Res>  {
  factory $ServiceCategoryDtoCopyWith(ServiceCategoryDto value, $Res Function(ServiceCategoryDto) _then) = _$ServiceCategoryDtoCopyWithImpl;
@useResult
$Res call({
 String? nicheId, String? nicheName, String? nicheSlug, List<SalonServiceDto> services
});




}
/// @nodoc
class _$ServiceCategoryDtoCopyWithImpl<$Res>
    implements $ServiceCategoryDtoCopyWith<$Res> {
  _$ServiceCategoryDtoCopyWithImpl(this._self, this._then);

  final ServiceCategoryDto _self;
  final $Res Function(ServiceCategoryDto) _then;

/// Create a copy of ServiceCategoryDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? nicheId = freezed,Object? nicheName = freezed,Object? nicheSlug = freezed,Object? services = null,}) {
  return _then(ServiceCategoryDto(
nicheId: freezed == nicheId ? _self.nicheId : nicheId // ignore: cast_nullable_to_non_nullable
as String?,nicheName: freezed == nicheName ? _self.nicheName : nicheName // ignore: cast_nullable_to_non_nullable
as String?,nicheSlug: freezed == nicheSlug ? _self.nicheSlug : nicheSlug // ignore: cast_nullable_to_non_nullable
as String?,services: null == services ? _self.services : services // ignore: cast_nullable_to_non_nullable
as List<SalonServiceDto>,
  ));
}

}


/// Adds pattern-matching-related methods to [ServiceCategoryDto].
extension ServiceCategoryDtoPatterns on ServiceCategoryDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ServiceCategoryDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ServiceCategoryDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ServiceCategoryDto value)  $default,){
final _that = this;
switch (_that) {
case _ServiceCategoryDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ServiceCategoryDto value)?  $default,){
final _that = this;
switch (_that) {
case _ServiceCategoryDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? nicheId,  String? nicheName,  String? nicheSlug,  List<SalonServiceDto> services)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ServiceCategoryDto() when $default != null:
return $default(_that.nicheId,_that.nicheName,_that.nicheSlug,_that.services);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? nicheId,  String? nicheName,  String? nicheSlug,  List<SalonServiceDto> services)  $default,) {final _that = this;
switch (_that) {
case _ServiceCategoryDto():
return $default(_that.nicheId,_that.nicheName,_that.nicheSlug,_that.services);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? nicheId,  String? nicheName,  String? nicheSlug,  List<SalonServiceDto> services)?  $default,) {final _that = this;
switch (_that) {
case _ServiceCategoryDto() when $default != null:
return $default(_that.nicheId,_that.nicheName,_that.nicheSlug,_that.services);case _:
  return null;

}
}

}

/// @nodoc


class _ServiceCategoryDto implements ServiceCategoryDto {
  const _ServiceCategoryDto({this.nicheId, this.nicheName, this.nicheSlug,  List<SalonServiceDto> services = const []}): _services = services;
  

@override final  String? nicheId;
@override final  String? nicheName;
@override final  String? nicheSlug;
 final  List<SalonServiceDto> _services;
@override@JsonKey() List<SalonServiceDto> get services {
  if (_services is EqualUnmodifiableListView) return _services;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_services);
}


/// Create a copy of ServiceCategoryDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ServiceCategoryDtoCopyWith<_ServiceCategoryDto> get copyWith => __$ServiceCategoryDtoCopyWithImpl<_ServiceCategoryDto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ServiceCategoryDto&&(identical(other.nicheId, nicheId) || other.nicheId == nicheId)&&(identical(other.nicheName, nicheName) || other.nicheName == nicheName)&&(identical(other.nicheSlug, nicheSlug) || other.nicheSlug == nicheSlug)&&const DeepCollectionEquality().equals(other.services, _services));
}


@override
int get hashCode {
    return Object.hash(runtimeType,nicheId,nicheName,nicheSlug,const DeepCollectionEquality().hash(_services));
}

@override
String toString() {
    return 'ServiceCategoryDto(nicheId: $nicheId, nicheName: $nicheName, nicheSlug: $nicheSlug, services: $services)';
}


}

/// @nodoc
abstract mixin class _$ServiceCategoryDtoCopyWith<$Res> implements $ServiceCategoryDtoCopyWith<$Res> {
  factory _$ServiceCategoryDtoCopyWith(_ServiceCategoryDto value, $Res Function(_ServiceCategoryDto) _then) = __$ServiceCategoryDtoCopyWithImpl;
@override @useResult
$Res call({
 String? nicheId, String? nicheName, String? nicheSlug, List<SalonServiceDto> services
});




}
/// @nodoc
class __$ServiceCategoryDtoCopyWithImpl<$Res>
    implements _$ServiceCategoryDtoCopyWith<$Res> {
  __$ServiceCategoryDtoCopyWithImpl(this._self, this._then);

  final _ServiceCategoryDto _self;
  final $Res Function(_ServiceCategoryDto) _then;

/// Create a copy of ServiceCategoryDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? nicheId = freezed,Object? nicheName = freezed,Object? nicheSlug = freezed,Object? services = null,}) {
  return _then(_ServiceCategoryDto(
nicheId: freezed == nicheId ? _self.nicheId : nicheId // ignore: cast_nullable_to_non_nullable
as String?,nicheName: freezed == nicheName ? _self.nicheName : nicheName // ignore: cast_nullable_to_non_nullable
as String?,nicheSlug: freezed == nicheSlug ? _self.nicheSlug : nicheSlug // ignore: cast_nullable_to_non_nullable
as String?,services: null == services ? _self._services : services // ignore: cast_nullable_to_non_nullable
as List<SalonServiceDto>,
  ));
}


}

/// @nodoc
mixin _$SalonServicesDto {

 String? get status; String? get timezone; bool get canEdit; List<ServiceCategoryDto> get categories;
/// Create a copy of SalonServicesDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SalonServicesDtoCopyWith<SalonServicesDto> get copyWith => _$SalonServicesDtoCopyWithImpl<SalonServicesDto>(this as SalonServicesDto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SalonServicesDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SalonServicesDto&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.timezone, _this.timezone) || other.timezone == _this.timezone)&&(identical(other.canEdit, _this.canEdit) || other.canEdit == _this.canEdit)&&const DeepCollectionEquality().equals(other.categories, _this.categories));
}


@override
int get hashCode {
  final _this = this as SalonServicesDto;
  return Object.hash(runtimeType,_this.status,_this.timezone,_this.canEdit,const DeepCollectionEquality().hash(_this.categories));
}

@override
String toString() {
  final _this = this as SalonServicesDto;
  return 'SalonServicesDto(status: ${_this.status}, timezone: ${_this.timezone}, canEdit: ${_this.canEdit}, categories: ${_this.categories})';
}


}

/// @nodoc
abstract mixin class $SalonServicesDtoCopyWith<$Res>  {
  factory $SalonServicesDtoCopyWith(SalonServicesDto value, $Res Function(SalonServicesDto) _then) = _$SalonServicesDtoCopyWithImpl;
@useResult
$Res call({
 String? status, String? timezone, bool canEdit, List<ServiceCategoryDto> categories
});




}
/// @nodoc
class _$SalonServicesDtoCopyWithImpl<$Res>
    implements $SalonServicesDtoCopyWith<$Res> {
  _$SalonServicesDtoCopyWithImpl(this._self, this._then);

  final SalonServicesDto _self;
  final $Res Function(SalonServicesDto) _then;

/// Create a copy of SalonServicesDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = freezed,Object? timezone = freezed,Object? canEdit = null,Object? categories = null,}) {
  return _then(SalonServicesDto(
status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String?,timezone: freezed == timezone ? _self.timezone : timezone // ignore: cast_nullable_to_non_nullable
as String?,canEdit: null == canEdit ? _self.canEdit : canEdit // ignore: cast_nullable_to_non_nullable
as bool,categories: null == categories ? _self.categories : categories // ignore: cast_nullable_to_non_nullable
as List<ServiceCategoryDto>,
  ));
}

}


/// Adds pattern-matching-related methods to [SalonServicesDto].
extension SalonServicesDtoPatterns on SalonServicesDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SalonServicesDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SalonServicesDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SalonServicesDto value)  $default,){
final _that = this;
switch (_that) {
case _SalonServicesDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SalonServicesDto value)?  $default,){
final _that = this;
switch (_that) {
case _SalonServicesDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? status,  String? timezone,  bool canEdit,  List<ServiceCategoryDto> categories)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SalonServicesDto() when $default != null:
return $default(_that.status,_that.timezone,_that.canEdit,_that.categories);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? status,  String? timezone,  bool canEdit,  List<ServiceCategoryDto> categories)  $default,) {final _that = this;
switch (_that) {
case _SalonServicesDto():
return $default(_that.status,_that.timezone,_that.canEdit,_that.categories);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? status,  String? timezone,  bool canEdit,  List<ServiceCategoryDto> categories)?  $default,) {final _that = this;
switch (_that) {
case _SalonServicesDto() when $default != null:
return $default(_that.status,_that.timezone,_that.canEdit,_that.categories);case _:
  return null;

}
}

}

/// @nodoc


class _SalonServicesDto implements SalonServicesDto {
  const _SalonServicesDto({this.status, this.timezone, this.canEdit = false,  List<ServiceCategoryDto> categories = const []}): _categories = categories;
  

@override final  String? status;
@override final  String? timezone;
@override@JsonKey() final  bool canEdit;
 final  List<ServiceCategoryDto> _categories;
@override@JsonKey() List<ServiceCategoryDto> get categories {
  if (_categories is EqualUnmodifiableListView) return _categories;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_categories);
}


/// Create a copy of SalonServicesDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SalonServicesDtoCopyWith<_SalonServicesDto> get copyWith => __$SalonServicesDtoCopyWithImpl<_SalonServicesDto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SalonServicesDto&&(identical(other.status, status) || other.status == status)&&(identical(other.timezone, timezone) || other.timezone == timezone)&&(identical(other.canEdit, canEdit) || other.canEdit == canEdit)&&const DeepCollectionEquality().equals(other.categories, _categories));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,timezone,canEdit,const DeepCollectionEquality().hash(_categories));
}

@override
String toString() {
    return 'SalonServicesDto(status: $status, timezone: $timezone, canEdit: $canEdit, categories: $categories)';
}


}

/// @nodoc
abstract mixin class _$SalonServicesDtoCopyWith<$Res> implements $SalonServicesDtoCopyWith<$Res> {
  factory _$SalonServicesDtoCopyWith(_SalonServicesDto value, $Res Function(_SalonServicesDto) _then) = __$SalonServicesDtoCopyWithImpl;
@override @useResult
$Res call({
 String? status, String? timezone, bool canEdit, List<ServiceCategoryDto> categories
});




}
/// @nodoc
class __$SalonServicesDtoCopyWithImpl<$Res>
    implements _$SalonServicesDtoCopyWith<$Res> {
  __$SalonServicesDtoCopyWithImpl(this._self, this._then);

  final _SalonServicesDto _self;
  final $Res Function(_SalonServicesDto) _then;

/// Create a copy of SalonServicesDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = freezed,Object? timezone = freezed,Object? canEdit = null,Object? categories = null,}) {
  return _then(_SalonServicesDto(
status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String?,timezone: freezed == timezone ? _self.timezone : timezone // ignore: cast_nullable_to_non_nullable
as String?,canEdit: null == canEdit ? _self.canEdit : canEdit // ignore: cast_nullable_to_non_nullable
as bool,categories: null == categories ? _self._categories : categories // ignore: cast_nullable_to_non_nullable
as List<ServiceCategoryDto>,
  ));
}


}

// dart format on
