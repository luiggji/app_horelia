// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'appointment.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AppointmentPlace {

 String get id; String get slug; String get name;/// The two letters shown while the place has no logo: "BF".
 String get initials;/// The color the place chose, as 0xAARRGGBB. It only goes on details,
/// such as the ring of the logo (DS-02).
 int get accentColor;/// Street, number and neighborhood, in one line.
 String get addressLine;/// Where the logo of the place is: an asset path or a URL.
 String? get logoRef;/// The WhatsApp of the place, digits only with the country code; null
/// hides the link.
 String? get whatsapp;
/// Create a copy of AppointmentPlace
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppointmentPlaceCopyWith<AppointmentPlace> get copyWith => _$AppointmentPlaceCopyWithImpl<AppointmentPlace>(this as AppointmentPlace, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AppointmentPlace;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AppointmentPlace&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.slug, _this.slug) || other.slug == _this.slug)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.initials, _this.initials) || other.initials == _this.initials)&&(identical(other.accentColor, _this.accentColor) || other.accentColor == _this.accentColor)&&(identical(other.addressLine, _this.addressLine) || other.addressLine == _this.addressLine)&&(identical(other.logoRef, _this.logoRef) || other.logoRef == _this.logoRef)&&(identical(other.whatsapp, _this.whatsapp) || other.whatsapp == _this.whatsapp));
}


@override
int get hashCode {
  final _this = this as AppointmentPlace;
  return Object.hash(runtimeType,_this.id,_this.slug,_this.name,_this.initials,_this.accentColor,_this.addressLine,_this.logoRef,_this.whatsapp);
}

@override
String toString() {
  final _this = this as AppointmentPlace;
  return 'AppointmentPlace(id: ${_this.id}, slug: ${_this.slug}, name: ${_this.name}, initials: ${_this.initials}, accentColor: ${_this.accentColor}, addressLine: ${_this.addressLine}, logoRef: ${_this.logoRef}, whatsapp: ${_this.whatsapp})';
}


}

/// @nodoc
abstract mixin class $AppointmentPlaceCopyWith<$Res>  {
  factory $AppointmentPlaceCopyWith(AppointmentPlace value, $Res Function(AppointmentPlace) _then) = _$AppointmentPlaceCopyWithImpl;
@useResult
$Res call({
 String id, String slug, String name, String initials, int accentColor, String addressLine, String? logoRef, String? whatsapp
});




}
/// @nodoc
class _$AppointmentPlaceCopyWithImpl<$Res>
    implements $AppointmentPlaceCopyWith<$Res> {
  _$AppointmentPlaceCopyWithImpl(this._self, this._then);

  final AppointmentPlace _self;
  final $Res Function(AppointmentPlace) _then;

/// Create a copy of AppointmentPlace
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? slug = null,Object? name = null,Object? initials = null,Object? accentColor = null,Object? addressLine = null,Object? logoRef = freezed,Object? whatsapp = freezed,}) {
  return _then(AppointmentPlace(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,initials: null == initials ? _self.initials : initials // ignore: cast_nullable_to_non_nullable
as String,accentColor: null == accentColor ? _self.accentColor : accentColor // ignore: cast_nullable_to_non_nullable
as int,addressLine: null == addressLine ? _self.addressLine : addressLine // ignore: cast_nullable_to_non_nullable
as String,logoRef: freezed == logoRef ? _self.logoRef : logoRef // ignore: cast_nullable_to_non_nullable
as String?,whatsapp: freezed == whatsapp ? _self.whatsapp : whatsapp // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [AppointmentPlace].
extension AppointmentPlacePatterns on AppointmentPlace {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AppointmentPlace value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AppointmentPlace() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AppointmentPlace value)  $default,){
final _that = this;
switch (_that) {
case _AppointmentPlace():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AppointmentPlace value)?  $default,){
final _that = this;
switch (_that) {
case _AppointmentPlace() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String slug,  String name,  String initials,  int accentColor,  String addressLine,  String? logoRef,  String? whatsapp)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AppointmentPlace() when $default != null:
return $default(_that.id,_that.slug,_that.name,_that.initials,_that.accentColor,_that.addressLine,_that.logoRef,_that.whatsapp);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String slug,  String name,  String initials,  int accentColor,  String addressLine,  String? logoRef,  String? whatsapp)  $default,) {final _that = this;
switch (_that) {
case _AppointmentPlace():
return $default(_that.id,_that.slug,_that.name,_that.initials,_that.accentColor,_that.addressLine,_that.logoRef,_that.whatsapp);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String slug,  String name,  String initials,  int accentColor,  String addressLine,  String? logoRef,  String? whatsapp)?  $default,) {final _that = this;
switch (_that) {
case _AppointmentPlace() when $default != null:
return $default(_that.id,_that.slug,_that.name,_that.initials,_that.accentColor,_that.addressLine,_that.logoRef,_that.whatsapp);case _:
  return null;

}
}

}

/// @nodoc


class _AppointmentPlace implements AppointmentPlace {
  const _AppointmentPlace({required this.id, required this.slug, required this.name, required this.initials, required this.accentColor, required this.addressLine, this.logoRef, this.whatsapp});
  

@override final  String id;
@override final  String slug;
@override final  String name;
/// The two letters shown while the place has no logo: "BF".
@override final  String initials;
/// The color the place chose, as 0xAARRGGBB. It only goes on details,
/// such as the ring of the logo (DS-02).
@override final  int accentColor;
/// Street, number and neighborhood, in one line.
@override final  String addressLine;
/// Where the logo of the place is: an asset path or a URL.
@override final  String? logoRef;
/// The WhatsApp of the place, digits only with the country code; null
/// hides the link.
@override final  String? whatsapp;

/// Create a copy of AppointmentPlace
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AppointmentPlaceCopyWith<_AppointmentPlace> get copyWith => __$AppointmentPlaceCopyWithImpl<_AppointmentPlace>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AppointmentPlace&&(identical(other.id, id) || other.id == id)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.name, name) || other.name == name)&&(identical(other.initials, initials) || other.initials == initials)&&(identical(other.accentColor, accentColor) || other.accentColor == accentColor)&&(identical(other.addressLine, addressLine) || other.addressLine == addressLine)&&(identical(other.logoRef, logoRef) || other.logoRef == logoRef)&&(identical(other.whatsapp, whatsapp) || other.whatsapp == whatsapp));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,slug,name,initials,accentColor,addressLine,logoRef,whatsapp);
}

@override
String toString() {
    return 'AppointmentPlace(id: $id, slug: $slug, name: $name, initials: $initials, accentColor: $accentColor, addressLine: $addressLine, logoRef: $logoRef, whatsapp: $whatsapp)';
}


}

/// @nodoc
abstract mixin class _$AppointmentPlaceCopyWith<$Res> implements $AppointmentPlaceCopyWith<$Res> {
  factory _$AppointmentPlaceCopyWith(_AppointmentPlace value, $Res Function(_AppointmentPlace) _then) = __$AppointmentPlaceCopyWithImpl;
@override @useResult
$Res call({
 String id, String slug, String name, String initials, int accentColor, String addressLine, String? logoRef, String? whatsapp
});




}
/// @nodoc
class __$AppointmentPlaceCopyWithImpl<$Res>
    implements _$AppointmentPlaceCopyWith<$Res> {
  __$AppointmentPlaceCopyWithImpl(this._self, this._then);

  final _AppointmentPlace _self;
  final $Res Function(_AppointmentPlace) _then;

/// Create a copy of AppointmentPlace
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? slug = null,Object? name = null,Object? initials = null,Object? accentColor = null,Object? addressLine = null,Object? logoRef = freezed,Object? whatsapp = freezed,}) {
  return _then(_AppointmentPlace(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,initials: null == initials ? _self.initials : initials // ignore: cast_nullable_to_non_nullable
as String,accentColor: null == accentColor ? _self.accentColor : accentColor // ignore: cast_nullable_to_non_nullable
as int,addressLine: null == addressLine ? _self.addressLine : addressLine // ignore: cast_nullable_to_non_nullable
as String,logoRef: freezed == logoRef ? _self.logoRef : logoRef // ignore: cast_nullable_to_non_nullable
as String?,whatsapp: freezed == whatsapp ? _self.whatsapp : whatsapp // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$AppointmentService {

 String get name;/// When this service starts, in the time zone of the place.
 ZonedDateTime get start; int get durationMinutes; Money get price;/// Who attends; null when the client had no preference.
 String? get professionalName;/// Whose agenda this service takes: the professional she chose or, with
/// no preference, the one the place assigned. Null when nobody is known.
 String? get professionalId;/// Where the photo of the service is: a URL; null when it has none.
 String? get imageRef;/// How the price is set: one price, "a partir de" or "sob avaliação"
/// (spec 005, frozen when she booked).
 PriceMode get priceMode;/// The add-ons she chose, in order.
 List<String> get addOnNames;
/// Create a copy of AppointmentService
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppointmentServiceCopyWith<AppointmentService> get copyWith => _$AppointmentServiceCopyWithImpl<AppointmentService>(this as AppointmentService, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AppointmentService;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AppointmentService&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.start, _this.start) || other.start == _this.start)&&(identical(other.durationMinutes, _this.durationMinutes) || other.durationMinutes == _this.durationMinutes)&&(identical(other.price, _this.price) || other.price == _this.price)&&(identical(other.professionalName, _this.professionalName) || other.professionalName == _this.professionalName)&&(identical(other.professionalId, _this.professionalId) || other.professionalId == _this.professionalId)&&(identical(other.imageRef, _this.imageRef) || other.imageRef == _this.imageRef)&&(identical(other.priceMode, _this.priceMode) || other.priceMode == _this.priceMode)&&const DeepCollectionEquality().equals(other.addOnNames, _this.addOnNames));
}


@override
int get hashCode {
  final _this = this as AppointmentService;
  return Object.hash(runtimeType,_this.name,_this.start,_this.durationMinutes,_this.price,_this.professionalName,_this.professionalId,_this.imageRef,_this.priceMode,const DeepCollectionEquality().hash(_this.addOnNames));
}

@override
String toString() {
  final _this = this as AppointmentService;
  return 'AppointmentService(name: ${_this.name}, start: ${_this.start}, durationMinutes: ${_this.durationMinutes}, price: ${_this.price}, professionalName: ${_this.professionalName}, professionalId: ${_this.professionalId}, imageRef: ${_this.imageRef}, priceMode: ${_this.priceMode}, addOnNames: ${_this.addOnNames})';
}


}

/// @nodoc
abstract mixin class $AppointmentServiceCopyWith<$Res>  {
  factory $AppointmentServiceCopyWith(AppointmentService value, $Res Function(AppointmentService) _then) = _$AppointmentServiceCopyWithImpl;
@useResult
$Res call({
 String name, ZonedDateTime start, int durationMinutes, Money price, String? professionalName, String? professionalId, String? imageRef, PriceMode priceMode, List<String> addOnNames
});




}
/// @nodoc
class _$AppointmentServiceCopyWithImpl<$Res>
    implements $AppointmentServiceCopyWith<$Res> {
  _$AppointmentServiceCopyWithImpl(this._self, this._then);

  final AppointmentService _self;
  final $Res Function(AppointmentService) _then;

/// Create a copy of AppointmentService
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? start = null,Object? durationMinutes = null,Object? price = null,Object? professionalName = freezed,Object? professionalId = freezed,Object? imageRef = freezed,Object? priceMode = null,Object? addOnNames = null,}) {
  return _then(AppointmentService(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,start: null == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as ZonedDateTime,durationMinutes: null == durationMinutes ? _self.durationMinutes : durationMinutes // ignore: cast_nullable_to_non_nullable
as int,price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as Money,professionalName: freezed == professionalName ? _self.professionalName : professionalName // ignore: cast_nullable_to_non_nullable
as String?,professionalId: freezed == professionalId ? _self.professionalId : professionalId // ignore: cast_nullable_to_non_nullable
as String?,imageRef: freezed == imageRef ? _self.imageRef : imageRef // ignore: cast_nullable_to_non_nullable
as String?,priceMode: null == priceMode ? _self.priceMode : priceMode // ignore: cast_nullable_to_non_nullable
as PriceMode,addOnNames: null == addOnNames ? _self.addOnNames : addOnNames // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [AppointmentService].
extension AppointmentServicePatterns on AppointmentService {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AppointmentService value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AppointmentService() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AppointmentService value)  $default,){
final _that = this;
switch (_that) {
case _AppointmentService():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AppointmentService value)?  $default,){
final _that = this;
switch (_that) {
case _AppointmentService() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  ZonedDateTime start,  int durationMinutes,  Money price,  String? professionalName,  String? professionalId,  String? imageRef,  PriceMode priceMode,  List<String> addOnNames)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AppointmentService() when $default != null:
return $default(_that.name,_that.start,_that.durationMinutes,_that.price,_that.professionalName,_that.professionalId,_that.imageRef,_that.priceMode,_that.addOnNames);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  ZonedDateTime start,  int durationMinutes,  Money price,  String? professionalName,  String? professionalId,  String? imageRef,  PriceMode priceMode,  List<String> addOnNames)  $default,) {final _that = this;
switch (_that) {
case _AppointmentService():
return $default(_that.name,_that.start,_that.durationMinutes,_that.price,_that.professionalName,_that.professionalId,_that.imageRef,_that.priceMode,_that.addOnNames);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  ZonedDateTime start,  int durationMinutes,  Money price,  String? professionalName,  String? professionalId,  String? imageRef,  PriceMode priceMode,  List<String> addOnNames)?  $default,) {final _that = this;
switch (_that) {
case _AppointmentService() when $default != null:
return $default(_that.name,_that.start,_that.durationMinutes,_that.price,_that.professionalName,_that.professionalId,_that.imageRef,_that.priceMode,_that.addOnNames);case _:
  return null;

}
}

}

/// @nodoc


class _AppointmentService implements AppointmentService {
  const _AppointmentService({required this.name, required this.start, required this.durationMinutes, required this.price, this.professionalName, this.professionalId, this.imageRef, this.priceMode = PriceMode.fixed,  List<String> addOnNames = const <String>[]}): _addOnNames = addOnNames;
  

@override final  String name;
/// When this service starts, in the time zone of the place.
@override final  ZonedDateTime start;
@override final  int durationMinutes;
@override final  Money price;
/// Who attends; null when the client had no preference.
@override final  String? professionalName;
/// Whose agenda this service takes: the professional she chose or, with
/// no preference, the one the place assigned. Null when nobody is known.
@override final  String? professionalId;
/// Where the photo of the service is: a URL; null when it has none.
@override final  String? imageRef;
/// How the price is set: one price, "a partir de" or "sob avaliação"
/// (spec 005, frozen when she booked).
@override@JsonKey() final  PriceMode priceMode;
/// The add-ons she chose, in order.
 final  List<String> _addOnNames;
/// The add-ons she chose, in order.
@override@JsonKey() List<String> get addOnNames {
  if (_addOnNames is EqualUnmodifiableListView) return _addOnNames;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_addOnNames);
}


/// Create a copy of AppointmentService
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AppointmentServiceCopyWith<_AppointmentService> get copyWith => __$AppointmentServiceCopyWithImpl<_AppointmentService>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AppointmentService&&(identical(other.name, name) || other.name == name)&&(identical(other.start, start) || other.start == start)&&(identical(other.durationMinutes, durationMinutes) || other.durationMinutes == durationMinutes)&&(identical(other.price, price) || other.price == price)&&(identical(other.professionalName, professionalName) || other.professionalName == professionalName)&&(identical(other.professionalId, professionalId) || other.professionalId == professionalId)&&(identical(other.imageRef, imageRef) || other.imageRef == imageRef)&&(identical(other.priceMode, priceMode) || other.priceMode == priceMode)&&const DeepCollectionEquality().equals(other.addOnNames, _addOnNames));
}


@override
int get hashCode {
    return Object.hash(runtimeType,name,start,durationMinutes,price,professionalName,professionalId,imageRef,priceMode,const DeepCollectionEquality().hash(_addOnNames));
}

@override
String toString() {
    return 'AppointmentService(name: $name, start: $start, durationMinutes: $durationMinutes, price: $price, professionalName: $professionalName, professionalId: $professionalId, imageRef: $imageRef, priceMode: $priceMode, addOnNames: $addOnNames)';
}


}

/// @nodoc
abstract mixin class _$AppointmentServiceCopyWith<$Res> implements $AppointmentServiceCopyWith<$Res> {
  factory _$AppointmentServiceCopyWith(_AppointmentService value, $Res Function(_AppointmentService) _then) = __$AppointmentServiceCopyWithImpl;
@override @useResult
$Res call({
 String name, ZonedDateTime start, int durationMinutes, Money price, String? professionalName, String? professionalId, String? imageRef, PriceMode priceMode, List<String> addOnNames
});




}
/// @nodoc
class __$AppointmentServiceCopyWithImpl<$Res>
    implements _$AppointmentServiceCopyWith<$Res> {
  __$AppointmentServiceCopyWithImpl(this._self, this._then);

  final _AppointmentService _self;
  final $Res Function(_AppointmentService) _then;

/// Create a copy of AppointmentService
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? start = null,Object? durationMinutes = null,Object? price = null,Object? professionalName = freezed,Object? professionalId = freezed,Object? imageRef = freezed,Object? priceMode = null,Object? addOnNames = null,}) {
  return _then(_AppointmentService(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,start: null == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as ZonedDateTime,durationMinutes: null == durationMinutes ? _self.durationMinutes : durationMinutes // ignore: cast_nullable_to_non_nullable
as int,price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as Money,professionalName: freezed == professionalName ? _self.professionalName : professionalName // ignore: cast_nullable_to_non_nullable
as String?,professionalId: freezed == professionalId ? _self.professionalId : professionalId // ignore: cast_nullable_to_non_nullable
as String?,imageRef: freezed == imageRef ? _self.imageRef : imageRef // ignore: cast_nullable_to_non_nullable
as String?,priceMode: null == priceMode ? _self.priceMode : priceMode // ignore: cast_nullable_to_non_nullable
as PriceMode,addOnNames: null == addOnNames ? _self._addOnNames : addOnNames // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}

/// @nodoc
mixin _$Appointment {

 String get id; AppointmentPlace get place;/// The services, in the order they happen.
 List<AppointmentService> get services;/// When it starts and ends, in the time zone of the place.
 ZonedDateTime get start; ZonedDateTime get end; AppointmentStatus get status;/// Until when she can cancel or reschedule with the notice the place
/// asks for.
 ZonedDateTime get freeCancelUntil;/// The notice the place asks for, in hours.
 int get cancelNoticeHours;/// What she pays at the place.
 Money get total;/// How long before the start she is reminded: the same choice as in the
/// notification preferences (CLI-62).
 ReminderLead get reminder;/// The place asked her to say whether she is coming.
 bool get attendanceRequested;/// The rating of her review on the profile of the place, from 1 to 5;
/// null while there is none published (spec 007).
 int? get rating;/// Whether she can review the visit now: done, within the 30 days and
/// with no review. Decided by the back end (rule 17).
 bool get canReview;/// Until when the visit can be reviewed, in the time zone of the place.
 ZonedDateTime? get reviewDeadline;/// Her review of the visit, in whatever situation; null when none.
 MyReviewSummary? get review;/// Whether she can still move it once after the notice is over. The
/// back end turns it off when she does (decision of 23/11/2026: once
/// per appointment).
 bool get lateRescheduleAvailable;/// Whether the place still takes bookings. A place that was suspended or
/// closed keeps her appointment, but it cannot be moved (spec 005,
/// research R20).
 bool get placeAcceptsBookings;/// What she wrote to the place when she booked.
 String? get note;/// The salon booked it for her (spec 008, FR-025): the discreet tag
/// "Marcado pelo salão". It behaves as any other appointment.
 bool get bookedByEstablishment;
/// Create a copy of Appointment
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppointmentCopyWith<Appointment> get copyWith => _$AppointmentCopyWithImpl<Appointment>(this as Appointment, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Appointment;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Appointment&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.place, _this.place) || other.place == _this.place)&&const DeepCollectionEquality().equals(other.services, _this.services)&&(identical(other.start, _this.start) || other.start == _this.start)&&(identical(other.end, _this.end) || other.end == _this.end)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.freeCancelUntil, _this.freeCancelUntil) || other.freeCancelUntil == _this.freeCancelUntil)&&(identical(other.cancelNoticeHours, _this.cancelNoticeHours) || other.cancelNoticeHours == _this.cancelNoticeHours)&&(identical(other.total, _this.total) || other.total == _this.total)&&(identical(other.reminder, _this.reminder) || other.reminder == _this.reminder)&&(identical(other.attendanceRequested, _this.attendanceRequested) || other.attendanceRequested == _this.attendanceRequested)&&(identical(other.rating, _this.rating) || other.rating == _this.rating)&&(identical(other.canReview, _this.canReview) || other.canReview == _this.canReview)&&(identical(other.reviewDeadline, _this.reviewDeadline) || other.reviewDeadline == _this.reviewDeadline)&&(identical(other.review, _this.review) || other.review == _this.review)&&(identical(other.lateRescheduleAvailable, _this.lateRescheduleAvailable) || other.lateRescheduleAvailable == _this.lateRescheduleAvailable)&&(identical(other.placeAcceptsBookings, _this.placeAcceptsBookings) || other.placeAcceptsBookings == _this.placeAcceptsBookings)&&(identical(other.note, _this.note) || other.note == _this.note)&&(identical(other.bookedByEstablishment, _this.bookedByEstablishment) || other.bookedByEstablishment == _this.bookedByEstablishment));
}


@override
int get hashCode {
  final _this = this as Appointment;
  return Object.hashAll([runtimeType,_this.id,_this.place,const DeepCollectionEquality().hash(_this.services),_this.start,_this.end,_this.status,_this.freeCancelUntil,_this.cancelNoticeHours,_this.total,_this.reminder,_this.attendanceRequested,_this.rating,_this.canReview,_this.reviewDeadline,_this.review,_this.lateRescheduleAvailable,_this.placeAcceptsBookings,_this.note,_this.bookedByEstablishment]);
}

@override
String toString() {
  final _this = this as Appointment;
  return 'Appointment(id: ${_this.id}, place: ${_this.place}, services: ${_this.services}, start: ${_this.start}, end: ${_this.end}, status: ${_this.status}, freeCancelUntil: ${_this.freeCancelUntil}, cancelNoticeHours: ${_this.cancelNoticeHours}, total: ${_this.total}, reminder: ${_this.reminder}, attendanceRequested: ${_this.attendanceRequested}, rating: ${_this.rating}, canReview: ${_this.canReview}, reviewDeadline: ${_this.reviewDeadline}, review: ${_this.review}, lateRescheduleAvailable: ${_this.lateRescheduleAvailable}, placeAcceptsBookings: ${_this.placeAcceptsBookings}, note: ${_this.note}, bookedByEstablishment: ${_this.bookedByEstablishment})';
}


}

/// @nodoc
abstract mixin class $AppointmentCopyWith<$Res>  {
  factory $AppointmentCopyWith(Appointment value, $Res Function(Appointment) _then) = _$AppointmentCopyWithImpl;
@useResult
$Res call({
 String id, AppointmentPlace place, List<AppointmentService> services, ZonedDateTime start, ZonedDateTime end, AppointmentStatus status, ZonedDateTime freeCancelUntil, int cancelNoticeHours, Money total, ReminderLead reminder, bool attendanceRequested, int? rating, bool canReview, ZonedDateTime? reviewDeadline, MyReviewSummary? review, bool lateRescheduleAvailable, bool placeAcceptsBookings, String? note, bool bookedByEstablishment
});


$AppointmentPlaceCopyWith<$Res> get place;$MyReviewSummaryCopyWith<$Res>? get review;

}
/// @nodoc
class _$AppointmentCopyWithImpl<$Res>
    implements $AppointmentCopyWith<$Res> {
  _$AppointmentCopyWithImpl(this._self, this._then);

  final Appointment _self;
  final $Res Function(Appointment) _then;

/// Create a copy of Appointment
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? place = null,Object? services = null,Object? start = null,Object? end = null,Object? status = null,Object? freeCancelUntil = null,Object? cancelNoticeHours = null,Object? total = null,Object? reminder = null,Object? attendanceRequested = null,Object? rating = freezed,Object? canReview = null,Object? reviewDeadline = freezed,Object? review = freezed,Object? lateRescheduleAvailable = null,Object? placeAcceptsBookings = null,Object? note = freezed,Object? bookedByEstablishment = null,}) {
  return _then(Appointment(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,place: null == place ? _self.place : place // ignore: cast_nullable_to_non_nullable
as AppointmentPlace,services: null == services ? _self.services : services // ignore: cast_nullable_to_non_nullable
as List<AppointmentService>,start: null == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as ZonedDateTime,end: null == end ? _self.end : end // ignore: cast_nullable_to_non_nullable
as ZonedDateTime,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AppointmentStatus,freeCancelUntil: null == freeCancelUntil ? _self.freeCancelUntil : freeCancelUntil // ignore: cast_nullable_to_non_nullable
as ZonedDateTime,cancelNoticeHours: null == cancelNoticeHours ? _self.cancelNoticeHours : cancelNoticeHours // ignore: cast_nullable_to_non_nullable
as int,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as Money,reminder: null == reminder ? _self.reminder : reminder // ignore: cast_nullable_to_non_nullable
as ReminderLead,attendanceRequested: null == attendanceRequested ? _self.attendanceRequested : attendanceRequested // ignore: cast_nullable_to_non_nullable
as bool,rating: freezed == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as int?,canReview: null == canReview ? _self.canReview : canReview // ignore: cast_nullable_to_non_nullable
as bool,reviewDeadline: freezed == reviewDeadline ? _self.reviewDeadline : reviewDeadline // ignore: cast_nullable_to_non_nullable
as ZonedDateTime?,review: freezed == review ? _self.review : review // ignore: cast_nullable_to_non_nullable
as MyReviewSummary?,lateRescheduleAvailable: null == lateRescheduleAvailable ? _self.lateRescheduleAvailable : lateRescheduleAvailable // ignore: cast_nullable_to_non_nullable
as bool,placeAcceptsBookings: null == placeAcceptsBookings ? _self.placeAcceptsBookings : placeAcceptsBookings // ignore: cast_nullable_to_non_nullable
as bool,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,bookedByEstablishment: null == bookedByEstablishment ? _self.bookedByEstablishment : bookedByEstablishment // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of Appointment
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AppointmentPlaceCopyWith<$Res> get place {
  
  return $AppointmentPlaceCopyWith<$Res>(_self.place, (value) {
    return _then(_self.copyWith(place: value));
  });
}/// Create a copy of Appointment
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MyReviewSummaryCopyWith<$Res>? get review {
    if (_self.review == null) {
    return null;
  }

  return $MyReviewSummaryCopyWith<$Res>(_self.review!, (value) {
    return _then(_self.copyWith(review: value));
  });
}
}


/// Adds pattern-matching-related methods to [Appointment].
extension AppointmentPatterns on Appointment {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Appointment value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Appointment() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Appointment value)  $default,){
final _that = this;
switch (_that) {
case _Appointment():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Appointment value)?  $default,){
final _that = this;
switch (_that) {
case _Appointment() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  AppointmentPlace place,  List<AppointmentService> services,  ZonedDateTime start,  ZonedDateTime end,  AppointmentStatus status,  ZonedDateTime freeCancelUntil,  int cancelNoticeHours,  Money total,  ReminderLead reminder,  bool attendanceRequested,  int? rating,  bool canReview,  ZonedDateTime? reviewDeadline,  MyReviewSummary? review,  bool lateRescheduleAvailable,  bool placeAcceptsBookings,  String? note,  bool bookedByEstablishment)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Appointment() when $default != null:
return $default(_that.id,_that.place,_that.services,_that.start,_that.end,_that.status,_that.freeCancelUntil,_that.cancelNoticeHours,_that.total,_that.reminder,_that.attendanceRequested,_that.rating,_that.canReview,_that.reviewDeadline,_that.review,_that.lateRescheduleAvailable,_that.placeAcceptsBookings,_that.note,_that.bookedByEstablishment);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  AppointmentPlace place,  List<AppointmentService> services,  ZonedDateTime start,  ZonedDateTime end,  AppointmentStatus status,  ZonedDateTime freeCancelUntil,  int cancelNoticeHours,  Money total,  ReminderLead reminder,  bool attendanceRequested,  int? rating,  bool canReview,  ZonedDateTime? reviewDeadline,  MyReviewSummary? review,  bool lateRescheduleAvailable,  bool placeAcceptsBookings,  String? note,  bool bookedByEstablishment)  $default,) {final _that = this;
switch (_that) {
case _Appointment():
return $default(_that.id,_that.place,_that.services,_that.start,_that.end,_that.status,_that.freeCancelUntil,_that.cancelNoticeHours,_that.total,_that.reminder,_that.attendanceRequested,_that.rating,_that.canReview,_that.reviewDeadline,_that.review,_that.lateRescheduleAvailable,_that.placeAcceptsBookings,_that.note,_that.bookedByEstablishment);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  AppointmentPlace place,  List<AppointmentService> services,  ZonedDateTime start,  ZonedDateTime end,  AppointmentStatus status,  ZonedDateTime freeCancelUntil,  int cancelNoticeHours,  Money total,  ReminderLead reminder,  bool attendanceRequested,  int? rating,  bool canReview,  ZonedDateTime? reviewDeadline,  MyReviewSummary? review,  bool lateRescheduleAvailable,  bool placeAcceptsBookings,  String? note,  bool bookedByEstablishment)?  $default,) {final _that = this;
switch (_that) {
case _Appointment() when $default != null:
return $default(_that.id,_that.place,_that.services,_that.start,_that.end,_that.status,_that.freeCancelUntil,_that.cancelNoticeHours,_that.total,_that.reminder,_that.attendanceRequested,_that.rating,_that.canReview,_that.reviewDeadline,_that.review,_that.lateRescheduleAvailable,_that.placeAcceptsBookings,_that.note,_that.bookedByEstablishment);case _:
  return null;

}
}

}

/// @nodoc


class _Appointment extends Appointment {
  const _Appointment({required this.id, required this.place, required  List<AppointmentService> services, required this.start, required this.end, required this.status, required this.freeCancelUntil, required this.cancelNoticeHours, required this.total, this.reminder = ReminderLead.hours24, this.attendanceRequested = false, this.rating, this.canReview = false, this.reviewDeadline, this.review, this.lateRescheduleAvailable = true, this.placeAcceptsBookings = true, this.note, this.bookedByEstablishment = false}): _services = services,super._();
  

@override final  String id;
@override final  AppointmentPlace place;
/// The services, in the order they happen.
 final  List<AppointmentService> _services;
/// The services, in the order they happen.
@override List<AppointmentService> get services {
  if (_services is EqualUnmodifiableListView) return _services;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_services);
}

/// When it starts and ends, in the time zone of the place.
@override final  ZonedDateTime start;
@override final  ZonedDateTime end;
@override final  AppointmentStatus status;
/// Until when she can cancel or reschedule with the notice the place
/// asks for.
@override final  ZonedDateTime freeCancelUntil;
/// The notice the place asks for, in hours.
@override final  int cancelNoticeHours;
/// What she pays at the place.
@override final  Money total;
/// How long before the start she is reminded: the same choice as in the
/// notification preferences (CLI-62).
@override@JsonKey() final  ReminderLead reminder;
/// The place asked her to say whether she is coming.
@override@JsonKey() final  bool attendanceRequested;
/// The rating of her review on the profile of the place, from 1 to 5;
/// null while there is none published (spec 007).
@override final  int? rating;
/// Whether she can review the visit now: done, within the 30 days and
/// with no review. Decided by the back end (rule 17).
@override@JsonKey() final  bool canReview;
/// Until when the visit can be reviewed, in the time zone of the place.
@override final  ZonedDateTime? reviewDeadline;
/// Her review of the visit, in whatever situation; null when none.
@override final  MyReviewSummary? review;
/// Whether she can still move it once after the notice is over. The
/// back end turns it off when she does (decision of 23/11/2026: once
/// per appointment).
@override@JsonKey() final  bool lateRescheduleAvailable;
/// Whether the place still takes bookings. A place that was suspended or
/// closed keeps her appointment, but it cannot be moved (spec 005,
/// research R20).
@override@JsonKey() final  bool placeAcceptsBookings;
/// What she wrote to the place when she booked.
@override final  String? note;
/// The salon booked it for her (spec 008, FR-025): the discreet tag
/// "Marcado pelo salão". It behaves as any other appointment.
@override@JsonKey() final  bool bookedByEstablishment;

/// Create a copy of Appointment
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AppointmentCopyWith<_Appointment> get copyWith => __$AppointmentCopyWithImpl<_Appointment>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Appointment&&(identical(other.id, id) || other.id == id)&&(identical(other.place, place) || other.place == place)&&const DeepCollectionEquality().equals(other.services, _services)&&(identical(other.start, start) || other.start == start)&&(identical(other.end, end) || other.end == end)&&(identical(other.status, status) || other.status == status)&&(identical(other.freeCancelUntil, freeCancelUntil) || other.freeCancelUntil == freeCancelUntil)&&(identical(other.cancelNoticeHours, cancelNoticeHours) || other.cancelNoticeHours == cancelNoticeHours)&&(identical(other.total, total) || other.total == total)&&(identical(other.reminder, reminder) || other.reminder == reminder)&&(identical(other.attendanceRequested, attendanceRequested) || other.attendanceRequested == attendanceRequested)&&(identical(other.rating, rating) || other.rating == rating)&&(identical(other.canReview, canReview) || other.canReview == canReview)&&(identical(other.reviewDeadline, reviewDeadline) || other.reviewDeadline == reviewDeadline)&&(identical(other.review, review) || other.review == review)&&(identical(other.lateRescheduleAvailable, lateRescheduleAvailable) || other.lateRescheduleAvailable == lateRescheduleAvailable)&&(identical(other.placeAcceptsBookings, placeAcceptsBookings) || other.placeAcceptsBookings == placeAcceptsBookings)&&(identical(other.note, note) || other.note == note)&&(identical(other.bookedByEstablishment, bookedByEstablishment) || other.bookedByEstablishment == bookedByEstablishment));
}


@override
int get hashCode {
    return Object.hashAll([runtimeType,id,place,const DeepCollectionEquality().hash(_services),start,end,status,freeCancelUntil,cancelNoticeHours,total,reminder,attendanceRequested,rating,canReview,reviewDeadline,review,lateRescheduleAvailable,placeAcceptsBookings,note,bookedByEstablishment]);
}

@override
String toString() {
    return 'Appointment(id: $id, place: $place, services: $services, start: $start, end: $end, status: $status, freeCancelUntil: $freeCancelUntil, cancelNoticeHours: $cancelNoticeHours, total: $total, reminder: $reminder, attendanceRequested: $attendanceRequested, rating: $rating, canReview: $canReview, reviewDeadline: $reviewDeadline, review: $review, lateRescheduleAvailable: $lateRescheduleAvailable, placeAcceptsBookings: $placeAcceptsBookings, note: $note, bookedByEstablishment: $bookedByEstablishment)';
}


}

/// @nodoc
abstract mixin class _$AppointmentCopyWith<$Res> implements $AppointmentCopyWith<$Res> {
  factory _$AppointmentCopyWith(_Appointment value, $Res Function(_Appointment) _then) = __$AppointmentCopyWithImpl;
@override @useResult
$Res call({
 String id, AppointmentPlace place, List<AppointmentService> services, ZonedDateTime start, ZonedDateTime end, AppointmentStatus status, ZonedDateTime freeCancelUntil, int cancelNoticeHours, Money total, ReminderLead reminder, bool attendanceRequested, int? rating, bool canReview, ZonedDateTime? reviewDeadline, MyReviewSummary? review, bool lateRescheduleAvailable, bool placeAcceptsBookings, String? note, bool bookedByEstablishment
});


@override $AppointmentPlaceCopyWith<$Res> get place;@override $MyReviewSummaryCopyWith<$Res>? get review;

}
/// @nodoc
class __$AppointmentCopyWithImpl<$Res>
    implements _$AppointmentCopyWith<$Res> {
  __$AppointmentCopyWithImpl(this._self, this._then);

  final _Appointment _self;
  final $Res Function(_Appointment) _then;

/// Create a copy of Appointment
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? place = null,Object? services = null,Object? start = null,Object? end = null,Object? status = null,Object? freeCancelUntil = null,Object? cancelNoticeHours = null,Object? total = null,Object? reminder = null,Object? attendanceRequested = null,Object? rating = freezed,Object? canReview = null,Object? reviewDeadline = freezed,Object? review = freezed,Object? lateRescheduleAvailable = null,Object? placeAcceptsBookings = null,Object? note = freezed,Object? bookedByEstablishment = null,}) {
  return _then(_Appointment(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,place: null == place ? _self.place : place // ignore: cast_nullable_to_non_nullable
as AppointmentPlace,services: null == services ? _self._services : services // ignore: cast_nullable_to_non_nullable
as List<AppointmentService>,start: null == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as ZonedDateTime,end: null == end ? _self.end : end // ignore: cast_nullable_to_non_nullable
as ZonedDateTime,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AppointmentStatus,freeCancelUntil: null == freeCancelUntil ? _self.freeCancelUntil : freeCancelUntil // ignore: cast_nullable_to_non_nullable
as ZonedDateTime,cancelNoticeHours: null == cancelNoticeHours ? _self.cancelNoticeHours : cancelNoticeHours // ignore: cast_nullable_to_non_nullable
as int,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as Money,reminder: null == reminder ? _self.reminder : reminder // ignore: cast_nullable_to_non_nullable
as ReminderLead,attendanceRequested: null == attendanceRequested ? _self.attendanceRequested : attendanceRequested // ignore: cast_nullable_to_non_nullable
as bool,rating: freezed == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as int?,canReview: null == canReview ? _self.canReview : canReview // ignore: cast_nullable_to_non_nullable
as bool,reviewDeadline: freezed == reviewDeadline ? _self.reviewDeadline : reviewDeadline // ignore: cast_nullable_to_non_nullable
as ZonedDateTime?,review: freezed == review ? _self.review : review // ignore: cast_nullable_to_non_nullable
as MyReviewSummary?,lateRescheduleAvailable: null == lateRescheduleAvailable ? _self.lateRescheduleAvailable : lateRescheduleAvailable // ignore: cast_nullable_to_non_nullable
as bool,placeAcceptsBookings: null == placeAcceptsBookings ? _self.placeAcceptsBookings : placeAcceptsBookings // ignore: cast_nullable_to_non_nullable
as bool,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,bookedByEstablishment: null == bookedByEstablishment ? _self.bookedByEstablishment : bookedByEstablishment // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of Appointment
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AppointmentPlaceCopyWith<$Res> get place {
  
  return $AppointmentPlaceCopyWith<$Res>(_self.place, (value) {
    return _then(_self.copyWith(place: value));
  });
}/// Create a copy of Appointment
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MyReviewSummaryCopyWith<$Res>? get review {
    if (_self.review == null) {
    return null;
  }

  return $MyReviewSummaryCopyWith<$Res>(_self.review!, (value) {
    return _then(_self.copyWith(review: value));
  });
}
}

// dart format on
