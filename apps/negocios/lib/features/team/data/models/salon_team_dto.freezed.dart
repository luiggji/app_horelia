// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'salon_team_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$StaffMemberDto {

 String? get id; String? get displayName; String? get roleShort; String? get roleLong; String? get bio; bool get active; int? get position; String? get access; bool get isMe; String? get photoPath; String? get photoSmallPath; List<String> get serviceIds; int? get portfolioCount; DateTime? get dataErasedAt; bool get canEditProfile;
/// Create a copy of StaffMemberDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StaffMemberDtoCopyWith<StaffMemberDto> get copyWith => _$StaffMemberDtoCopyWithImpl<StaffMemberDto>(this as StaffMemberDto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StaffMemberDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StaffMemberDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.displayName, _this.displayName) || other.displayName == _this.displayName)&&(identical(other.roleShort, _this.roleShort) || other.roleShort == _this.roleShort)&&(identical(other.roleLong, _this.roleLong) || other.roleLong == _this.roleLong)&&(identical(other.bio, _this.bio) || other.bio == _this.bio)&&(identical(other.active, _this.active) || other.active == _this.active)&&(identical(other.position, _this.position) || other.position == _this.position)&&(identical(other.access, _this.access) || other.access == _this.access)&&(identical(other.isMe, _this.isMe) || other.isMe == _this.isMe)&&(identical(other.photoPath, _this.photoPath) || other.photoPath == _this.photoPath)&&(identical(other.photoSmallPath, _this.photoSmallPath) || other.photoSmallPath == _this.photoSmallPath)&&const DeepCollectionEquality().equals(other.serviceIds, _this.serviceIds)&&(identical(other.portfolioCount, _this.portfolioCount) || other.portfolioCount == _this.portfolioCount)&&(identical(other.dataErasedAt, _this.dataErasedAt) || other.dataErasedAt == _this.dataErasedAt)&&(identical(other.canEditProfile, _this.canEditProfile) || other.canEditProfile == _this.canEditProfile));
}


@override
int get hashCode {
  final _this = this as StaffMemberDto;
  return Object.hash(runtimeType,_this.id,_this.displayName,_this.roleShort,_this.roleLong,_this.bio,_this.active,_this.position,_this.access,_this.isMe,_this.photoPath,_this.photoSmallPath,const DeepCollectionEquality().hash(_this.serviceIds),_this.portfolioCount,_this.dataErasedAt,_this.canEditProfile);
}

@override
String toString() {
  final _this = this as StaffMemberDto;
  return 'StaffMemberDto(id: ${_this.id}, displayName: ${_this.displayName}, roleShort: ${_this.roleShort}, roleLong: ${_this.roleLong}, bio: ${_this.bio}, active: ${_this.active}, position: ${_this.position}, access: ${_this.access}, isMe: ${_this.isMe}, photoPath: ${_this.photoPath}, photoSmallPath: ${_this.photoSmallPath}, serviceIds: ${_this.serviceIds}, portfolioCount: ${_this.portfolioCount}, dataErasedAt: ${_this.dataErasedAt}, canEditProfile: ${_this.canEditProfile})';
}


}

/// @nodoc
abstract mixin class $StaffMemberDtoCopyWith<$Res>  {
  factory $StaffMemberDtoCopyWith(StaffMemberDto value, $Res Function(StaffMemberDto) _then) = _$StaffMemberDtoCopyWithImpl;
@useResult
$Res call({
 String? id, String? displayName, String? roleShort, String? roleLong, String? bio, bool active, int? position, String? access, bool isMe, String? photoPath, String? photoSmallPath, List<String> serviceIds, int? portfolioCount, DateTime? dataErasedAt, bool canEditProfile
});




}
/// @nodoc
class _$StaffMemberDtoCopyWithImpl<$Res>
    implements $StaffMemberDtoCopyWith<$Res> {
  _$StaffMemberDtoCopyWithImpl(this._self, this._then);

  final StaffMemberDto _self;
  final $Res Function(StaffMemberDto) _then;

/// Create a copy of StaffMemberDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? displayName = freezed,Object? roleShort = freezed,Object? roleLong = freezed,Object? bio = freezed,Object? active = null,Object? position = freezed,Object? access = freezed,Object? isMe = null,Object? photoPath = freezed,Object? photoSmallPath = freezed,Object? serviceIds = null,Object? portfolioCount = freezed,Object? dataErasedAt = freezed,Object? canEditProfile = null,}) {
  return _then(StaffMemberDto(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,displayName: freezed == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String?,roleShort: freezed == roleShort ? _self.roleShort : roleShort // ignore: cast_nullable_to_non_nullable
as String?,roleLong: freezed == roleLong ? _self.roleLong : roleLong // ignore: cast_nullable_to_non_nullable
as String?,bio: freezed == bio ? _self.bio : bio // ignore: cast_nullable_to_non_nullable
as String?,active: null == active ? _self.active : active // ignore: cast_nullable_to_non_nullable
as bool,position: freezed == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as int?,access: freezed == access ? _self.access : access // ignore: cast_nullable_to_non_nullable
as String?,isMe: null == isMe ? _self.isMe : isMe // ignore: cast_nullable_to_non_nullable
as bool,photoPath: freezed == photoPath ? _self.photoPath : photoPath // ignore: cast_nullable_to_non_nullable
as String?,photoSmallPath: freezed == photoSmallPath ? _self.photoSmallPath : photoSmallPath // ignore: cast_nullable_to_non_nullable
as String?,serviceIds: null == serviceIds ? _self.serviceIds : serviceIds // ignore: cast_nullable_to_non_nullable
as List<String>,portfolioCount: freezed == portfolioCount ? _self.portfolioCount : portfolioCount // ignore: cast_nullable_to_non_nullable
as int?,dataErasedAt: freezed == dataErasedAt ? _self.dataErasedAt : dataErasedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,canEditProfile: null == canEditProfile ? _self.canEditProfile : canEditProfile // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [StaffMemberDto].
extension StaffMemberDtoPatterns on StaffMemberDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StaffMemberDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StaffMemberDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StaffMemberDto value)  $default,){
final _that = this;
switch (_that) {
case _StaffMemberDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StaffMemberDto value)?  $default,){
final _that = this;
switch (_that) {
case _StaffMemberDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? id,  String? displayName,  String? roleShort,  String? roleLong,  String? bio,  bool active,  int? position,  String? access,  bool isMe,  String? photoPath,  String? photoSmallPath,  List<String> serviceIds,  int? portfolioCount,  DateTime? dataErasedAt,  bool canEditProfile)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StaffMemberDto() when $default != null:
return $default(_that.id,_that.displayName,_that.roleShort,_that.roleLong,_that.bio,_that.active,_that.position,_that.access,_that.isMe,_that.photoPath,_that.photoSmallPath,_that.serviceIds,_that.portfolioCount,_that.dataErasedAt,_that.canEditProfile);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? id,  String? displayName,  String? roleShort,  String? roleLong,  String? bio,  bool active,  int? position,  String? access,  bool isMe,  String? photoPath,  String? photoSmallPath,  List<String> serviceIds,  int? portfolioCount,  DateTime? dataErasedAt,  bool canEditProfile)  $default,) {final _that = this;
switch (_that) {
case _StaffMemberDto():
return $default(_that.id,_that.displayName,_that.roleShort,_that.roleLong,_that.bio,_that.active,_that.position,_that.access,_that.isMe,_that.photoPath,_that.photoSmallPath,_that.serviceIds,_that.portfolioCount,_that.dataErasedAt,_that.canEditProfile);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? id,  String? displayName,  String? roleShort,  String? roleLong,  String? bio,  bool active,  int? position,  String? access,  bool isMe,  String? photoPath,  String? photoSmallPath,  List<String> serviceIds,  int? portfolioCount,  DateTime? dataErasedAt,  bool canEditProfile)?  $default,) {final _that = this;
switch (_that) {
case _StaffMemberDto() when $default != null:
return $default(_that.id,_that.displayName,_that.roleShort,_that.roleLong,_that.bio,_that.active,_that.position,_that.access,_that.isMe,_that.photoPath,_that.photoSmallPath,_that.serviceIds,_that.portfolioCount,_that.dataErasedAt,_that.canEditProfile);case _:
  return null;

}
}

}

/// @nodoc


class _StaffMemberDto implements StaffMemberDto {
  const _StaffMemberDto({this.id, this.displayName, this.roleShort, this.roleLong, this.bio, this.active = true, this.position, this.access, this.isMe = false, this.photoPath, this.photoSmallPath,  List<String> serviceIds = const [], this.portfolioCount, this.dataErasedAt, this.canEditProfile = false}): _serviceIds = serviceIds;
  

@override final  String? id;
@override final  String? displayName;
@override final  String? roleShort;
@override final  String? roleLong;
@override final  String? bio;
@override@JsonKey() final  bool active;
@override final  int? position;
@override final  String? access;
@override@JsonKey() final  bool isMe;
@override final  String? photoPath;
@override final  String? photoSmallPath;
 final  List<String> _serviceIds;
@override@JsonKey() List<String> get serviceIds {
  if (_serviceIds is EqualUnmodifiableListView) return _serviceIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_serviceIds);
}

@override final  int? portfolioCount;
@override final  DateTime? dataErasedAt;
@override@JsonKey() final  bool canEditProfile;

/// Create a copy of StaffMemberDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StaffMemberDtoCopyWith<_StaffMemberDto> get copyWith => __$StaffMemberDtoCopyWithImpl<_StaffMemberDto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StaffMemberDto&&(identical(other.id, id) || other.id == id)&&(identical(other.displayName, displayName) || other.displayName == displayName)&&(identical(other.roleShort, roleShort) || other.roleShort == roleShort)&&(identical(other.roleLong, roleLong) || other.roleLong == roleLong)&&(identical(other.bio, bio) || other.bio == bio)&&(identical(other.active, active) || other.active == active)&&(identical(other.position, position) || other.position == position)&&(identical(other.access, access) || other.access == access)&&(identical(other.isMe, isMe) || other.isMe == isMe)&&(identical(other.photoPath, photoPath) || other.photoPath == photoPath)&&(identical(other.photoSmallPath, photoSmallPath) || other.photoSmallPath == photoSmallPath)&&const DeepCollectionEquality().equals(other.serviceIds, _serviceIds)&&(identical(other.portfolioCount, portfolioCount) || other.portfolioCount == portfolioCount)&&(identical(other.dataErasedAt, dataErasedAt) || other.dataErasedAt == dataErasedAt)&&(identical(other.canEditProfile, canEditProfile) || other.canEditProfile == canEditProfile));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,displayName,roleShort,roleLong,bio,active,position,access,isMe,photoPath,photoSmallPath,const DeepCollectionEquality().hash(_serviceIds),portfolioCount,dataErasedAt,canEditProfile);
}

@override
String toString() {
    return 'StaffMemberDto(id: $id, displayName: $displayName, roleShort: $roleShort, roleLong: $roleLong, bio: $bio, active: $active, position: $position, access: $access, isMe: $isMe, photoPath: $photoPath, photoSmallPath: $photoSmallPath, serviceIds: $serviceIds, portfolioCount: $portfolioCount, dataErasedAt: $dataErasedAt, canEditProfile: $canEditProfile)';
}


}

/// @nodoc
abstract mixin class _$StaffMemberDtoCopyWith<$Res> implements $StaffMemberDtoCopyWith<$Res> {
  factory _$StaffMemberDtoCopyWith(_StaffMemberDto value, $Res Function(_StaffMemberDto) _then) = __$StaffMemberDtoCopyWithImpl;
@override @useResult
$Res call({
 String? id, String? displayName, String? roleShort, String? roleLong, String? bio, bool active, int? position, String? access, bool isMe, String? photoPath, String? photoSmallPath, List<String> serviceIds, int? portfolioCount, DateTime? dataErasedAt, bool canEditProfile
});




}
/// @nodoc
class __$StaffMemberDtoCopyWithImpl<$Res>
    implements _$StaffMemberDtoCopyWith<$Res> {
  __$StaffMemberDtoCopyWithImpl(this._self, this._then);

  final _StaffMemberDto _self;
  final $Res Function(_StaffMemberDto) _then;

/// Create a copy of StaffMemberDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? displayName = freezed,Object? roleShort = freezed,Object? roleLong = freezed,Object? bio = freezed,Object? active = null,Object? position = freezed,Object? access = freezed,Object? isMe = null,Object? photoPath = freezed,Object? photoSmallPath = freezed,Object? serviceIds = null,Object? portfolioCount = freezed,Object? dataErasedAt = freezed,Object? canEditProfile = null,}) {
  return _then(_StaffMemberDto(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,displayName: freezed == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String?,roleShort: freezed == roleShort ? _self.roleShort : roleShort // ignore: cast_nullable_to_non_nullable
as String?,roleLong: freezed == roleLong ? _self.roleLong : roleLong // ignore: cast_nullable_to_non_nullable
as String?,bio: freezed == bio ? _self.bio : bio // ignore: cast_nullable_to_non_nullable
as String?,active: null == active ? _self.active : active // ignore: cast_nullable_to_non_nullable
as bool,position: freezed == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as int?,access: freezed == access ? _self.access : access // ignore: cast_nullable_to_non_nullable
as String?,isMe: null == isMe ? _self.isMe : isMe // ignore: cast_nullable_to_non_nullable
as bool,photoPath: freezed == photoPath ? _self.photoPath : photoPath // ignore: cast_nullable_to_non_nullable
as String?,photoSmallPath: freezed == photoSmallPath ? _self.photoSmallPath : photoSmallPath // ignore: cast_nullable_to_non_nullable
as String?,serviceIds: null == serviceIds ? _self._serviceIds : serviceIds // ignore: cast_nullable_to_non_nullable
as List<String>,portfolioCount: freezed == portfolioCount ? _self.portfolioCount : portfolioCount // ignore: cast_nullable_to_non_nullable
as int?,dataErasedAt: freezed == dataErasedAt ? _self.dataErasedAt : dataErasedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,canEditProfile: null == canEditProfile ? _self.canEditProfile : canEditProfile // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
mixin _$PlanUsageDto {

 String? get code; String? get name; int? get maxActiveStaff; int? get activeStaff; String? get nextCode; String? get nextName; int? get nextMaxActiveStaff;
/// Create a copy of PlanUsageDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlanUsageDtoCopyWith<PlanUsageDto> get copyWith => _$PlanUsageDtoCopyWithImpl<PlanUsageDto>(this as PlanUsageDto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PlanUsageDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlanUsageDto&&(identical(other.code, _this.code) || other.code == _this.code)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.maxActiveStaff, _this.maxActiveStaff) || other.maxActiveStaff == _this.maxActiveStaff)&&(identical(other.activeStaff, _this.activeStaff) || other.activeStaff == _this.activeStaff)&&(identical(other.nextCode, _this.nextCode) || other.nextCode == _this.nextCode)&&(identical(other.nextName, _this.nextName) || other.nextName == _this.nextName)&&(identical(other.nextMaxActiveStaff, _this.nextMaxActiveStaff) || other.nextMaxActiveStaff == _this.nextMaxActiveStaff));
}


@override
int get hashCode {
  final _this = this as PlanUsageDto;
  return Object.hash(runtimeType,_this.code,_this.name,_this.maxActiveStaff,_this.activeStaff,_this.nextCode,_this.nextName,_this.nextMaxActiveStaff);
}

@override
String toString() {
  final _this = this as PlanUsageDto;
  return 'PlanUsageDto(code: ${_this.code}, name: ${_this.name}, maxActiveStaff: ${_this.maxActiveStaff}, activeStaff: ${_this.activeStaff}, nextCode: ${_this.nextCode}, nextName: ${_this.nextName}, nextMaxActiveStaff: ${_this.nextMaxActiveStaff})';
}


}

/// @nodoc
abstract mixin class $PlanUsageDtoCopyWith<$Res>  {
  factory $PlanUsageDtoCopyWith(PlanUsageDto value, $Res Function(PlanUsageDto) _then) = _$PlanUsageDtoCopyWithImpl;
@useResult
$Res call({
 String? code, String? name, int? maxActiveStaff, int? activeStaff, String? nextCode, String? nextName, int? nextMaxActiveStaff
});




}
/// @nodoc
class _$PlanUsageDtoCopyWithImpl<$Res>
    implements $PlanUsageDtoCopyWith<$Res> {
  _$PlanUsageDtoCopyWithImpl(this._self, this._then);

  final PlanUsageDto _self;
  final $Res Function(PlanUsageDto) _then;

/// Create a copy of PlanUsageDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? code = freezed,Object? name = freezed,Object? maxActiveStaff = freezed,Object? activeStaff = freezed,Object? nextCode = freezed,Object? nextName = freezed,Object? nextMaxActiveStaff = freezed,}) {
  return _then(PlanUsageDto(
code: freezed == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,maxActiveStaff: freezed == maxActiveStaff ? _self.maxActiveStaff : maxActiveStaff // ignore: cast_nullable_to_non_nullable
as int?,activeStaff: freezed == activeStaff ? _self.activeStaff : activeStaff // ignore: cast_nullable_to_non_nullable
as int?,nextCode: freezed == nextCode ? _self.nextCode : nextCode // ignore: cast_nullable_to_non_nullable
as String?,nextName: freezed == nextName ? _self.nextName : nextName // ignore: cast_nullable_to_non_nullable
as String?,nextMaxActiveStaff: freezed == nextMaxActiveStaff ? _self.nextMaxActiveStaff : nextMaxActiveStaff // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [PlanUsageDto].
extension PlanUsageDtoPatterns on PlanUsageDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PlanUsageDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PlanUsageDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PlanUsageDto value)  $default,){
final _that = this;
switch (_that) {
case _PlanUsageDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PlanUsageDto value)?  $default,){
final _that = this;
switch (_that) {
case _PlanUsageDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? code,  String? name,  int? maxActiveStaff,  int? activeStaff,  String? nextCode,  String? nextName,  int? nextMaxActiveStaff)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PlanUsageDto() when $default != null:
return $default(_that.code,_that.name,_that.maxActiveStaff,_that.activeStaff,_that.nextCode,_that.nextName,_that.nextMaxActiveStaff);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? code,  String? name,  int? maxActiveStaff,  int? activeStaff,  String? nextCode,  String? nextName,  int? nextMaxActiveStaff)  $default,) {final _that = this;
switch (_that) {
case _PlanUsageDto():
return $default(_that.code,_that.name,_that.maxActiveStaff,_that.activeStaff,_that.nextCode,_that.nextName,_that.nextMaxActiveStaff);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? code,  String? name,  int? maxActiveStaff,  int? activeStaff,  String? nextCode,  String? nextName,  int? nextMaxActiveStaff)?  $default,) {final _that = this;
switch (_that) {
case _PlanUsageDto() when $default != null:
return $default(_that.code,_that.name,_that.maxActiveStaff,_that.activeStaff,_that.nextCode,_that.nextName,_that.nextMaxActiveStaff);case _:
  return null;

}
}

}

/// @nodoc


class _PlanUsageDto implements PlanUsageDto {
  const _PlanUsageDto({this.code, this.name, this.maxActiveStaff, this.activeStaff, this.nextCode, this.nextName, this.nextMaxActiveStaff});
  

@override final  String? code;
@override final  String? name;
@override final  int? maxActiveStaff;
@override final  int? activeStaff;
@override final  String? nextCode;
@override final  String? nextName;
@override final  int? nextMaxActiveStaff;

/// Create a copy of PlanUsageDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PlanUsageDtoCopyWith<_PlanUsageDto> get copyWith => __$PlanUsageDtoCopyWithImpl<_PlanUsageDto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PlanUsageDto&&(identical(other.code, code) || other.code == code)&&(identical(other.name, name) || other.name == name)&&(identical(other.maxActiveStaff, maxActiveStaff) || other.maxActiveStaff == maxActiveStaff)&&(identical(other.activeStaff, activeStaff) || other.activeStaff == activeStaff)&&(identical(other.nextCode, nextCode) || other.nextCode == nextCode)&&(identical(other.nextName, nextName) || other.nextName == nextName)&&(identical(other.nextMaxActiveStaff, nextMaxActiveStaff) || other.nextMaxActiveStaff == nextMaxActiveStaff));
}


@override
int get hashCode {
    return Object.hash(runtimeType,code,name,maxActiveStaff,activeStaff,nextCode,nextName,nextMaxActiveStaff);
}

@override
String toString() {
    return 'PlanUsageDto(code: $code, name: $name, maxActiveStaff: $maxActiveStaff, activeStaff: $activeStaff, nextCode: $nextCode, nextName: $nextName, nextMaxActiveStaff: $nextMaxActiveStaff)';
}


}

/// @nodoc
abstract mixin class _$PlanUsageDtoCopyWith<$Res> implements $PlanUsageDtoCopyWith<$Res> {
  factory _$PlanUsageDtoCopyWith(_PlanUsageDto value, $Res Function(_PlanUsageDto) _then) = __$PlanUsageDtoCopyWithImpl;
@override @useResult
$Res call({
 String? code, String? name, int? maxActiveStaff, int? activeStaff, String? nextCode, String? nextName, int? nextMaxActiveStaff
});




}
/// @nodoc
class __$PlanUsageDtoCopyWithImpl<$Res>
    implements _$PlanUsageDtoCopyWith<$Res> {
  __$PlanUsageDtoCopyWithImpl(this._self, this._then);

  final _PlanUsageDto _self;
  final $Res Function(_PlanUsageDto) _then;

/// Create a copy of PlanUsageDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? code = freezed,Object? name = freezed,Object? maxActiveStaff = freezed,Object? activeStaff = freezed,Object? nextCode = freezed,Object? nextName = freezed,Object? nextMaxActiveStaff = freezed,}) {
  return _then(_PlanUsageDto(
code: freezed == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,maxActiveStaff: freezed == maxActiveStaff ? _self.maxActiveStaff : maxActiveStaff // ignore: cast_nullable_to_non_nullable
as int?,activeStaff: freezed == activeStaff ? _self.activeStaff : activeStaff // ignore: cast_nullable_to_non_nullable
as int?,nextCode: freezed == nextCode ? _self.nextCode : nextCode // ignore: cast_nullable_to_non_nullable
as String?,nextName: freezed == nextName ? _self.nextName : nextName // ignore: cast_nullable_to_non_nullable
as String?,nextMaxActiveStaff: freezed == nextMaxActiveStaff ? _self.nextMaxActiveStaff : nextMaxActiveStaff // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

/// @nodoc
mixin _$SalonTeamDto {

 bool get canEdit; bool get canManageTimeOff; PlanUsageDto? get plan; List<StaffMemberDto> get staff;
/// Create a copy of SalonTeamDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SalonTeamDtoCopyWith<SalonTeamDto> get copyWith => _$SalonTeamDtoCopyWithImpl<SalonTeamDto>(this as SalonTeamDto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SalonTeamDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SalonTeamDto&&(identical(other.canEdit, _this.canEdit) || other.canEdit == _this.canEdit)&&(identical(other.canManageTimeOff, _this.canManageTimeOff) || other.canManageTimeOff == _this.canManageTimeOff)&&(identical(other.plan, _this.plan) || other.plan == _this.plan)&&const DeepCollectionEquality().equals(other.staff, _this.staff));
}


@override
int get hashCode {
  final _this = this as SalonTeamDto;
  return Object.hash(runtimeType,_this.canEdit,_this.canManageTimeOff,_this.plan,const DeepCollectionEquality().hash(_this.staff));
}

@override
String toString() {
  final _this = this as SalonTeamDto;
  return 'SalonTeamDto(canEdit: ${_this.canEdit}, canManageTimeOff: ${_this.canManageTimeOff}, plan: ${_this.plan}, staff: ${_this.staff})';
}


}

/// @nodoc
abstract mixin class $SalonTeamDtoCopyWith<$Res>  {
  factory $SalonTeamDtoCopyWith(SalonTeamDto value, $Res Function(SalonTeamDto) _then) = _$SalonTeamDtoCopyWithImpl;
@useResult
$Res call({
 bool canEdit, bool canManageTimeOff, PlanUsageDto? plan, List<StaffMemberDto> staff
});


$PlanUsageDtoCopyWith<$Res>? get plan;

}
/// @nodoc
class _$SalonTeamDtoCopyWithImpl<$Res>
    implements $SalonTeamDtoCopyWith<$Res> {
  _$SalonTeamDtoCopyWithImpl(this._self, this._then);

  final SalonTeamDto _self;
  final $Res Function(SalonTeamDto) _then;

/// Create a copy of SalonTeamDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? canEdit = null,Object? canManageTimeOff = null,Object? plan = freezed,Object? staff = null,}) {
  return _then(SalonTeamDto(
canEdit: null == canEdit ? _self.canEdit : canEdit // ignore: cast_nullable_to_non_nullable
as bool,canManageTimeOff: null == canManageTimeOff ? _self.canManageTimeOff : canManageTimeOff // ignore: cast_nullable_to_non_nullable
as bool,plan: freezed == plan ? _self.plan : plan // ignore: cast_nullable_to_non_nullable
as PlanUsageDto?,staff: null == staff ? _self.staff : staff // ignore: cast_nullable_to_non_nullable
as List<StaffMemberDto>,
  ));
}
/// Create a copy of SalonTeamDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PlanUsageDtoCopyWith<$Res>? get plan {
    if (_self.plan == null) {
    return null;
  }

  return $PlanUsageDtoCopyWith<$Res>(_self.plan!, (value) {
    return _then(_self.copyWith(plan: value));
  });
}
}


/// Adds pattern-matching-related methods to [SalonTeamDto].
extension SalonTeamDtoPatterns on SalonTeamDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SalonTeamDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SalonTeamDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SalonTeamDto value)  $default,){
final _that = this;
switch (_that) {
case _SalonTeamDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SalonTeamDto value)?  $default,){
final _that = this;
switch (_that) {
case _SalonTeamDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool canEdit,  bool canManageTimeOff,  PlanUsageDto? plan,  List<StaffMemberDto> staff)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SalonTeamDto() when $default != null:
return $default(_that.canEdit,_that.canManageTimeOff,_that.plan,_that.staff);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool canEdit,  bool canManageTimeOff,  PlanUsageDto? plan,  List<StaffMemberDto> staff)  $default,) {final _that = this;
switch (_that) {
case _SalonTeamDto():
return $default(_that.canEdit,_that.canManageTimeOff,_that.plan,_that.staff);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool canEdit,  bool canManageTimeOff,  PlanUsageDto? plan,  List<StaffMemberDto> staff)?  $default,) {final _that = this;
switch (_that) {
case _SalonTeamDto() when $default != null:
return $default(_that.canEdit,_that.canManageTimeOff,_that.plan,_that.staff);case _:
  return null;

}
}

}

/// @nodoc


class _SalonTeamDto implements SalonTeamDto {
  const _SalonTeamDto({this.canEdit = false, this.canManageTimeOff = false, this.plan,  List<StaffMemberDto> staff = const []}): _staff = staff;
  

@override@JsonKey() final  bool canEdit;
@override@JsonKey() final  bool canManageTimeOff;
@override final  PlanUsageDto? plan;
 final  List<StaffMemberDto> _staff;
@override@JsonKey() List<StaffMemberDto> get staff {
  if (_staff is EqualUnmodifiableListView) return _staff;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_staff);
}


/// Create a copy of SalonTeamDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SalonTeamDtoCopyWith<_SalonTeamDto> get copyWith => __$SalonTeamDtoCopyWithImpl<_SalonTeamDto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SalonTeamDto&&(identical(other.canEdit, canEdit) || other.canEdit == canEdit)&&(identical(other.canManageTimeOff, canManageTimeOff) || other.canManageTimeOff == canManageTimeOff)&&(identical(other.plan, plan) || other.plan == plan)&&const DeepCollectionEquality().equals(other.staff, _staff));
}


@override
int get hashCode {
    return Object.hash(runtimeType,canEdit,canManageTimeOff,plan,const DeepCollectionEquality().hash(_staff));
}

@override
String toString() {
    return 'SalonTeamDto(canEdit: $canEdit, canManageTimeOff: $canManageTimeOff, plan: $plan, staff: $staff)';
}


}

/// @nodoc
abstract mixin class _$SalonTeamDtoCopyWith<$Res> implements $SalonTeamDtoCopyWith<$Res> {
  factory _$SalonTeamDtoCopyWith(_SalonTeamDto value, $Res Function(_SalonTeamDto) _then) = __$SalonTeamDtoCopyWithImpl;
@override @useResult
$Res call({
 bool canEdit, bool canManageTimeOff, PlanUsageDto? plan, List<StaffMemberDto> staff
});


@override $PlanUsageDtoCopyWith<$Res>? get plan;

}
/// @nodoc
class __$SalonTeamDtoCopyWithImpl<$Res>
    implements _$SalonTeamDtoCopyWith<$Res> {
  __$SalonTeamDtoCopyWithImpl(this._self, this._then);

  final _SalonTeamDto _self;
  final $Res Function(_SalonTeamDto) _then;

/// Create a copy of SalonTeamDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? canEdit = null,Object? canManageTimeOff = null,Object? plan = freezed,Object? staff = null,}) {
  return _then(_SalonTeamDto(
canEdit: null == canEdit ? _self.canEdit : canEdit // ignore: cast_nullable_to_non_nullable
as bool,canManageTimeOff: null == canManageTimeOff ? _self.canManageTimeOff : canManageTimeOff // ignore: cast_nullable_to_non_nullable
as bool,plan: freezed == plan ? _self.plan : plan // ignore: cast_nullable_to_non_nullable
as PlanUsageDto?,staff: null == staff ? _self._staff : staff // ignore: cast_nullable_to_non_nullable
as List<StaffMemberDto>,
  ));
}

/// Create a copy of SalonTeamDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PlanUsageDtoCopyWith<$Res>? get plan {
    if (_self.plan == null) {
    return null;
  }

  return $PlanUsageDtoCopyWith<$Res>(_self.plan!, (value) {
    return _then(_self.copyWith(plan: value));
  });
}
}

// dart format on
