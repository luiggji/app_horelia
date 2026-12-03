// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'appointment_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AppointmentPlaceDto {

 String get id; String get slug; String get name; String get initials; String get addressLine;/// `#RRGGBB`.
 String? get accentColor;/// The path of the logo in the bucket of the catalog.
 String? get logoPath;/// `+55...`.
 String? get whatsappE164; bool get acceptsBookings;
/// Create a copy of AppointmentPlaceDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppointmentPlaceDtoCopyWith<AppointmentPlaceDto> get copyWith => _$AppointmentPlaceDtoCopyWithImpl<AppointmentPlaceDto>(this as AppointmentPlaceDto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AppointmentPlaceDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AppointmentPlaceDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.slug, _this.slug) || other.slug == _this.slug)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.initials, _this.initials) || other.initials == _this.initials)&&(identical(other.addressLine, _this.addressLine) || other.addressLine == _this.addressLine)&&(identical(other.accentColor, _this.accentColor) || other.accentColor == _this.accentColor)&&(identical(other.logoPath, _this.logoPath) || other.logoPath == _this.logoPath)&&(identical(other.whatsappE164, _this.whatsappE164) || other.whatsappE164 == _this.whatsappE164)&&(identical(other.acceptsBookings, _this.acceptsBookings) || other.acceptsBookings == _this.acceptsBookings));
}


@override
int get hashCode {
  final _this = this as AppointmentPlaceDto;
  return Object.hash(runtimeType,_this.id,_this.slug,_this.name,_this.initials,_this.addressLine,_this.accentColor,_this.logoPath,_this.whatsappE164,_this.acceptsBookings);
}

@override
String toString() {
  final _this = this as AppointmentPlaceDto;
  return 'AppointmentPlaceDto(id: ${_this.id}, slug: ${_this.slug}, name: ${_this.name}, initials: ${_this.initials}, addressLine: ${_this.addressLine}, accentColor: ${_this.accentColor}, logoPath: ${_this.logoPath}, whatsappE164: ${_this.whatsappE164}, acceptsBookings: ${_this.acceptsBookings})';
}


}

/// @nodoc
abstract mixin class $AppointmentPlaceDtoCopyWith<$Res>  {
  factory $AppointmentPlaceDtoCopyWith(AppointmentPlaceDto value, $Res Function(AppointmentPlaceDto) _then) = _$AppointmentPlaceDtoCopyWithImpl;
@useResult
$Res call({
 String id, String slug, String name, String initials, String addressLine, String? accentColor, String? logoPath, String? whatsappE164, bool acceptsBookings
});




}
/// @nodoc
class _$AppointmentPlaceDtoCopyWithImpl<$Res>
    implements $AppointmentPlaceDtoCopyWith<$Res> {
  _$AppointmentPlaceDtoCopyWithImpl(this._self, this._then);

  final AppointmentPlaceDto _self;
  final $Res Function(AppointmentPlaceDto) _then;

/// Create a copy of AppointmentPlaceDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? slug = null,Object? name = null,Object? initials = null,Object? addressLine = null,Object? accentColor = freezed,Object? logoPath = freezed,Object? whatsappE164 = freezed,Object? acceptsBookings = null,}) {
  return _then(AppointmentPlaceDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,initials: null == initials ? _self.initials : initials // ignore: cast_nullable_to_non_nullable
as String,addressLine: null == addressLine ? _self.addressLine : addressLine // ignore: cast_nullable_to_non_nullable
as String,accentColor: freezed == accentColor ? _self.accentColor : accentColor // ignore: cast_nullable_to_non_nullable
as String?,logoPath: freezed == logoPath ? _self.logoPath : logoPath // ignore: cast_nullable_to_non_nullable
as String?,whatsappE164: freezed == whatsappE164 ? _self.whatsappE164 : whatsappE164 // ignore: cast_nullable_to_non_nullable
as String?,acceptsBookings: null == acceptsBookings ? _self.acceptsBookings : acceptsBookings // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [AppointmentPlaceDto].
extension AppointmentPlaceDtoPatterns on AppointmentPlaceDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AppointmentPlaceDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AppointmentPlaceDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AppointmentPlaceDto value)  $default,){
final _that = this;
switch (_that) {
case _AppointmentPlaceDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AppointmentPlaceDto value)?  $default,){
final _that = this;
switch (_that) {
case _AppointmentPlaceDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String slug,  String name,  String initials,  String addressLine,  String? accentColor,  String? logoPath,  String? whatsappE164,  bool acceptsBookings)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AppointmentPlaceDto() when $default != null:
return $default(_that.id,_that.slug,_that.name,_that.initials,_that.addressLine,_that.accentColor,_that.logoPath,_that.whatsappE164,_that.acceptsBookings);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String slug,  String name,  String initials,  String addressLine,  String? accentColor,  String? logoPath,  String? whatsappE164,  bool acceptsBookings)  $default,) {final _that = this;
switch (_that) {
case _AppointmentPlaceDto():
return $default(_that.id,_that.slug,_that.name,_that.initials,_that.addressLine,_that.accentColor,_that.logoPath,_that.whatsappE164,_that.acceptsBookings);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String slug,  String name,  String initials,  String addressLine,  String? accentColor,  String? logoPath,  String? whatsappE164,  bool acceptsBookings)?  $default,) {final _that = this;
switch (_that) {
case _AppointmentPlaceDto() when $default != null:
return $default(_that.id,_that.slug,_that.name,_that.initials,_that.addressLine,_that.accentColor,_that.logoPath,_that.whatsappE164,_that.acceptsBookings);case _:
  return null;

}
}

}

/// @nodoc


class _AppointmentPlaceDto implements AppointmentPlaceDto {
  const _AppointmentPlaceDto({required this.id, required this.slug, required this.name, required this.initials, required this.addressLine, this.accentColor, this.logoPath, this.whatsappE164, this.acceptsBookings = true});
  

@override final  String id;
@override final  String slug;
@override final  String name;
@override final  String initials;
@override final  String addressLine;
/// `#RRGGBB`.
@override final  String? accentColor;
/// The path of the logo in the bucket of the catalog.
@override final  String? logoPath;
/// `+55...`.
@override final  String? whatsappE164;
@override@JsonKey() final  bool acceptsBookings;

/// Create a copy of AppointmentPlaceDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AppointmentPlaceDtoCopyWith<_AppointmentPlaceDto> get copyWith => __$AppointmentPlaceDtoCopyWithImpl<_AppointmentPlaceDto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AppointmentPlaceDto&&(identical(other.id, id) || other.id == id)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.name, name) || other.name == name)&&(identical(other.initials, initials) || other.initials == initials)&&(identical(other.addressLine, addressLine) || other.addressLine == addressLine)&&(identical(other.accentColor, accentColor) || other.accentColor == accentColor)&&(identical(other.logoPath, logoPath) || other.logoPath == logoPath)&&(identical(other.whatsappE164, whatsappE164) || other.whatsappE164 == whatsappE164)&&(identical(other.acceptsBookings, acceptsBookings) || other.acceptsBookings == acceptsBookings));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,slug,name,initials,addressLine,accentColor,logoPath,whatsappE164,acceptsBookings);
}

@override
String toString() {
    return 'AppointmentPlaceDto(id: $id, slug: $slug, name: $name, initials: $initials, addressLine: $addressLine, accentColor: $accentColor, logoPath: $logoPath, whatsappE164: $whatsappE164, acceptsBookings: $acceptsBookings)';
}


}

/// @nodoc
abstract mixin class _$AppointmentPlaceDtoCopyWith<$Res> implements $AppointmentPlaceDtoCopyWith<$Res> {
  factory _$AppointmentPlaceDtoCopyWith(_AppointmentPlaceDto value, $Res Function(_AppointmentPlaceDto) _then) = __$AppointmentPlaceDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String slug, String name, String initials, String addressLine, String? accentColor, String? logoPath, String? whatsappE164, bool acceptsBookings
});




}
/// @nodoc
class __$AppointmentPlaceDtoCopyWithImpl<$Res>
    implements _$AppointmentPlaceDtoCopyWith<$Res> {
  __$AppointmentPlaceDtoCopyWithImpl(this._self, this._then);

  final _AppointmentPlaceDto _self;
  final $Res Function(_AppointmentPlaceDto) _then;

/// Create a copy of AppointmentPlaceDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? slug = null,Object? name = null,Object? initials = null,Object? addressLine = null,Object? accentColor = freezed,Object? logoPath = freezed,Object? whatsappE164 = freezed,Object? acceptsBookings = null,}) {
  return _then(_AppointmentPlaceDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,initials: null == initials ? _self.initials : initials // ignore: cast_nullable_to_non_nullable
as String,addressLine: null == addressLine ? _self.addressLine : addressLine // ignore: cast_nullable_to_non_nullable
as String,accentColor: freezed == accentColor ? _self.accentColor : accentColor // ignore: cast_nullable_to_non_nullable
as String?,logoPath: freezed == logoPath ? _self.logoPath : logoPath // ignore: cast_nullable_to_non_nullable
as String?,whatsappE164: freezed == whatsappE164 ? _self.whatsappE164 : whatsappE164 // ignore: cast_nullable_to_non_nullable
as String?,acceptsBookings: null == acceptsBookings ? _self.acceptsBookings : acceptsBookings // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
mixin _$AppointmentServiceDto {

 String get name; DateTime get startsAt; int get durationMinutes; int get priceCents;/// `fixed`, `from` or `on_evaluation`.
 String get priceMode; String? get variantName; List<String> get addonNames; String? get professionalId; String? get professionalName; String? get imagePath;
/// Create a copy of AppointmentServiceDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppointmentServiceDtoCopyWith<AppointmentServiceDto> get copyWith => _$AppointmentServiceDtoCopyWithImpl<AppointmentServiceDto>(this as AppointmentServiceDto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AppointmentServiceDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AppointmentServiceDto&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.startsAt, _this.startsAt) || other.startsAt == _this.startsAt)&&(identical(other.durationMinutes, _this.durationMinutes) || other.durationMinutes == _this.durationMinutes)&&(identical(other.priceCents, _this.priceCents) || other.priceCents == _this.priceCents)&&(identical(other.priceMode, _this.priceMode) || other.priceMode == _this.priceMode)&&(identical(other.variantName, _this.variantName) || other.variantName == _this.variantName)&&const DeepCollectionEquality().equals(other.addonNames, _this.addonNames)&&(identical(other.professionalId, _this.professionalId) || other.professionalId == _this.professionalId)&&(identical(other.professionalName, _this.professionalName) || other.professionalName == _this.professionalName)&&(identical(other.imagePath, _this.imagePath) || other.imagePath == _this.imagePath));
}


@override
int get hashCode {
  final _this = this as AppointmentServiceDto;
  return Object.hash(runtimeType,_this.name,_this.startsAt,_this.durationMinutes,_this.priceCents,_this.priceMode,_this.variantName,const DeepCollectionEquality().hash(_this.addonNames),_this.professionalId,_this.professionalName,_this.imagePath);
}

@override
String toString() {
  final _this = this as AppointmentServiceDto;
  return 'AppointmentServiceDto(name: ${_this.name}, startsAt: ${_this.startsAt}, durationMinutes: ${_this.durationMinutes}, priceCents: ${_this.priceCents}, priceMode: ${_this.priceMode}, variantName: ${_this.variantName}, addonNames: ${_this.addonNames}, professionalId: ${_this.professionalId}, professionalName: ${_this.professionalName}, imagePath: ${_this.imagePath})';
}


}

/// @nodoc
abstract mixin class $AppointmentServiceDtoCopyWith<$Res>  {
  factory $AppointmentServiceDtoCopyWith(AppointmentServiceDto value, $Res Function(AppointmentServiceDto) _then) = _$AppointmentServiceDtoCopyWithImpl;
@useResult
$Res call({
 String name, DateTime startsAt, int durationMinutes, int priceCents, String priceMode, String? variantName, List<String> addonNames, String? professionalId, String? professionalName, String? imagePath
});




}
/// @nodoc
class _$AppointmentServiceDtoCopyWithImpl<$Res>
    implements $AppointmentServiceDtoCopyWith<$Res> {
  _$AppointmentServiceDtoCopyWithImpl(this._self, this._then);

  final AppointmentServiceDto _self;
  final $Res Function(AppointmentServiceDto) _then;

/// Create a copy of AppointmentServiceDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? startsAt = null,Object? durationMinutes = null,Object? priceCents = null,Object? priceMode = null,Object? variantName = freezed,Object? addonNames = null,Object? professionalId = freezed,Object? professionalName = freezed,Object? imagePath = freezed,}) {
  return _then(AppointmentServiceDto(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,startsAt: null == startsAt ? _self.startsAt : startsAt // ignore: cast_nullable_to_non_nullable
as DateTime,durationMinutes: null == durationMinutes ? _self.durationMinutes : durationMinutes // ignore: cast_nullable_to_non_nullable
as int,priceCents: null == priceCents ? _self.priceCents : priceCents // ignore: cast_nullable_to_non_nullable
as int,priceMode: null == priceMode ? _self.priceMode : priceMode // ignore: cast_nullable_to_non_nullable
as String,variantName: freezed == variantName ? _self.variantName : variantName // ignore: cast_nullable_to_non_nullable
as String?,addonNames: null == addonNames ? _self.addonNames : addonNames // ignore: cast_nullable_to_non_nullable
as List<String>,professionalId: freezed == professionalId ? _self.professionalId : professionalId // ignore: cast_nullable_to_non_nullable
as String?,professionalName: freezed == professionalName ? _self.professionalName : professionalName // ignore: cast_nullable_to_non_nullable
as String?,imagePath: freezed == imagePath ? _self.imagePath : imagePath // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [AppointmentServiceDto].
extension AppointmentServiceDtoPatterns on AppointmentServiceDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AppointmentServiceDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AppointmentServiceDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AppointmentServiceDto value)  $default,){
final _that = this;
switch (_that) {
case _AppointmentServiceDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AppointmentServiceDto value)?  $default,){
final _that = this;
switch (_that) {
case _AppointmentServiceDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  DateTime startsAt,  int durationMinutes,  int priceCents,  String priceMode,  String? variantName,  List<String> addonNames,  String? professionalId,  String? professionalName,  String? imagePath)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AppointmentServiceDto() when $default != null:
return $default(_that.name,_that.startsAt,_that.durationMinutes,_that.priceCents,_that.priceMode,_that.variantName,_that.addonNames,_that.professionalId,_that.professionalName,_that.imagePath);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  DateTime startsAt,  int durationMinutes,  int priceCents,  String priceMode,  String? variantName,  List<String> addonNames,  String? professionalId,  String? professionalName,  String? imagePath)  $default,) {final _that = this;
switch (_that) {
case _AppointmentServiceDto():
return $default(_that.name,_that.startsAt,_that.durationMinutes,_that.priceCents,_that.priceMode,_that.variantName,_that.addonNames,_that.professionalId,_that.professionalName,_that.imagePath);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  DateTime startsAt,  int durationMinutes,  int priceCents,  String priceMode,  String? variantName,  List<String> addonNames,  String? professionalId,  String? professionalName,  String? imagePath)?  $default,) {final _that = this;
switch (_that) {
case _AppointmentServiceDto() when $default != null:
return $default(_that.name,_that.startsAt,_that.durationMinutes,_that.priceCents,_that.priceMode,_that.variantName,_that.addonNames,_that.professionalId,_that.professionalName,_that.imagePath);case _:
  return null;

}
}

}

/// @nodoc


class _AppointmentServiceDto implements AppointmentServiceDto {
  const _AppointmentServiceDto({required this.name, required this.startsAt, required this.durationMinutes, required this.priceCents, required this.priceMode, this.variantName,  List<String> addonNames = const <String>[], this.professionalId, this.professionalName, this.imagePath}): _addonNames = addonNames;
  

@override final  String name;
@override final  DateTime startsAt;
@override final  int durationMinutes;
@override final  int priceCents;
/// `fixed`, `from` or `on_evaluation`.
@override final  String priceMode;
@override final  String? variantName;
 final  List<String> _addonNames;
@override@JsonKey() List<String> get addonNames {
  if (_addonNames is EqualUnmodifiableListView) return _addonNames;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_addonNames);
}

@override final  String? professionalId;
@override final  String? professionalName;
@override final  String? imagePath;

/// Create a copy of AppointmentServiceDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AppointmentServiceDtoCopyWith<_AppointmentServiceDto> get copyWith => __$AppointmentServiceDtoCopyWithImpl<_AppointmentServiceDto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AppointmentServiceDto&&(identical(other.name, name) || other.name == name)&&(identical(other.startsAt, startsAt) || other.startsAt == startsAt)&&(identical(other.durationMinutes, durationMinutes) || other.durationMinutes == durationMinutes)&&(identical(other.priceCents, priceCents) || other.priceCents == priceCents)&&(identical(other.priceMode, priceMode) || other.priceMode == priceMode)&&(identical(other.variantName, variantName) || other.variantName == variantName)&&const DeepCollectionEquality().equals(other.addonNames, _addonNames)&&(identical(other.professionalId, professionalId) || other.professionalId == professionalId)&&(identical(other.professionalName, professionalName) || other.professionalName == professionalName)&&(identical(other.imagePath, imagePath) || other.imagePath == imagePath));
}


@override
int get hashCode {
    return Object.hash(runtimeType,name,startsAt,durationMinutes,priceCents,priceMode,variantName,const DeepCollectionEquality().hash(_addonNames),professionalId,professionalName,imagePath);
}

@override
String toString() {
    return 'AppointmentServiceDto(name: $name, startsAt: $startsAt, durationMinutes: $durationMinutes, priceCents: $priceCents, priceMode: $priceMode, variantName: $variantName, addonNames: $addonNames, professionalId: $professionalId, professionalName: $professionalName, imagePath: $imagePath)';
}


}

/// @nodoc
abstract mixin class _$AppointmentServiceDtoCopyWith<$Res> implements $AppointmentServiceDtoCopyWith<$Res> {
  factory _$AppointmentServiceDtoCopyWith(_AppointmentServiceDto value, $Res Function(_AppointmentServiceDto) _then) = __$AppointmentServiceDtoCopyWithImpl;
@override @useResult
$Res call({
 String name, DateTime startsAt, int durationMinutes, int priceCents, String priceMode, String? variantName, List<String> addonNames, String? professionalId, String? professionalName, String? imagePath
});




}
/// @nodoc
class __$AppointmentServiceDtoCopyWithImpl<$Res>
    implements _$AppointmentServiceDtoCopyWith<$Res> {
  __$AppointmentServiceDtoCopyWithImpl(this._self, this._then);

  final _AppointmentServiceDto _self;
  final $Res Function(_AppointmentServiceDto) _then;

/// Create a copy of AppointmentServiceDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? startsAt = null,Object? durationMinutes = null,Object? priceCents = null,Object? priceMode = null,Object? variantName = freezed,Object? addonNames = null,Object? professionalId = freezed,Object? professionalName = freezed,Object? imagePath = freezed,}) {
  return _then(_AppointmentServiceDto(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,startsAt: null == startsAt ? _self.startsAt : startsAt // ignore: cast_nullable_to_non_nullable
as DateTime,durationMinutes: null == durationMinutes ? _self.durationMinutes : durationMinutes // ignore: cast_nullable_to_non_nullable
as int,priceCents: null == priceCents ? _self.priceCents : priceCents // ignore: cast_nullable_to_non_nullable
as int,priceMode: null == priceMode ? _self.priceMode : priceMode // ignore: cast_nullable_to_non_nullable
as String,variantName: freezed == variantName ? _self.variantName : variantName // ignore: cast_nullable_to_non_nullable
as String?,addonNames: null == addonNames ? _self._addonNames : addonNames // ignore: cast_nullable_to_non_nullable
as List<String>,professionalId: freezed == professionalId ? _self.professionalId : professionalId // ignore: cast_nullable_to_non_nullable
as String?,professionalName: freezed == professionalName ? _self.professionalName : professionalName // ignore: cast_nullable_to_non_nullable
as String?,imagePath: freezed == imagePath ? _self.imagePath : imagePath // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$AppointmentDto {

 String get id; String get displayStatus; DateTime get startsAt; DateTime get endsAt;/// The IANA zone of the place.
 String get timezone; AppointmentPlaceDto get place; List<AppointmentServiceDto> get services; int get totalCents; DateTime get freeCancelUntil; int get cancelNoticeHours; String get reminderLead; bool get attendanceRequested; bool get lateRescheduleAvailable; String? get note; int? get rating;/// Spec 007: decided by the database (rule 17).
 bool get canReview; DateTime? get reviewDeadline; AppointmentReviewDto? get review;/// Spec 008: the salon booked it (`booked_by_establishment`).
 bool get bookedByEstablishment;
/// Create a copy of AppointmentDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppointmentDtoCopyWith<AppointmentDto> get copyWith => _$AppointmentDtoCopyWithImpl<AppointmentDto>(this as AppointmentDto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AppointmentDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AppointmentDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.displayStatus, _this.displayStatus) || other.displayStatus == _this.displayStatus)&&(identical(other.startsAt, _this.startsAt) || other.startsAt == _this.startsAt)&&(identical(other.endsAt, _this.endsAt) || other.endsAt == _this.endsAt)&&(identical(other.timezone, _this.timezone) || other.timezone == _this.timezone)&&(identical(other.place, _this.place) || other.place == _this.place)&&const DeepCollectionEquality().equals(other.services, _this.services)&&(identical(other.totalCents, _this.totalCents) || other.totalCents == _this.totalCents)&&(identical(other.freeCancelUntil, _this.freeCancelUntil) || other.freeCancelUntil == _this.freeCancelUntil)&&(identical(other.cancelNoticeHours, _this.cancelNoticeHours) || other.cancelNoticeHours == _this.cancelNoticeHours)&&(identical(other.reminderLead, _this.reminderLead) || other.reminderLead == _this.reminderLead)&&(identical(other.attendanceRequested, _this.attendanceRequested) || other.attendanceRequested == _this.attendanceRequested)&&(identical(other.lateRescheduleAvailable, _this.lateRescheduleAvailable) || other.lateRescheduleAvailable == _this.lateRescheduleAvailable)&&(identical(other.note, _this.note) || other.note == _this.note)&&(identical(other.rating, _this.rating) || other.rating == _this.rating)&&(identical(other.canReview, _this.canReview) || other.canReview == _this.canReview)&&(identical(other.reviewDeadline, _this.reviewDeadline) || other.reviewDeadline == _this.reviewDeadline)&&(identical(other.review, _this.review) || other.review == _this.review)&&(identical(other.bookedByEstablishment, _this.bookedByEstablishment) || other.bookedByEstablishment == _this.bookedByEstablishment));
}


@override
int get hashCode {
  final _this = this as AppointmentDto;
  return Object.hashAll([runtimeType,_this.id,_this.displayStatus,_this.startsAt,_this.endsAt,_this.timezone,_this.place,const DeepCollectionEquality().hash(_this.services),_this.totalCents,_this.freeCancelUntil,_this.cancelNoticeHours,_this.reminderLead,_this.attendanceRequested,_this.lateRescheduleAvailable,_this.note,_this.rating,_this.canReview,_this.reviewDeadline,_this.review,_this.bookedByEstablishment]);
}

@override
String toString() {
  final _this = this as AppointmentDto;
  return 'AppointmentDto(id: ${_this.id}, displayStatus: ${_this.displayStatus}, startsAt: ${_this.startsAt}, endsAt: ${_this.endsAt}, timezone: ${_this.timezone}, place: ${_this.place}, services: ${_this.services}, totalCents: ${_this.totalCents}, freeCancelUntil: ${_this.freeCancelUntil}, cancelNoticeHours: ${_this.cancelNoticeHours}, reminderLead: ${_this.reminderLead}, attendanceRequested: ${_this.attendanceRequested}, lateRescheduleAvailable: ${_this.lateRescheduleAvailable}, note: ${_this.note}, rating: ${_this.rating}, canReview: ${_this.canReview}, reviewDeadline: ${_this.reviewDeadline}, review: ${_this.review}, bookedByEstablishment: ${_this.bookedByEstablishment})';
}


}

/// @nodoc
abstract mixin class $AppointmentDtoCopyWith<$Res>  {
  factory $AppointmentDtoCopyWith(AppointmentDto value, $Res Function(AppointmentDto) _then) = _$AppointmentDtoCopyWithImpl;
@useResult
$Res call({
 String id, String displayStatus, DateTime startsAt, DateTime endsAt, String timezone, AppointmentPlaceDto place, List<AppointmentServiceDto> services, int totalCents, DateTime freeCancelUntil, int cancelNoticeHours, String reminderLead, bool attendanceRequested, bool lateRescheduleAvailable, String? note, int? rating, bool canReview, DateTime? reviewDeadline, AppointmentReviewDto? review, bool bookedByEstablishment
});


$AppointmentPlaceDtoCopyWith<$Res> get place;$AppointmentReviewDtoCopyWith<$Res>? get review;

}
/// @nodoc
class _$AppointmentDtoCopyWithImpl<$Res>
    implements $AppointmentDtoCopyWith<$Res> {
  _$AppointmentDtoCopyWithImpl(this._self, this._then);

  final AppointmentDto _self;
  final $Res Function(AppointmentDto) _then;

/// Create a copy of AppointmentDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? displayStatus = null,Object? startsAt = null,Object? endsAt = null,Object? timezone = null,Object? place = null,Object? services = null,Object? totalCents = null,Object? freeCancelUntil = null,Object? cancelNoticeHours = null,Object? reminderLead = null,Object? attendanceRequested = null,Object? lateRescheduleAvailable = null,Object? note = freezed,Object? rating = freezed,Object? canReview = null,Object? reviewDeadline = freezed,Object? review = freezed,Object? bookedByEstablishment = null,}) {
  return _then(AppointmentDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,displayStatus: null == displayStatus ? _self.displayStatus : displayStatus // ignore: cast_nullable_to_non_nullable
as String,startsAt: null == startsAt ? _self.startsAt : startsAt // ignore: cast_nullable_to_non_nullable
as DateTime,endsAt: null == endsAt ? _self.endsAt : endsAt // ignore: cast_nullable_to_non_nullable
as DateTime,timezone: null == timezone ? _self.timezone : timezone // ignore: cast_nullable_to_non_nullable
as String,place: null == place ? _self.place : place // ignore: cast_nullable_to_non_nullable
as AppointmentPlaceDto,services: null == services ? _self.services : services // ignore: cast_nullable_to_non_nullable
as List<AppointmentServiceDto>,totalCents: null == totalCents ? _self.totalCents : totalCents // ignore: cast_nullable_to_non_nullable
as int,freeCancelUntil: null == freeCancelUntil ? _self.freeCancelUntil : freeCancelUntil // ignore: cast_nullable_to_non_nullable
as DateTime,cancelNoticeHours: null == cancelNoticeHours ? _self.cancelNoticeHours : cancelNoticeHours // ignore: cast_nullable_to_non_nullable
as int,reminderLead: null == reminderLead ? _self.reminderLead : reminderLead // ignore: cast_nullable_to_non_nullable
as String,attendanceRequested: null == attendanceRequested ? _self.attendanceRequested : attendanceRequested // ignore: cast_nullable_to_non_nullable
as bool,lateRescheduleAvailable: null == lateRescheduleAvailable ? _self.lateRescheduleAvailable : lateRescheduleAvailable // ignore: cast_nullable_to_non_nullable
as bool,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,rating: freezed == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as int?,canReview: null == canReview ? _self.canReview : canReview // ignore: cast_nullable_to_non_nullable
as bool,reviewDeadline: freezed == reviewDeadline ? _self.reviewDeadline : reviewDeadline // ignore: cast_nullable_to_non_nullable
as DateTime?,review: freezed == review ? _self.review : review // ignore: cast_nullable_to_non_nullable
as AppointmentReviewDto?,bookedByEstablishment: null == bookedByEstablishment ? _self.bookedByEstablishment : bookedByEstablishment // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of AppointmentDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AppointmentPlaceDtoCopyWith<$Res> get place {
  
  return $AppointmentPlaceDtoCopyWith<$Res>(_self.place, (value) {
    return _then(_self.copyWith(place: value));
  });
}/// Create a copy of AppointmentDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AppointmentReviewDtoCopyWith<$Res>? get review {
    if (_self.review == null) {
    return null;
  }

  return $AppointmentReviewDtoCopyWith<$Res>(_self.review!, (value) {
    return _then(_self.copyWith(review: value));
  });
}
}


/// Adds pattern-matching-related methods to [AppointmentDto].
extension AppointmentDtoPatterns on AppointmentDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AppointmentDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AppointmentDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AppointmentDto value)  $default,){
final _that = this;
switch (_that) {
case _AppointmentDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AppointmentDto value)?  $default,){
final _that = this;
switch (_that) {
case _AppointmentDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String displayStatus,  DateTime startsAt,  DateTime endsAt,  String timezone,  AppointmentPlaceDto place,  List<AppointmentServiceDto> services,  int totalCents,  DateTime freeCancelUntil,  int cancelNoticeHours,  String reminderLead,  bool attendanceRequested,  bool lateRescheduleAvailable,  String? note,  int? rating,  bool canReview,  DateTime? reviewDeadline,  AppointmentReviewDto? review,  bool bookedByEstablishment)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AppointmentDto() when $default != null:
return $default(_that.id,_that.displayStatus,_that.startsAt,_that.endsAt,_that.timezone,_that.place,_that.services,_that.totalCents,_that.freeCancelUntil,_that.cancelNoticeHours,_that.reminderLead,_that.attendanceRequested,_that.lateRescheduleAvailable,_that.note,_that.rating,_that.canReview,_that.reviewDeadline,_that.review,_that.bookedByEstablishment);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String displayStatus,  DateTime startsAt,  DateTime endsAt,  String timezone,  AppointmentPlaceDto place,  List<AppointmentServiceDto> services,  int totalCents,  DateTime freeCancelUntil,  int cancelNoticeHours,  String reminderLead,  bool attendanceRequested,  bool lateRescheduleAvailable,  String? note,  int? rating,  bool canReview,  DateTime? reviewDeadline,  AppointmentReviewDto? review,  bool bookedByEstablishment)  $default,) {final _that = this;
switch (_that) {
case _AppointmentDto():
return $default(_that.id,_that.displayStatus,_that.startsAt,_that.endsAt,_that.timezone,_that.place,_that.services,_that.totalCents,_that.freeCancelUntil,_that.cancelNoticeHours,_that.reminderLead,_that.attendanceRequested,_that.lateRescheduleAvailable,_that.note,_that.rating,_that.canReview,_that.reviewDeadline,_that.review,_that.bookedByEstablishment);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String displayStatus,  DateTime startsAt,  DateTime endsAt,  String timezone,  AppointmentPlaceDto place,  List<AppointmentServiceDto> services,  int totalCents,  DateTime freeCancelUntil,  int cancelNoticeHours,  String reminderLead,  bool attendanceRequested,  bool lateRescheduleAvailable,  String? note,  int? rating,  bool canReview,  DateTime? reviewDeadline,  AppointmentReviewDto? review,  bool bookedByEstablishment)?  $default,) {final _that = this;
switch (_that) {
case _AppointmentDto() when $default != null:
return $default(_that.id,_that.displayStatus,_that.startsAt,_that.endsAt,_that.timezone,_that.place,_that.services,_that.totalCents,_that.freeCancelUntil,_that.cancelNoticeHours,_that.reminderLead,_that.attendanceRequested,_that.lateRescheduleAvailable,_that.note,_that.rating,_that.canReview,_that.reviewDeadline,_that.review,_that.bookedByEstablishment);case _:
  return null;

}
}

}

/// @nodoc


class _AppointmentDto implements AppointmentDto {
  const _AppointmentDto({required this.id, required this.displayStatus, required this.startsAt, required this.endsAt, required this.timezone, required this.place, required  List<AppointmentServiceDto> services, required this.totalCents, required this.freeCancelUntil, required this.cancelNoticeHours, required this.reminderLead, required this.attendanceRequested, required this.lateRescheduleAvailable, this.note, this.rating, this.canReview = false, this.reviewDeadline, this.review, this.bookedByEstablishment = false}): _services = services;
  

@override final  String id;
@override final  String displayStatus;
@override final  DateTime startsAt;
@override final  DateTime endsAt;
/// The IANA zone of the place.
@override final  String timezone;
@override final  AppointmentPlaceDto place;
 final  List<AppointmentServiceDto> _services;
@override List<AppointmentServiceDto> get services {
  if (_services is EqualUnmodifiableListView) return _services;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_services);
}

@override final  int totalCents;
@override final  DateTime freeCancelUntil;
@override final  int cancelNoticeHours;
@override final  String reminderLead;
@override final  bool attendanceRequested;
@override final  bool lateRescheduleAvailable;
@override final  String? note;
@override final  int? rating;
/// Spec 007: decided by the database (rule 17).
@override@JsonKey() final  bool canReview;
@override final  DateTime? reviewDeadline;
@override final  AppointmentReviewDto? review;
/// Spec 008: the salon booked it (`booked_by_establishment`).
@override@JsonKey() final  bool bookedByEstablishment;

/// Create a copy of AppointmentDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AppointmentDtoCopyWith<_AppointmentDto> get copyWith => __$AppointmentDtoCopyWithImpl<_AppointmentDto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AppointmentDto&&(identical(other.id, id) || other.id == id)&&(identical(other.displayStatus, displayStatus) || other.displayStatus == displayStatus)&&(identical(other.startsAt, startsAt) || other.startsAt == startsAt)&&(identical(other.endsAt, endsAt) || other.endsAt == endsAt)&&(identical(other.timezone, timezone) || other.timezone == timezone)&&(identical(other.place, place) || other.place == place)&&const DeepCollectionEquality().equals(other.services, _services)&&(identical(other.totalCents, totalCents) || other.totalCents == totalCents)&&(identical(other.freeCancelUntil, freeCancelUntil) || other.freeCancelUntil == freeCancelUntil)&&(identical(other.cancelNoticeHours, cancelNoticeHours) || other.cancelNoticeHours == cancelNoticeHours)&&(identical(other.reminderLead, reminderLead) || other.reminderLead == reminderLead)&&(identical(other.attendanceRequested, attendanceRequested) || other.attendanceRequested == attendanceRequested)&&(identical(other.lateRescheduleAvailable, lateRescheduleAvailable) || other.lateRescheduleAvailable == lateRescheduleAvailable)&&(identical(other.note, note) || other.note == note)&&(identical(other.rating, rating) || other.rating == rating)&&(identical(other.canReview, canReview) || other.canReview == canReview)&&(identical(other.reviewDeadline, reviewDeadline) || other.reviewDeadline == reviewDeadline)&&(identical(other.review, review) || other.review == review)&&(identical(other.bookedByEstablishment, bookedByEstablishment) || other.bookedByEstablishment == bookedByEstablishment));
}


@override
int get hashCode {
    return Object.hashAll([runtimeType,id,displayStatus,startsAt,endsAt,timezone,place,const DeepCollectionEquality().hash(_services),totalCents,freeCancelUntil,cancelNoticeHours,reminderLead,attendanceRequested,lateRescheduleAvailable,note,rating,canReview,reviewDeadline,review,bookedByEstablishment]);
}

@override
String toString() {
    return 'AppointmentDto(id: $id, displayStatus: $displayStatus, startsAt: $startsAt, endsAt: $endsAt, timezone: $timezone, place: $place, services: $services, totalCents: $totalCents, freeCancelUntil: $freeCancelUntil, cancelNoticeHours: $cancelNoticeHours, reminderLead: $reminderLead, attendanceRequested: $attendanceRequested, lateRescheduleAvailable: $lateRescheduleAvailable, note: $note, rating: $rating, canReview: $canReview, reviewDeadline: $reviewDeadline, review: $review, bookedByEstablishment: $bookedByEstablishment)';
}


}

/// @nodoc
abstract mixin class _$AppointmentDtoCopyWith<$Res> implements $AppointmentDtoCopyWith<$Res> {
  factory _$AppointmentDtoCopyWith(_AppointmentDto value, $Res Function(_AppointmentDto) _then) = __$AppointmentDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String displayStatus, DateTime startsAt, DateTime endsAt, String timezone, AppointmentPlaceDto place, List<AppointmentServiceDto> services, int totalCents, DateTime freeCancelUntil, int cancelNoticeHours, String reminderLead, bool attendanceRequested, bool lateRescheduleAvailable, String? note, int? rating, bool canReview, DateTime? reviewDeadline, AppointmentReviewDto? review, bool bookedByEstablishment
});


@override $AppointmentPlaceDtoCopyWith<$Res> get place;@override $AppointmentReviewDtoCopyWith<$Res>? get review;

}
/// @nodoc
class __$AppointmentDtoCopyWithImpl<$Res>
    implements _$AppointmentDtoCopyWith<$Res> {
  __$AppointmentDtoCopyWithImpl(this._self, this._then);

  final _AppointmentDto _self;
  final $Res Function(_AppointmentDto) _then;

/// Create a copy of AppointmentDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? displayStatus = null,Object? startsAt = null,Object? endsAt = null,Object? timezone = null,Object? place = null,Object? services = null,Object? totalCents = null,Object? freeCancelUntil = null,Object? cancelNoticeHours = null,Object? reminderLead = null,Object? attendanceRequested = null,Object? lateRescheduleAvailable = null,Object? note = freezed,Object? rating = freezed,Object? canReview = null,Object? reviewDeadline = freezed,Object? review = freezed,Object? bookedByEstablishment = null,}) {
  return _then(_AppointmentDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,displayStatus: null == displayStatus ? _self.displayStatus : displayStatus // ignore: cast_nullable_to_non_nullable
as String,startsAt: null == startsAt ? _self.startsAt : startsAt // ignore: cast_nullable_to_non_nullable
as DateTime,endsAt: null == endsAt ? _self.endsAt : endsAt // ignore: cast_nullable_to_non_nullable
as DateTime,timezone: null == timezone ? _self.timezone : timezone // ignore: cast_nullable_to_non_nullable
as String,place: null == place ? _self.place : place // ignore: cast_nullable_to_non_nullable
as AppointmentPlaceDto,services: null == services ? _self._services : services // ignore: cast_nullable_to_non_nullable
as List<AppointmentServiceDto>,totalCents: null == totalCents ? _self.totalCents : totalCents // ignore: cast_nullable_to_non_nullable
as int,freeCancelUntil: null == freeCancelUntil ? _self.freeCancelUntil : freeCancelUntil // ignore: cast_nullable_to_non_nullable
as DateTime,cancelNoticeHours: null == cancelNoticeHours ? _self.cancelNoticeHours : cancelNoticeHours // ignore: cast_nullable_to_non_nullable
as int,reminderLead: null == reminderLead ? _self.reminderLead : reminderLead // ignore: cast_nullable_to_non_nullable
as String,attendanceRequested: null == attendanceRequested ? _self.attendanceRequested : attendanceRequested // ignore: cast_nullable_to_non_nullable
as bool,lateRescheduleAvailable: null == lateRescheduleAvailable ? _self.lateRescheduleAvailable : lateRescheduleAvailable // ignore: cast_nullable_to_non_nullable
as bool,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,rating: freezed == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as int?,canReview: null == canReview ? _self.canReview : canReview // ignore: cast_nullable_to_non_nullable
as bool,reviewDeadline: freezed == reviewDeadline ? _self.reviewDeadline : reviewDeadline // ignore: cast_nullable_to_non_nullable
as DateTime?,review: freezed == review ? _self.review : review // ignore: cast_nullable_to_non_nullable
as AppointmentReviewDto?,bookedByEstablishment: null == bookedByEstablishment ? _self.bookedByEstablishment : bookedByEstablishment // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of AppointmentDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AppointmentPlaceDtoCopyWith<$Res> get place {
  
  return $AppointmentPlaceDtoCopyWith<$Res>(_self.place, (value) {
    return _then(_self.copyWith(place: value));
  });
}/// Create a copy of AppointmentDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AppointmentReviewDtoCopyWith<$Res>? get review {
    if (_self.review == null) {
    return null;
  }

  return $AppointmentReviewDtoCopyWith<$Res>(_self.review!, (value) {
    return _then(_self.copyWith(review: value));
  });
}
}

/// @nodoc
mixin _$AppointmentReviewDto {

 String get id;/// `published`, `replaced`, `cancelled_no_show` or `taken_down`.
 String get status; int get rating; DateTime get publishedAt; String? get takenDownReason; DateTime? get replacedByPublishedAt;
/// Create a copy of AppointmentReviewDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppointmentReviewDtoCopyWith<AppointmentReviewDto> get copyWith => _$AppointmentReviewDtoCopyWithImpl<AppointmentReviewDto>(this as AppointmentReviewDto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AppointmentReviewDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AppointmentReviewDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.rating, _this.rating) || other.rating == _this.rating)&&(identical(other.publishedAt, _this.publishedAt) || other.publishedAt == _this.publishedAt)&&(identical(other.takenDownReason, _this.takenDownReason) || other.takenDownReason == _this.takenDownReason)&&(identical(other.replacedByPublishedAt, _this.replacedByPublishedAt) || other.replacedByPublishedAt == _this.replacedByPublishedAt));
}


@override
int get hashCode {
  final _this = this as AppointmentReviewDto;
  return Object.hash(runtimeType,_this.id,_this.status,_this.rating,_this.publishedAt,_this.takenDownReason,_this.replacedByPublishedAt);
}

@override
String toString() {
  final _this = this as AppointmentReviewDto;
  return 'AppointmentReviewDto(id: ${_this.id}, status: ${_this.status}, rating: ${_this.rating}, publishedAt: ${_this.publishedAt}, takenDownReason: ${_this.takenDownReason}, replacedByPublishedAt: ${_this.replacedByPublishedAt})';
}


}

/// @nodoc
abstract mixin class $AppointmentReviewDtoCopyWith<$Res>  {
  factory $AppointmentReviewDtoCopyWith(AppointmentReviewDto value, $Res Function(AppointmentReviewDto) _then) = _$AppointmentReviewDtoCopyWithImpl;
@useResult
$Res call({
 String id, String status, int rating, DateTime publishedAt, String? takenDownReason, DateTime? replacedByPublishedAt
});




}
/// @nodoc
class _$AppointmentReviewDtoCopyWithImpl<$Res>
    implements $AppointmentReviewDtoCopyWith<$Res> {
  _$AppointmentReviewDtoCopyWithImpl(this._self, this._then);

  final AppointmentReviewDto _self;
  final $Res Function(AppointmentReviewDto) _then;

/// Create a copy of AppointmentReviewDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? status = null,Object? rating = null,Object? publishedAt = null,Object? takenDownReason = freezed,Object? replacedByPublishedAt = freezed,}) {
  return _then(AppointmentReviewDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,rating: null == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as int,publishedAt: null == publishedAt ? _self.publishedAt : publishedAt // ignore: cast_nullable_to_non_nullable
as DateTime,takenDownReason: freezed == takenDownReason ? _self.takenDownReason : takenDownReason // ignore: cast_nullable_to_non_nullable
as String?,replacedByPublishedAt: freezed == replacedByPublishedAt ? _self.replacedByPublishedAt : replacedByPublishedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [AppointmentReviewDto].
extension AppointmentReviewDtoPatterns on AppointmentReviewDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AppointmentReviewDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AppointmentReviewDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AppointmentReviewDto value)  $default,){
final _that = this;
switch (_that) {
case _AppointmentReviewDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AppointmentReviewDto value)?  $default,){
final _that = this;
switch (_that) {
case _AppointmentReviewDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String status,  int rating,  DateTime publishedAt,  String? takenDownReason,  DateTime? replacedByPublishedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AppointmentReviewDto() when $default != null:
return $default(_that.id,_that.status,_that.rating,_that.publishedAt,_that.takenDownReason,_that.replacedByPublishedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String status,  int rating,  DateTime publishedAt,  String? takenDownReason,  DateTime? replacedByPublishedAt)  $default,) {final _that = this;
switch (_that) {
case _AppointmentReviewDto():
return $default(_that.id,_that.status,_that.rating,_that.publishedAt,_that.takenDownReason,_that.replacedByPublishedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String status,  int rating,  DateTime publishedAt,  String? takenDownReason,  DateTime? replacedByPublishedAt)?  $default,) {final _that = this;
switch (_that) {
case _AppointmentReviewDto() when $default != null:
return $default(_that.id,_that.status,_that.rating,_that.publishedAt,_that.takenDownReason,_that.replacedByPublishedAt);case _:
  return null;

}
}

}

/// @nodoc


class _AppointmentReviewDto implements AppointmentReviewDto {
  const _AppointmentReviewDto({required this.id, required this.status, required this.rating, required this.publishedAt, this.takenDownReason, this.replacedByPublishedAt});
  

@override final  String id;
/// `published`, `replaced`, `cancelled_no_show` or `taken_down`.
@override final  String status;
@override final  int rating;
@override final  DateTime publishedAt;
@override final  String? takenDownReason;
@override final  DateTime? replacedByPublishedAt;

/// Create a copy of AppointmentReviewDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AppointmentReviewDtoCopyWith<_AppointmentReviewDto> get copyWith => __$AppointmentReviewDtoCopyWithImpl<_AppointmentReviewDto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AppointmentReviewDto&&(identical(other.id, id) || other.id == id)&&(identical(other.status, status) || other.status == status)&&(identical(other.rating, rating) || other.rating == rating)&&(identical(other.publishedAt, publishedAt) || other.publishedAt == publishedAt)&&(identical(other.takenDownReason, takenDownReason) || other.takenDownReason == takenDownReason)&&(identical(other.replacedByPublishedAt, replacedByPublishedAt) || other.replacedByPublishedAt == replacedByPublishedAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,status,rating,publishedAt,takenDownReason,replacedByPublishedAt);
}

@override
String toString() {
    return 'AppointmentReviewDto(id: $id, status: $status, rating: $rating, publishedAt: $publishedAt, takenDownReason: $takenDownReason, replacedByPublishedAt: $replacedByPublishedAt)';
}


}

/// @nodoc
abstract mixin class _$AppointmentReviewDtoCopyWith<$Res> implements $AppointmentReviewDtoCopyWith<$Res> {
  factory _$AppointmentReviewDtoCopyWith(_AppointmentReviewDto value, $Res Function(_AppointmentReviewDto) _then) = __$AppointmentReviewDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String status, int rating, DateTime publishedAt, String? takenDownReason, DateTime? replacedByPublishedAt
});




}
/// @nodoc
class __$AppointmentReviewDtoCopyWithImpl<$Res>
    implements _$AppointmentReviewDtoCopyWith<$Res> {
  __$AppointmentReviewDtoCopyWithImpl(this._self, this._then);

  final _AppointmentReviewDto _self;
  final $Res Function(_AppointmentReviewDto) _then;

/// Create a copy of AppointmentReviewDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? status = null,Object? rating = null,Object? publishedAt = null,Object? takenDownReason = freezed,Object? replacedByPublishedAt = freezed,}) {
  return _then(_AppointmentReviewDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,rating: null == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as int,publishedAt: null == publishedAt ? _self.publishedAt : publishedAt // ignore: cast_nullable_to_non_nullable
as DateTime,takenDownReason: freezed == takenDownReason ? _self.takenDownReason : takenDownReason // ignore: cast_nullable_to_non_nullable
as String?,replacedByPublishedAt: freezed == replacedByPublishedAt ? _self.replacedByPublishedAt : replacedByPublishedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

/// @nodoc
mixin _$WaitlistItemDto {

 String get id; String get placeName; String get serviceName;/// The day of the calendar of the place, as midnight UTC of that date.
 DateTime get localDate;/// `morning`, `afternoon` or `evening`.
 List<String> get periods;/// The IANA zone of the place.
 String get timezone; String? get professionalName;
/// Create a copy of WaitlistItemDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WaitlistItemDtoCopyWith<WaitlistItemDto> get copyWith => _$WaitlistItemDtoCopyWithImpl<WaitlistItemDto>(this as WaitlistItemDto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as WaitlistItemDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WaitlistItemDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.placeName, _this.placeName) || other.placeName == _this.placeName)&&(identical(other.serviceName, _this.serviceName) || other.serviceName == _this.serviceName)&&(identical(other.localDate, _this.localDate) || other.localDate == _this.localDate)&&const DeepCollectionEquality().equals(other.periods, _this.periods)&&(identical(other.timezone, _this.timezone) || other.timezone == _this.timezone)&&(identical(other.professionalName, _this.professionalName) || other.professionalName == _this.professionalName));
}


@override
int get hashCode {
  final _this = this as WaitlistItemDto;
  return Object.hash(runtimeType,_this.id,_this.placeName,_this.serviceName,_this.localDate,const DeepCollectionEquality().hash(_this.periods),_this.timezone,_this.professionalName);
}

@override
String toString() {
  final _this = this as WaitlistItemDto;
  return 'WaitlistItemDto(id: ${_this.id}, placeName: ${_this.placeName}, serviceName: ${_this.serviceName}, localDate: ${_this.localDate}, periods: ${_this.periods}, timezone: ${_this.timezone}, professionalName: ${_this.professionalName})';
}


}

/// @nodoc
abstract mixin class $WaitlistItemDtoCopyWith<$Res>  {
  factory $WaitlistItemDtoCopyWith(WaitlistItemDto value, $Res Function(WaitlistItemDto) _then) = _$WaitlistItemDtoCopyWithImpl;
@useResult
$Res call({
 String id, String placeName, String serviceName, DateTime localDate, List<String> periods, String timezone, String? professionalName
});




}
/// @nodoc
class _$WaitlistItemDtoCopyWithImpl<$Res>
    implements $WaitlistItemDtoCopyWith<$Res> {
  _$WaitlistItemDtoCopyWithImpl(this._self, this._then);

  final WaitlistItemDto _self;
  final $Res Function(WaitlistItemDto) _then;

/// Create a copy of WaitlistItemDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? placeName = null,Object? serviceName = null,Object? localDate = null,Object? periods = null,Object? timezone = null,Object? professionalName = freezed,}) {
  return _then(WaitlistItemDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,placeName: null == placeName ? _self.placeName : placeName // ignore: cast_nullable_to_non_nullable
as String,serviceName: null == serviceName ? _self.serviceName : serviceName // ignore: cast_nullable_to_non_nullable
as String,localDate: null == localDate ? _self.localDate : localDate // ignore: cast_nullable_to_non_nullable
as DateTime,periods: null == periods ? _self.periods : periods // ignore: cast_nullable_to_non_nullable
as List<String>,timezone: null == timezone ? _self.timezone : timezone // ignore: cast_nullable_to_non_nullable
as String,professionalName: freezed == professionalName ? _self.professionalName : professionalName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [WaitlistItemDto].
extension WaitlistItemDtoPatterns on WaitlistItemDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WaitlistItemDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WaitlistItemDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WaitlistItemDto value)  $default,){
final _that = this;
switch (_that) {
case _WaitlistItemDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WaitlistItemDto value)?  $default,){
final _that = this;
switch (_that) {
case _WaitlistItemDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String placeName,  String serviceName,  DateTime localDate,  List<String> periods,  String timezone,  String? professionalName)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WaitlistItemDto() when $default != null:
return $default(_that.id,_that.placeName,_that.serviceName,_that.localDate,_that.periods,_that.timezone,_that.professionalName);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String placeName,  String serviceName,  DateTime localDate,  List<String> periods,  String timezone,  String? professionalName)  $default,) {final _that = this;
switch (_that) {
case _WaitlistItemDto():
return $default(_that.id,_that.placeName,_that.serviceName,_that.localDate,_that.periods,_that.timezone,_that.professionalName);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String placeName,  String serviceName,  DateTime localDate,  List<String> periods,  String timezone,  String? professionalName)?  $default,) {final _that = this;
switch (_that) {
case _WaitlistItemDto() when $default != null:
return $default(_that.id,_that.placeName,_that.serviceName,_that.localDate,_that.periods,_that.timezone,_that.professionalName);case _:
  return null;

}
}

}

/// @nodoc


class _WaitlistItemDto implements WaitlistItemDto {
  const _WaitlistItemDto({required this.id, required this.placeName, required this.serviceName, required this.localDate, required  List<String> periods, required this.timezone, this.professionalName}): _periods = periods;
  

@override final  String id;
@override final  String placeName;
@override final  String serviceName;
/// The day of the calendar of the place, as midnight UTC of that date.
@override final  DateTime localDate;
/// `morning`, `afternoon` or `evening`.
 final  List<String> _periods;
/// `morning`, `afternoon` or `evening`.
@override List<String> get periods {
  if (_periods is EqualUnmodifiableListView) return _periods;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_periods);
}

/// The IANA zone of the place.
@override final  String timezone;
@override final  String? professionalName;

/// Create a copy of WaitlistItemDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WaitlistItemDtoCopyWith<_WaitlistItemDto> get copyWith => __$WaitlistItemDtoCopyWithImpl<_WaitlistItemDto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WaitlistItemDto&&(identical(other.id, id) || other.id == id)&&(identical(other.placeName, placeName) || other.placeName == placeName)&&(identical(other.serviceName, serviceName) || other.serviceName == serviceName)&&(identical(other.localDate, localDate) || other.localDate == localDate)&&const DeepCollectionEquality().equals(other.periods, _periods)&&(identical(other.timezone, timezone) || other.timezone == timezone)&&(identical(other.professionalName, professionalName) || other.professionalName == professionalName));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,placeName,serviceName,localDate,const DeepCollectionEquality().hash(_periods),timezone,professionalName);
}

@override
String toString() {
    return 'WaitlistItemDto(id: $id, placeName: $placeName, serviceName: $serviceName, localDate: $localDate, periods: $periods, timezone: $timezone, professionalName: $professionalName)';
}


}

/// @nodoc
abstract mixin class _$WaitlistItemDtoCopyWith<$Res> implements $WaitlistItemDtoCopyWith<$Res> {
  factory _$WaitlistItemDtoCopyWith(_WaitlistItemDto value, $Res Function(_WaitlistItemDto) _then) = __$WaitlistItemDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String placeName, String serviceName, DateTime localDate, List<String> periods, String timezone, String? professionalName
});




}
/// @nodoc
class __$WaitlistItemDtoCopyWithImpl<$Res>
    implements _$WaitlistItemDtoCopyWith<$Res> {
  __$WaitlistItemDtoCopyWithImpl(this._self, this._then);

  final _WaitlistItemDto _self;
  final $Res Function(_WaitlistItemDto) _then;

/// Create a copy of WaitlistItemDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? placeName = null,Object? serviceName = null,Object? localDate = null,Object? periods = null,Object? timezone = null,Object? professionalName = freezed,}) {
  return _then(_WaitlistItemDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,placeName: null == placeName ? _self.placeName : placeName // ignore: cast_nullable_to_non_nullable
as String,serviceName: null == serviceName ? _self.serviceName : serviceName // ignore: cast_nullable_to_non_nullable
as String,localDate: null == localDate ? _self.localDate : localDate // ignore: cast_nullable_to_non_nullable
as DateTime,periods: null == periods ? _self._periods : periods // ignore: cast_nullable_to_non_nullable
as List<String>,timezone: null == timezone ? _self.timezone : timezone // ignore: cast_nullable_to_non_nullable
as String,professionalName: freezed == professionalName ? _self.professionalName : professionalName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$MyAppointmentsDto {

 List<AppointmentDto> get appointments; List<WaitlistItemDto> get waitlist;
/// Create a copy of MyAppointmentsDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MyAppointmentsDtoCopyWith<MyAppointmentsDto> get copyWith => _$MyAppointmentsDtoCopyWithImpl<MyAppointmentsDto>(this as MyAppointmentsDto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as MyAppointmentsDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MyAppointmentsDto&&const DeepCollectionEquality().equals(other.appointments, _this.appointments)&&const DeepCollectionEquality().equals(other.waitlist, _this.waitlist));
}


@override
int get hashCode {
  final _this = this as MyAppointmentsDto;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.appointments),const DeepCollectionEquality().hash(_this.waitlist));
}

@override
String toString() {
  final _this = this as MyAppointmentsDto;
  return 'MyAppointmentsDto(appointments: ${_this.appointments}, waitlist: ${_this.waitlist})';
}


}

/// @nodoc
abstract mixin class $MyAppointmentsDtoCopyWith<$Res>  {
  factory $MyAppointmentsDtoCopyWith(MyAppointmentsDto value, $Res Function(MyAppointmentsDto) _then) = _$MyAppointmentsDtoCopyWithImpl;
@useResult
$Res call({
 List<AppointmentDto> appointments, List<WaitlistItemDto> waitlist
});




}
/// @nodoc
class _$MyAppointmentsDtoCopyWithImpl<$Res>
    implements $MyAppointmentsDtoCopyWith<$Res> {
  _$MyAppointmentsDtoCopyWithImpl(this._self, this._then);

  final MyAppointmentsDto _self;
  final $Res Function(MyAppointmentsDto) _then;

/// Create a copy of MyAppointmentsDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? appointments = null,Object? waitlist = null,}) {
  return _then(MyAppointmentsDto(
appointments: null == appointments ? _self.appointments : appointments // ignore: cast_nullable_to_non_nullable
as List<AppointmentDto>,waitlist: null == waitlist ? _self.waitlist : waitlist // ignore: cast_nullable_to_non_nullable
as List<WaitlistItemDto>,
  ));
}

}


/// Adds pattern-matching-related methods to [MyAppointmentsDto].
extension MyAppointmentsDtoPatterns on MyAppointmentsDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MyAppointmentsDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MyAppointmentsDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MyAppointmentsDto value)  $default,){
final _that = this;
switch (_that) {
case _MyAppointmentsDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MyAppointmentsDto value)?  $default,){
final _that = this;
switch (_that) {
case _MyAppointmentsDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<AppointmentDto> appointments,  List<WaitlistItemDto> waitlist)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MyAppointmentsDto() when $default != null:
return $default(_that.appointments,_that.waitlist);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<AppointmentDto> appointments,  List<WaitlistItemDto> waitlist)  $default,) {final _that = this;
switch (_that) {
case _MyAppointmentsDto():
return $default(_that.appointments,_that.waitlist);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<AppointmentDto> appointments,  List<WaitlistItemDto> waitlist)?  $default,) {final _that = this;
switch (_that) {
case _MyAppointmentsDto() when $default != null:
return $default(_that.appointments,_that.waitlist);case _:
  return null;

}
}

}

/// @nodoc


class _MyAppointmentsDto implements MyAppointmentsDto {
  const _MyAppointmentsDto({required  List<AppointmentDto> appointments,  List<WaitlistItemDto> waitlist = const <WaitlistItemDto>[]}): _appointments = appointments,_waitlist = waitlist;
  

 final  List<AppointmentDto> _appointments;
@override List<AppointmentDto> get appointments {
  if (_appointments is EqualUnmodifiableListView) return _appointments;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_appointments);
}

 final  List<WaitlistItemDto> _waitlist;
@override@JsonKey() List<WaitlistItemDto> get waitlist {
  if (_waitlist is EqualUnmodifiableListView) return _waitlist;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_waitlist);
}


/// Create a copy of MyAppointmentsDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MyAppointmentsDtoCopyWith<_MyAppointmentsDto> get copyWith => __$MyAppointmentsDtoCopyWithImpl<_MyAppointmentsDto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MyAppointmentsDto&&const DeepCollectionEquality().equals(other.appointments, _appointments)&&const DeepCollectionEquality().equals(other.waitlist, _waitlist));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_appointments),const DeepCollectionEquality().hash(_waitlist));
}

@override
String toString() {
    return 'MyAppointmentsDto(appointments: $appointments, waitlist: $waitlist)';
}


}

/// @nodoc
abstract mixin class _$MyAppointmentsDtoCopyWith<$Res> implements $MyAppointmentsDtoCopyWith<$Res> {
  factory _$MyAppointmentsDtoCopyWith(_MyAppointmentsDto value, $Res Function(_MyAppointmentsDto) _then) = __$MyAppointmentsDtoCopyWithImpl;
@override @useResult
$Res call({
 List<AppointmentDto> appointments, List<WaitlistItemDto> waitlist
});




}
/// @nodoc
class __$MyAppointmentsDtoCopyWithImpl<$Res>
    implements _$MyAppointmentsDtoCopyWith<$Res> {
  __$MyAppointmentsDtoCopyWithImpl(this._self, this._then);

  final _MyAppointmentsDto _self;
  final $Res Function(_MyAppointmentsDto) _then;

/// Create a copy of MyAppointmentsDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? appointments = null,Object? waitlist = null,}) {
  return _then(_MyAppointmentsDto(
appointments: null == appointments ? _self._appointments : appointments // ignore: cast_nullable_to_non_nullable
as List<AppointmentDto>,waitlist: null == waitlist ? _self._waitlist : waitlist // ignore: cast_nullable_to_non_nullable
as List<WaitlistItemDto>,
  ));
}


}

// dart format on
