// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'place.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PlaceIdentity {

/// The letters shown while there is no logo image: "BF".
 String get initials;/// The color it chose, as `0xAARRGGBB`.
 int get accentColor;/// Its phrase: "Beleza com calma, do seu jeito."; null when it wrote
/// none.
 String? get tagline;/// Where its logo is: an asset path or a URL.
 String? get logoRef;
/// Create a copy of PlaceIdentity
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlaceIdentityCopyWith<PlaceIdentity> get copyWith => _$PlaceIdentityCopyWithImpl<PlaceIdentity>(this as PlaceIdentity, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PlaceIdentity;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlaceIdentity&&(identical(other.initials, _this.initials) || other.initials == _this.initials)&&(identical(other.accentColor, _this.accentColor) || other.accentColor == _this.accentColor)&&(identical(other.tagline, _this.tagline) || other.tagline == _this.tagline)&&(identical(other.logoRef, _this.logoRef) || other.logoRef == _this.logoRef));
}


@override
int get hashCode {
  final _this = this as PlaceIdentity;
  return Object.hash(runtimeType,_this.initials,_this.accentColor,_this.tagline,_this.logoRef);
}

@override
String toString() {
  final _this = this as PlaceIdentity;
  return 'PlaceIdentity(initials: ${_this.initials}, accentColor: ${_this.accentColor}, tagline: ${_this.tagline}, logoRef: ${_this.logoRef})';
}


}

/// @nodoc
abstract mixin class $PlaceIdentityCopyWith<$Res>  {
  factory $PlaceIdentityCopyWith(PlaceIdentity value, $Res Function(PlaceIdentity) _then) = _$PlaceIdentityCopyWithImpl;
@useResult
$Res call({
 String initials, int accentColor, String? tagline, String? logoRef
});




}
/// @nodoc
class _$PlaceIdentityCopyWithImpl<$Res>
    implements $PlaceIdentityCopyWith<$Res> {
  _$PlaceIdentityCopyWithImpl(this._self, this._then);

  final PlaceIdentity _self;
  final $Res Function(PlaceIdentity) _then;

/// Create a copy of PlaceIdentity
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? initials = null,Object? accentColor = null,Object? tagline = freezed,Object? logoRef = freezed,}) {
  return _then(PlaceIdentity(
initials: null == initials ? _self.initials : initials // ignore: cast_nullable_to_non_nullable
as String,accentColor: null == accentColor ? _self.accentColor : accentColor // ignore: cast_nullable_to_non_nullable
as int,tagline: freezed == tagline ? _self.tagline : tagline // ignore: cast_nullable_to_non_nullable
as String?,logoRef: freezed == logoRef ? _self.logoRef : logoRef // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [PlaceIdentity].
extension PlaceIdentityPatterns on PlaceIdentity {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PlaceIdentity value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PlaceIdentity() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PlaceIdentity value)  $default,){
final _that = this;
switch (_that) {
case _PlaceIdentity():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PlaceIdentity value)?  $default,){
final _that = this;
switch (_that) {
case _PlaceIdentity() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String initials,  int accentColor,  String? tagline,  String? logoRef)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PlaceIdentity() when $default != null:
return $default(_that.initials,_that.accentColor,_that.tagline,_that.logoRef);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String initials,  int accentColor,  String? tagline,  String? logoRef)  $default,) {final _that = this;
switch (_that) {
case _PlaceIdentity():
return $default(_that.initials,_that.accentColor,_that.tagline,_that.logoRef);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String initials,  int accentColor,  String? tagline,  String? logoRef)?  $default,) {final _that = this;
switch (_that) {
case _PlaceIdentity() when $default != null:
return $default(_that.initials,_that.accentColor,_that.tagline,_that.logoRef);case _:
  return null;

}
}

}

/// @nodoc


class _PlaceIdentity implements PlaceIdentity {
  const _PlaceIdentity({required this.initials, required this.accentColor, this.tagline, this.logoRef});
  

/// The letters shown while there is no logo image: "BF".
@override final  String initials;
/// The color it chose, as `0xAARRGGBB`.
@override final  int accentColor;
/// Its phrase: "Beleza com calma, do seu jeito."; null when it wrote
/// none.
@override final  String? tagline;
/// Where its logo is: an asset path or a URL.
@override final  String? logoRef;

/// Create a copy of PlaceIdentity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PlaceIdentityCopyWith<_PlaceIdentity> get copyWith => __$PlaceIdentityCopyWithImpl<_PlaceIdentity>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PlaceIdentity&&(identical(other.initials, initials) || other.initials == initials)&&(identical(other.accentColor, accentColor) || other.accentColor == accentColor)&&(identical(other.tagline, tagline) || other.tagline == tagline)&&(identical(other.logoRef, logoRef) || other.logoRef == logoRef));
}


@override
int get hashCode {
    return Object.hash(runtimeType,initials,accentColor,tagline,logoRef);
}

@override
String toString() {
    return 'PlaceIdentity(initials: $initials, accentColor: $accentColor, tagline: $tagline, logoRef: $logoRef)';
}


}

/// @nodoc
abstract mixin class _$PlaceIdentityCopyWith<$Res> implements $PlaceIdentityCopyWith<$Res> {
  factory _$PlaceIdentityCopyWith(_PlaceIdentity value, $Res Function(_PlaceIdentity) _then) = __$PlaceIdentityCopyWithImpl;
@override @useResult
$Res call({
 String initials, int accentColor, String? tagline, String? logoRef
});




}
/// @nodoc
class __$PlaceIdentityCopyWithImpl<$Res>
    implements _$PlaceIdentityCopyWith<$Res> {
  __$PlaceIdentityCopyWithImpl(this._self, this._then);

  final _PlaceIdentity _self;
  final $Res Function(_PlaceIdentity) _then;

/// Create a copy of PlaceIdentity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? initials = null,Object? accentColor = null,Object? tagline = freezed,Object? logoRef = freezed,}) {
  return _then(_PlaceIdentity(
initials: null == initials ? _self.initials : initials // ignore: cast_nullable_to_non_nullable
as String,accentColor: null == accentColor ? _self.accentColor : accentColor // ignore: cast_nullable_to_non_nullable
as int,tagline: freezed == tagline ? _self.tagline : tagline // ignore: cast_nullable_to_non_nullable
as String?,logoRef: freezed == logoRef ? _self.logoRef : logoRef // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$PlacePhoto {

/// An asset path or a URL.
 String get ref; String get description;
/// Create a copy of PlacePhoto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlacePhotoCopyWith<PlacePhoto> get copyWith => _$PlacePhotoCopyWithImpl<PlacePhoto>(this as PlacePhoto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PlacePhoto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlacePhoto&&(identical(other.ref, _this.ref) || other.ref == _this.ref)&&(identical(other.description, _this.description) || other.description == _this.description));
}


@override
int get hashCode {
  final _this = this as PlacePhoto;
  return Object.hash(runtimeType,_this.ref,_this.description);
}

@override
String toString() {
  final _this = this as PlacePhoto;
  return 'PlacePhoto(ref: ${_this.ref}, description: ${_this.description})';
}


}

/// @nodoc
abstract mixin class $PlacePhotoCopyWith<$Res>  {
  factory $PlacePhotoCopyWith(PlacePhoto value, $Res Function(PlacePhoto) _then) = _$PlacePhotoCopyWithImpl;
@useResult
$Res call({
 String ref, String description
});




}
/// @nodoc
class _$PlacePhotoCopyWithImpl<$Res>
    implements $PlacePhotoCopyWith<$Res> {
  _$PlacePhotoCopyWithImpl(this._self, this._then);

  final PlacePhoto _self;
  final $Res Function(PlacePhoto) _then;

/// Create a copy of PlacePhoto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? ref = null,Object? description = null,}) {
  return _then(PlacePhoto(
ref: null == ref ? _self.ref : ref // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [PlacePhoto].
extension PlacePhotoPatterns on PlacePhoto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PlacePhoto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PlacePhoto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PlacePhoto value)  $default,){
final _that = this;
switch (_that) {
case _PlacePhoto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PlacePhoto value)?  $default,){
final _that = this;
switch (_that) {
case _PlacePhoto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String ref,  String description)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PlacePhoto() when $default != null:
return $default(_that.ref,_that.description);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String ref,  String description)  $default,) {final _that = this;
switch (_that) {
case _PlacePhoto():
return $default(_that.ref,_that.description);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String ref,  String description)?  $default,) {final _that = this;
switch (_that) {
case _PlacePhoto() when $default != null:
return $default(_that.ref,_that.description);case _:
  return null;

}
}

}

/// @nodoc


class _PlacePhoto implements PlacePhoto {
  const _PlacePhoto({required this.ref, required this.description});
  

/// An asset path or a URL.
@override final  String ref;
@override final  String description;

/// Create a copy of PlacePhoto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PlacePhotoCopyWith<_PlacePhoto> get copyWith => __$PlacePhotoCopyWithImpl<_PlacePhoto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PlacePhoto&&(identical(other.ref, ref) || other.ref == ref)&&(identical(other.description, description) || other.description == description));
}


@override
int get hashCode {
    return Object.hash(runtimeType,ref,description);
}

@override
String toString() {
    return 'PlacePhoto(ref: $ref, description: $description)';
}


}

/// @nodoc
abstract mixin class _$PlacePhotoCopyWith<$Res> implements $PlacePhotoCopyWith<$Res> {
  factory _$PlacePhotoCopyWith(_PlacePhoto value, $Res Function(_PlacePhoto) _then) = __$PlacePhotoCopyWithImpl;
@override @useResult
$Res call({
 String ref, String description
});




}
/// @nodoc
class __$PlacePhotoCopyWithImpl<$Res>
    implements _$PlacePhotoCopyWith<$Res> {
  __$PlacePhotoCopyWithImpl(this._self, this._then);

  final _PlacePhoto _self;
  final $Res Function(_PlacePhoto) _then;

/// Create a copy of PlacePhoto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? ref = null,Object? description = null,}) {
  return _then(_PlacePhoto(
ref: null == ref ? _self.ref : ref // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$PlaceAddress {

 String get neighborhood;/// Null while the salon has no point on the map: no "Como chegar".
 double? get latitude; double? get longitude;/// Street and number: "Rua das Flores, 120". Null for a professional who
/// only goes to the client (`home_service`, FR-047): her point is
/// rounded and her street is never shown.
 String? get street;/// The city, with its state: "Santo Antônio da Platina".
 String? get city;
/// Create a copy of PlaceAddress
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlaceAddressCopyWith<PlaceAddress> get copyWith => _$PlaceAddressCopyWithImpl<PlaceAddress>(this as PlaceAddress, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PlaceAddress;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlaceAddress&&(identical(other.neighborhood, _this.neighborhood) || other.neighborhood == _this.neighborhood)&&(identical(other.latitude, _this.latitude) || other.latitude == _this.latitude)&&(identical(other.longitude, _this.longitude) || other.longitude == _this.longitude)&&(identical(other.street, _this.street) || other.street == _this.street)&&(identical(other.city, _this.city) || other.city == _this.city));
}


@override
int get hashCode {
  final _this = this as PlaceAddress;
  return Object.hash(runtimeType,_this.neighborhood,_this.latitude,_this.longitude,_this.street,_this.city);
}

@override
String toString() {
  final _this = this as PlaceAddress;
  return 'PlaceAddress(neighborhood: ${_this.neighborhood}, latitude: ${_this.latitude}, longitude: ${_this.longitude}, street: ${_this.street}, city: ${_this.city})';
}


}

/// @nodoc
abstract mixin class $PlaceAddressCopyWith<$Res>  {
  factory $PlaceAddressCopyWith(PlaceAddress value, $Res Function(PlaceAddress) _then) = _$PlaceAddressCopyWithImpl;
@useResult
$Res call({
 String neighborhood, double? latitude, double? longitude, String? street, String? city
});




}
/// @nodoc
class _$PlaceAddressCopyWithImpl<$Res>
    implements $PlaceAddressCopyWith<$Res> {
  _$PlaceAddressCopyWithImpl(this._self, this._then);

  final PlaceAddress _self;
  final $Res Function(PlaceAddress) _then;

/// Create a copy of PlaceAddress
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? neighborhood = null,Object? latitude = freezed,Object? longitude = freezed,Object? street = freezed,Object? city = freezed,}) {
  return _then(PlaceAddress(
neighborhood: null == neighborhood ? _self.neighborhood : neighborhood // ignore: cast_nullable_to_non_nullable
as String,latitude: freezed == latitude ? _self.latitude : latitude // ignore: cast_nullable_to_non_nullable
as double?,longitude: freezed == longitude ? _self.longitude : longitude // ignore: cast_nullable_to_non_nullable
as double?,street: freezed == street ? _self.street : street // ignore: cast_nullable_to_non_nullable
as String?,city: freezed == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [PlaceAddress].
extension PlaceAddressPatterns on PlaceAddress {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PlaceAddress value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PlaceAddress() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PlaceAddress value)  $default,){
final _that = this;
switch (_that) {
case _PlaceAddress():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PlaceAddress value)?  $default,){
final _that = this;
switch (_that) {
case _PlaceAddress() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String neighborhood,  double? latitude,  double? longitude,  String? street,  String? city)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PlaceAddress() when $default != null:
return $default(_that.neighborhood,_that.latitude,_that.longitude,_that.street,_that.city);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String neighborhood,  double? latitude,  double? longitude,  String? street,  String? city)  $default,) {final _that = this;
switch (_that) {
case _PlaceAddress():
return $default(_that.neighborhood,_that.latitude,_that.longitude,_that.street,_that.city);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String neighborhood,  double? latitude,  double? longitude,  String? street,  String? city)?  $default,) {final _that = this;
switch (_that) {
case _PlaceAddress() when $default != null:
return $default(_that.neighborhood,_that.latitude,_that.longitude,_that.street,_that.city);case _:
  return null;

}
}

}

/// @nodoc


class _PlaceAddress implements PlaceAddress {
  const _PlaceAddress({required this.neighborhood, this.latitude, this.longitude, this.street, this.city});
  

@override final  String neighborhood;
/// Null while the salon has no point on the map: no "Como chegar".
@override final  double? latitude;
@override final  double? longitude;
/// Street and number: "Rua das Flores, 120". Null for a professional who
/// only goes to the client (`home_service`, FR-047): her point is
/// rounded and her street is never shown.
@override final  String? street;
/// The city, with its state: "Santo Antônio da Platina".
@override final  String? city;

/// Create a copy of PlaceAddress
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PlaceAddressCopyWith<_PlaceAddress> get copyWith => __$PlaceAddressCopyWithImpl<_PlaceAddress>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PlaceAddress&&(identical(other.neighborhood, neighborhood) || other.neighborhood == neighborhood)&&(identical(other.latitude, latitude) || other.latitude == latitude)&&(identical(other.longitude, longitude) || other.longitude == longitude)&&(identical(other.street, street) || other.street == street)&&(identical(other.city, city) || other.city == city));
}


@override
int get hashCode {
    return Object.hash(runtimeType,neighborhood,latitude,longitude,street,city);
}

@override
String toString() {
    return 'PlaceAddress(neighborhood: $neighborhood, latitude: $latitude, longitude: $longitude, street: $street, city: $city)';
}


}

/// @nodoc
abstract mixin class _$PlaceAddressCopyWith<$Res> implements $PlaceAddressCopyWith<$Res> {
  factory _$PlaceAddressCopyWith(_PlaceAddress value, $Res Function(_PlaceAddress) _then) = __$PlaceAddressCopyWithImpl;
@override @useResult
$Res call({
 String neighborhood, double? latitude, double? longitude, String? street, String? city
});




}
/// @nodoc
class __$PlaceAddressCopyWithImpl<$Res>
    implements _$PlaceAddressCopyWith<$Res> {
  __$PlaceAddressCopyWithImpl(this._self, this._then);

  final _PlaceAddress _self;
  final $Res Function(_PlaceAddress) _then;

/// Create a copy of PlaceAddress
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? neighborhood = null,Object? latitude = freezed,Object? longitude = freezed,Object? street = freezed,Object? city = freezed,}) {
  return _then(_PlaceAddress(
neighborhood: null == neighborhood ? _self.neighborhood : neighborhood // ignore: cast_nullable_to_non_nullable
as String,latitude: freezed == latitude ? _self.latitude : latitude // ignore: cast_nullable_to_non_nullable
as double?,longitude: freezed == longitude ? _self.longitude : longitude // ignore: cast_nullable_to_non_nullable
as double?,street: freezed == street ? _self.street : street // ignore: cast_nullable_to_non_nullable
as String?,city: freezed == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$OpenRange {

 int get start; int get end;
/// Create a copy of OpenRange
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OpenRangeCopyWith<OpenRange> get copyWith => _$OpenRangeCopyWithImpl<OpenRange>(this as OpenRange, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as OpenRange;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OpenRange&&(identical(other.start, _this.start) || other.start == _this.start)&&(identical(other.end, _this.end) || other.end == _this.end));
}


@override
int get hashCode {
  final _this = this as OpenRange;
  return Object.hash(runtimeType,_this.start,_this.end);
}

@override
String toString() {
  final _this = this as OpenRange;
  return 'OpenRange(start: ${_this.start}, end: ${_this.end})';
}


}

/// @nodoc
abstract mixin class $OpenRangeCopyWith<$Res>  {
  factory $OpenRangeCopyWith(OpenRange value, $Res Function(OpenRange) _then) = _$OpenRangeCopyWithImpl;
@useResult
$Res call({
 int start, int end
});




}
/// @nodoc
class _$OpenRangeCopyWithImpl<$Res>
    implements $OpenRangeCopyWith<$Res> {
  _$OpenRangeCopyWithImpl(this._self, this._then);

  final OpenRange _self;
  final $Res Function(OpenRange) _then;

/// Create a copy of OpenRange
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? start = null,Object? end = null,}) {
  return _then(OpenRange(
start: null == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as int,end: null == end ? _self.end : end // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [OpenRange].
extension OpenRangePatterns on OpenRange {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OpenRange value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OpenRange() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OpenRange value)  $default,){
final _that = this;
switch (_that) {
case _OpenRange():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OpenRange value)?  $default,){
final _that = this;
switch (_that) {
case _OpenRange() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int start,  int end)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OpenRange() when $default != null:
return $default(_that.start,_that.end);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int start,  int end)  $default,) {final _that = this;
switch (_that) {
case _OpenRange():
return $default(_that.start,_that.end);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int start,  int end)?  $default,) {final _that = this;
switch (_that) {
case _OpenRange() when $default != null:
return $default(_that.start,_that.end);case _:
  return null;

}
}

}

/// @nodoc


class _OpenRange extends OpenRange {
  const _OpenRange({required this.start, required this.end}): super._();
  

@override final  int start;
@override final  int end;

/// Create a copy of OpenRange
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OpenRangeCopyWith<_OpenRange> get copyWith => __$OpenRangeCopyWithImpl<_OpenRange>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OpenRange&&(identical(other.start, start) || other.start == start)&&(identical(other.end, end) || other.end == end));
}


@override
int get hashCode {
    return Object.hash(runtimeType,start,end);
}

@override
String toString() {
    return 'OpenRange(start: $start, end: $end)';
}


}

/// @nodoc
abstract mixin class _$OpenRangeCopyWith<$Res> implements $OpenRangeCopyWith<$Res> {
  factory _$OpenRangeCopyWith(_OpenRange value, $Res Function(_OpenRange) _then) = __$OpenRangeCopyWithImpl;
@override @useResult
$Res call({
 int start, int end
});




}
/// @nodoc
class __$OpenRangeCopyWithImpl<$Res>
    implements _$OpenRangeCopyWith<$Res> {
  __$OpenRangeCopyWithImpl(this._self, this._then);

  final _OpenRange _self;
  final $Res Function(_OpenRange) _then;

/// Create a copy of OpenRange
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? start = null,Object? end = null,}) {
  return _then(_OpenRange(
start: null == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as int,end: null == end ? _self.end : end // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc
mixin _$DayHours {

/// From `DateTime.monday` (1) to `DateTime.sunday` (7).
 int get weekday;/// In the order of the day, never overlapping.
 List<OpenRange> get ranges;
/// Create a copy of DayHours
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DayHoursCopyWith<DayHours> get copyWith => _$DayHoursCopyWithImpl<DayHours>(this as DayHours, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as DayHours;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DayHours&&(identical(other.weekday, _this.weekday) || other.weekday == _this.weekday)&&const DeepCollectionEquality().equals(other.ranges, _this.ranges));
}


@override
int get hashCode {
  final _this = this as DayHours;
  return Object.hash(runtimeType,_this.weekday,const DeepCollectionEquality().hash(_this.ranges));
}

@override
String toString() {
  final _this = this as DayHours;
  return 'DayHours(weekday: ${_this.weekday}, ranges: ${_this.ranges})';
}


}

/// @nodoc
abstract mixin class $DayHoursCopyWith<$Res>  {
  factory $DayHoursCopyWith(DayHours value, $Res Function(DayHours) _then) = _$DayHoursCopyWithImpl;
@useResult
$Res call({
 int weekday, List<OpenRange> ranges
});




}
/// @nodoc
class _$DayHoursCopyWithImpl<$Res>
    implements $DayHoursCopyWith<$Res> {
  _$DayHoursCopyWithImpl(this._self, this._then);

  final DayHours _self;
  final $Res Function(DayHours) _then;

/// Create a copy of DayHours
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? weekday = null,Object? ranges = null,}) {
  return _then(DayHours(
weekday: null == weekday ? _self.weekday : weekday // ignore: cast_nullable_to_non_nullable
as int,ranges: null == ranges ? _self.ranges : ranges // ignore: cast_nullable_to_non_nullable
as List<OpenRange>,
  ));
}

}


/// Adds pattern-matching-related methods to [DayHours].
extension DayHoursPatterns on DayHours {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DayHours value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DayHours() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DayHours value)  $default,){
final _that = this;
switch (_that) {
case _DayHours():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DayHours value)?  $default,){
final _that = this;
switch (_that) {
case _DayHours() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int weekday,  List<OpenRange> ranges)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DayHours() when $default != null:
return $default(_that.weekday,_that.ranges);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int weekday,  List<OpenRange> ranges)  $default,) {final _that = this;
switch (_that) {
case _DayHours():
return $default(_that.weekday,_that.ranges);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int weekday,  List<OpenRange> ranges)?  $default,) {final _that = this;
switch (_that) {
case _DayHours() when $default != null:
return $default(_that.weekday,_that.ranges);case _:
  return null;

}
}

}

/// @nodoc


class _DayHours extends DayHours {
  const _DayHours({required this.weekday,  List<OpenRange> ranges = const <OpenRange>[]}): _ranges = ranges,super._();
  

/// From `DateTime.monday` (1) to `DateTime.sunday` (7).
@override final  int weekday;
/// In the order of the day, never overlapping.
 final  List<OpenRange> _ranges;
/// In the order of the day, never overlapping.
@override@JsonKey() List<OpenRange> get ranges {
  if (_ranges is EqualUnmodifiableListView) return _ranges;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_ranges);
}


/// Create a copy of DayHours
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DayHoursCopyWith<_DayHours> get copyWith => __$DayHoursCopyWithImpl<_DayHours>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DayHours&&(identical(other.weekday, weekday) || other.weekday == weekday)&&const DeepCollectionEquality().equals(other.ranges, _ranges));
}


@override
int get hashCode {
    return Object.hash(runtimeType,weekday,const DeepCollectionEquality().hash(_ranges));
}

@override
String toString() {
    return 'DayHours(weekday: $weekday, ranges: $ranges)';
}


}

/// @nodoc
abstract mixin class _$DayHoursCopyWith<$Res> implements $DayHoursCopyWith<$Res> {
  factory _$DayHoursCopyWith(_DayHours value, $Res Function(_DayHours) _then) = __$DayHoursCopyWithImpl;
@override @useResult
$Res call({
 int weekday, List<OpenRange> ranges
});




}
/// @nodoc
class __$DayHoursCopyWithImpl<$Res>
    implements _$DayHoursCopyWith<$Res> {
  __$DayHoursCopyWithImpl(this._self, this._then);

  final _DayHours _self;
  final $Res Function(_DayHours) _then;

/// Create a copy of DayHours
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? weekday = null,Object? ranges = null,}) {
  return _then(_DayHours(
weekday: null == weekday ? _self.weekday : weekday // ignore: cast_nullable_to_non_nullable
as int,ranges: null == ranges ? _self._ranges : ranges // ignore: cast_nullable_to_non_nullable
as List<OpenRange>,
  ));
}


}

/// @nodoc
mixin _$OpenStatus {

 bool get isOpen;/// When it closes, if open; when it opens next, if closed. Null when no
/// day of the week has opening hours.
 ZonedDateTime? get changesAt;
/// Create a copy of OpenStatus
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OpenStatusCopyWith<OpenStatus> get copyWith => _$OpenStatusCopyWithImpl<OpenStatus>(this as OpenStatus, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as OpenStatus;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OpenStatus&&(identical(other.isOpen, _this.isOpen) || other.isOpen == _this.isOpen)&&(identical(other.changesAt, _this.changesAt) || other.changesAt == _this.changesAt));
}


@override
int get hashCode {
  final _this = this as OpenStatus;
  return Object.hash(runtimeType,_this.isOpen,_this.changesAt);
}

@override
String toString() {
  final _this = this as OpenStatus;
  return 'OpenStatus(isOpen: ${_this.isOpen}, changesAt: ${_this.changesAt})';
}


}

/// @nodoc
abstract mixin class $OpenStatusCopyWith<$Res>  {
  factory $OpenStatusCopyWith(OpenStatus value, $Res Function(OpenStatus) _then) = _$OpenStatusCopyWithImpl;
@useResult
$Res call({
 bool isOpen, ZonedDateTime? changesAt
});




}
/// @nodoc
class _$OpenStatusCopyWithImpl<$Res>
    implements $OpenStatusCopyWith<$Res> {
  _$OpenStatusCopyWithImpl(this._self, this._then);

  final OpenStatus _self;
  final $Res Function(OpenStatus) _then;

/// Create a copy of OpenStatus
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? isOpen = null,Object? changesAt = freezed,}) {
  return _then(OpenStatus(
isOpen: null == isOpen ? _self.isOpen : isOpen // ignore: cast_nullable_to_non_nullable
as bool,changesAt: freezed == changesAt ? _self.changesAt : changesAt // ignore: cast_nullable_to_non_nullable
as ZonedDateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [OpenStatus].
extension OpenStatusPatterns on OpenStatus {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OpenStatus value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OpenStatus() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OpenStatus value)  $default,){
final _that = this;
switch (_that) {
case _OpenStatus():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OpenStatus value)?  $default,){
final _that = this;
switch (_that) {
case _OpenStatus() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool isOpen,  ZonedDateTime? changesAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OpenStatus() when $default != null:
return $default(_that.isOpen,_that.changesAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool isOpen,  ZonedDateTime? changesAt)  $default,) {final _that = this;
switch (_that) {
case _OpenStatus():
return $default(_that.isOpen,_that.changesAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool isOpen,  ZonedDateTime? changesAt)?  $default,) {final _that = this;
switch (_that) {
case _OpenStatus() when $default != null:
return $default(_that.isOpen,_that.changesAt);case _:
  return null;

}
}

}

/// @nodoc


class _OpenStatus implements OpenStatus {
  const _OpenStatus({required this.isOpen, this.changesAt});
  

@override final  bool isOpen;
/// When it closes, if open; when it opens next, if closed. Null when no
/// day of the week has opening hours.
@override final  ZonedDateTime? changesAt;

/// Create a copy of OpenStatus
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OpenStatusCopyWith<_OpenStatus> get copyWith => __$OpenStatusCopyWithImpl<_OpenStatus>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OpenStatus&&(identical(other.isOpen, isOpen) || other.isOpen == isOpen)&&(identical(other.changesAt, changesAt) || other.changesAt == changesAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,isOpen,changesAt);
}

@override
String toString() {
    return 'OpenStatus(isOpen: $isOpen, changesAt: $changesAt)';
}


}

/// @nodoc
abstract mixin class _$OpenStatusCopyWith<$Res> implements $OpenStatusCopyWith<$Res> {
  factory _$OpenStatusCopyWith(_OpenStatus value, $Res Function(_OpenStatus) _then) = __$OpenStatusCopyWithImpl;
@override @useResult
$Res call({
 bool isOpen, ZonedDateTime? changesAt
});




}
/// @nodoc
class __$OpenStatusCopyWithImpl<$Res>
    implements _$OpenStatusCopyWith<$Res> {
  __$OpenStatusCopyWithImpl(this._self, this._then);

  final _OpenStatus _self;
  final $Res Function(_OpenStatus) _then;

/// Create a copy of OpenStatus
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? isOpen = null,Object? changesAt = freezed,}) {
  return _then(_OpenStatus(
isOpen: null == isOpen ? _self.isOpen : isOpen // ignore: cast_nullable_to_non_nullable
as bool,changesAt: freezed == changesAt ? _self.changesAt : changesAt // ignore: cast_nullable_to_non_nullable
as ZonedDateTime?,
  ));
}


}

/// @nodoc
mixin _$Place {

 String get id;/// The address of its profile: `/places/<slug>`.
 String get slug; String get name;/// The types of service it offers, in the order shown.
 List<String> get nicheNames; PlaceIdentity get identity;/// The cover first, then the other photos of the space.
 List<PlacePhoto> get photos; int get reviewCount;/// What it says about itself, in one or two sentences.
 String get about; PlaceAddress get address;/// One entry for each day of the week it has hours for.
 List<DayHours> get weekHours; EstablishmentTimeZone get timeZone;/// From 1 to 5; null while it has no reviews.
 double? get rating;/// Its WhatsApp number, digits only, with the country code.
 String? get whatsapp;/// Its Instagram handle, without the `@`.
 String? get instagram; List<Amenity> get amenities; List<PaymentMethod> get paymentMethods;/// Until how many hours before a client can cancel or reschedule.
 int? get freeCancelHours;/// How many minutes late a client can arrive.
 int? get lateToleranceMinutes;/// Whether the salon takes "sem preferência" on booking (spec 005); off,
/// she chooses who attends.
 bool get acceptsNoPreference;/// How far it is from the client, in meters; null when her location is
/// not known (Q10a), and the distance is not shown.
 int? get distanceMeters;/// The local days of the next two weeks it is closed by a recess or a
/// holiday (FR-028), as dates at midnight UTC.
 List<DateTime> get closedDays;/// Whether it also goes to the home of the client (Q7).
 bool get goesToClient;/// Whether it has a service to book now. An approved place left without
/// one opens with "sem serviços no momento" (Q9d).
 bool get hasServices;/// Saved by this client.
 bool get isFavorite;
/// Create a copy of Place
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlaceCopyWith<Place> get copyWith => _$PlaceCopyWithImpl<Place>(this as Place, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Place;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Place&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.slug, _this.slug) || other.slug == _this.slug)&&(identical(other.name, _this.name) || other.name == _this.name)&&const DeepCollectionEquality().equals(other.nicheNames, _this.nicheNames)&&(identical(other.identity, _this.identity) || other.identity == _this.identity)&&const DeepCollectionEquality().equals(other.photos, _this.photos)&&(identical(other.reviewCount, _this.reviewCount) || other.reviewCount == _this.reviewCount)&&(identical(other.about, _this.about) || other.about == _this.about)&&(identical(other.address, _this.address) || other.address == _this.address)&&const DeepCollectionEquality().equals(other.weekHours, _this.weekHours)&&(identical(other.timeZone, _this.timeZone) || other.timeZone == _this.timeZone)&&(identical(other.rating, _this.rating) || other.rating == _this.rating)&&(identical(other.whatsapp, _this.whatsapp) || other.whatsapp == _this.whatsapp)&&(identical(other.instagram, _this.instagram) || other.instagram == _this.instagram)&&const DeepCollectionEquality().equals(other.amenities, _this.amenities)&&const DeepCollectionEquality().equals(other.paymentMethods, _this.paymentMethods)&&(identical(other.freeCancelHours, _this.freeCancelHours) || other.freeCancelHours == _this.freeCancelHours)&&(identical(other.lateToleranceMinutes, _this.lateToleranceMinutes) || other.lateToleranceMinutes == _this.lateToleranceMinutes)&&(identical(other.acceptsNoPreference, _this.acceptsNoPreference) || other.acceptsNoPreference == _this.acceptsNoPreference)&&(identical(other.distanceMeters, _this.distanceMeters) || other.distanceMeters == _this.distanceMeters)&&const DeepCollectionEquality().equals(other.closedDays, _this.closedDays)&&(identical(other.goesToClient, _this.goesToClient) || other.goesToClient == _this.goesToClient)&&(identical(other.hasServices, _this.hasServices) || other.hasServices == _this.hasServices)&&(identical(other.isFavorite, _this.isFavorite) || other.isFavorite == _this.isFavorite));
}


@override
int get hashCode {
  final _this = this as Place;
  return Object.hashAll([runtimeType,_this.id,_this.slug,_this.name,const DeepCollectionEquality().hash(_this.nicheNames),_this.identity,const DeepCollectionEquality().hash(_this.photos),_this.reviewCount,_this.about,_this.address,const DeepCollectionEquality().hash(_this.weekHours),_this.timeZone,_this.rating,_this.whatsapp,_this.instagram,const DeepCollectionEquality().hash(_this.amenities),const DeepCollectionEquality().hash(_this.paymentMethods),_this.freeCancelHours,_this.lateToleranceMinutes,_this.acceptsNoPreference,_this.distanceMeters,const DeepCollectionEquality().hash(_this.closedDays),_this.goesToClient,_this.hasServices,_this.isFavorite]);
}

@override
String toString() {
  final _this = this as Place;
  return 'Place(id: ${_this.id}, slug: ${_this.slug}, name: ${_this.name}, nicheNames: ${_this.nicheNames}, identity: ${_this.identity}, photos: ${_this.photos}, reviewCount: ${_this.reviewCount}, about: ${_this.about}, address: ${_this.address}, weekHours: ${_this.weekHours}, timeZone: ${_this.timeZone}, rating: ${_this.rating}, whatsapp: ${_this.whatsapp}, instagram: ${_this.instagram}, amenities: ${_this.amenities}, paymentMethods: ${_this.paymentMethods}, freeCancelHours: ${_this.freeCancelHours}, lateToleranceMinutes: ${_this.lateToleranceMinutes}, acceptsNoPreference: ${_this.acceptsNoPreference}, distanceMeters: ${_this.distanceMeters}, closedDays: ${_this.closedDays}, goesToClient: ${_this.goesToClient}, hasServices: ${_this.hasServices}, isFavorite: ${_this.isFavorite})';
}


}

/// @nodoc
abstract mixin class $PlaceCopyWith<$Res>  {
  factory $PlaceCopyWith(Place value, $Res Function(Place) _then) = _$PlaceCopyWithImpl;
@useResult
$Res call({
 String id, String slug, String name, List<String> nicheNames, PlaceIdentity identity, List<PlacePhoto> photos, int reviewCount, String about, PlaceAddress address, List<DayHours> weekHours, EstablishmentTimeZone timeZone, double? rating, String? whatsapp, String? instagram, List<Amenity> amenities, List<PaymentMethod> paymentMethods, int? freeCancelHours, int? lateToleranceMinutes, bool acceptsNoPreference, int? distanceMeters, List<DateTime> closedDays, bool goesToClient, bool hasServices, bool isFavorite
});


$PlaceIdentityCopyWith<$Res> get identity;$PlaceAddressCopyWith<$Res> get address;

}
/// @nodoc
class _$PlaceCopyWithImpl<$Res>
    implements $PlaceCopyWith<$Res> {
  _$PlaceCopyWithImpl(this._self, this._then);

  final Place _self;
  final $Res Function(Place) _then;

/// Create a copy of Place
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? slug = null,Object? name = null,Object? nicheNames = null,Object? identity = null,Object? photos = null,Object? reviewCount = null,Object? about = null,Object? address = null,Object? weekHours = null,Object? timeZone = null,Object? rating = freezed,Object? whatsapp = freezed,Object? instagram = freezed,Object? amenities = null,Object? paymentMethods = null,Object? freeCancelHours = freezed,Object? lateToleranceMinutes = freezed,Object? acceptsNoPreference = null,Object? distanceMeters = freezed,Object? closedDays = null,Object? goesToClient = null,Object? hasServices = null,Object? isFavorite = null,}) {
  return _then(Place(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,nicheNames: null == nicheNames ? _self.nicheNames : nicheNames // ignore: cast_nullable_to_non_nullable
as List<String>,identity: null == identity ? _self.identity : identity // ignore: cast_nullable_to_non_nullable
as PlaceIdentity,photos: null == photos ? _self.photos : photos // ignore: cast_nullable_to_non_nullable
as List<PlacePhoto>,reviewCount: null == reviewCount ? _self.reviewCount : reviewCount // ignore: cast_nullable_to_non_nullable
as int,about: null == about ? _self.about : about // ignore: cast_nullable_to_non_nullable
as String,address: null == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as PlaceAddress,weekHours: null == weekHours ? _self.weekHours : weekHours // ignore: cast_nullable_to_non_nullable
as List<DayHours>,timeZone: null == timeZone ? _self.timeZone : timeZone // ignore: cast_nullable_to_non_nullable
as EstablishmentTimeZone,rating: freezed == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as double?,whatsapp: freezed == whatsapp ? _self.whatsapp : whatsapp // ignore: cast_nullable_to_non_nullable
as String?,instagram: freezed == instagram ? _self.instagram : instagram // ignore: cast_nullable_to_non_nullable
as String?,amenities: null == amenities ? _self.amenities : amenities // ignore: cast_nullable_to_non_nullable
as List<Amenity>,paymentMethods: null == paymentMethods ? _self.paymentMethods : paymentMethods // ignore: cast_nullable_to_non_nullable
as List<PaymentMethod>,freeCancelHours: freezed == freeCancelHours ? _self.freeCancelHours : freeCancelHours // ignore: cast_nullable_to_non_nullable
as int?,lateToleranceMinutes: freezed == lateToleranceMinutes ? _self.lateToleranceMinutes : lateToleranceMinutes // ignore: cast_nullable_to_non_nullable
as int?,acceptsNoPreference: null == acceptsNoPreference ? _self.acceptsNoPreference : acceptsNoPreference // ignore: cast_nullable_to_non_nullable
as bool,distanceMeters: freezed == distanceMeters ? _self.distanceMeters : distanceMeters // ignore: cast_nullable_to_non_nullable
as int?,closedDays: null == closedDays ? _self.closedDays : closedDays // ignore: cast_nullable_to_non_nullable
as List<DateTime>,goesToClient: null == goesToClient ? _self.goesToClient : goesToClient // ignore: cast_nullable_to_non_nullable
as bool,hasServices: null == hasServices ? _self.hasServices : hasServices // ignore: cast_nullable_to_non_nullable
as bool,isFavorite: null == isFavorite ? _self.isFavorite : isFavorite // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of Place
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PlaceIdentityCopyWith<$Res> get identity {
  
  return $PlaceIdentityCopyWith<$Res>(_self.identity, (value) {
    return _then(_self.copyWith(identity: value));
  });
}/// Create a copy of Place
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PlaceAddressCopyWith<$Res> get address {
  
  return $PlaceAddressCopyWith<$Res>(_self.address, (value) {
    return _then(_self.copyWith(address: value));
  });
}
}


/// Adds pattern-matching-related methods to [Place].
extension PlacePatterns on Place {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Place value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Place() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Place value)  $default,){
final _that = this;
switch (_that) {
case _Place():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Place value)?  $default,){
final _that = this;
switch (_that) {
case _Place() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String slug,  String name,  List<String> nicheNames,  PlaceIdentity identity,  List<PlacePhoto> photos,  int reviewCount,  String about,  PlaceAddress address,  List<DayHours> weekHours,  EstablishmentTimeZone timeZone,  double? rating,  String? whatsapp,  String? instagram,  List<Amenity> amenities,  List<PaymentMethod> paymentMethods,  int? freeCancelHours,  int? lateToleranceMinutes,  bool acceptsNoPreference,  int? distanceMeters,  List<DateTime> closedDays,  bool goesToClient,  bool hasServices,  bool isFavorite)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Place() when $default != null:
return $default(_that.id,_that.slug,_that.name,_that.nicheNames,_that.identity,_that.photos,_that.reviewCount,_that.about,_that.address,_that.weekHours,_that.timeZone,_that.rating,_that.whatsapp,_that.instagram,_that.amenities,_that.paymentMethods,_that.freeCancelHours,_that.lateToleranceMinutes,_that.acceptsNoPreference,_that.distanceMeters,_that.closedDays,_that.goesToClient,_that.hasServices,_that.isFavorite);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String slug,  String name,  List<String> nicheNames,  PlaceIdentity identity,  List<PlacePhoto> photos,  int reviewCount,  String about,  PlaceAddress address,  List<DayHours> weekHours,  EstablishmentTimeZone timeZone,  double? rating,  String? whatsapp,  String? instagram,  List<Amenity> amenities,  List<PaymentMethod> paymentMethods,  int? freeCancelHours,  int? lateToleranceMinutes,  bool acceptsNoPreference,  int? distanceMeters,  List<DateTime> closedDays,  bool goesToClient,  bool hasServices,  bool isFavorite)  $default,) {final _that = this;
switch (_that) {
case _Place():
return $default(_that.id,_that.slug,_that.name,_that.nicheNames,_that.identity,_that.photos,_that.reviewCount,_that.about,_that.address,_that.weekHours,_that.timeZone,_that.rating,_that.whatsapp,_that.instagram,_that.amenities,_that.paymentMethods,_that.freeCancelHours,_that.lateToleranceMinutes,_that.acceptsNoPreference,_that.distanceMeters,_that.closedDays,_that.goesToClient,_that.hasServices,_that.isFavorite);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String slug,  String name,  List<String> nicheNames,  PlaceIdentity identity,  List<PlacePhoto> photos,  int reviewCount,  String about,  PlaceAddress address,  List<DayHours> weekHours,  EstablishmentTimeZone timeZone,  double? rating,  String? whatsapp,  String? instagram,  List<Amenity> amenities,  List<PaymentMethod> paymentMethods,  int? freeCancelHours,  int? lateToleranceMinutes,  bool acceptsNoPreference,  int? distanceMeters,  List<DateTime> closedDays,  bool goesToClient,  bool hasServices,  bool isFavorite)?  $default,) {final _that = this;
switch (_that) {
case _Place() when $default != null:
return $default(_that.id,_that.slug,_that.name,_that.nicheNames,_that.identity,_that.photos,_that.reviewCount,_that.about,_that.address,_that.weekHours,_that.timeZone,_that.rating,_that.whatsapp,_that.instagram,_that.amenities,_that.paymentMethods,_that.freeCancelHours,_that.lateToleranceMinutes,_that.acceptsNoPreference,_that.distanceMeters,_that.closedDays,_that.goesToClient,_that.hasServices,_that.isFavorite);case _:
  return null;

}
}

}

/// @nodoc


class _Place extends Place {
  const _Place({required this.id, required this.slug, required this.name, required  List<String> nicheNames, required this.identity, required  List<PlacePhoto> photos, required this.reviewCount, required this.about, required this.address, required  List<DayHours> weekHours, required this.timeZone, this.rating, this.whatsapp, this.instagram,  List<Amenity> amenities = const <Amenity>[],  List<PaymentMethod> paymentMethods = const <PaymentMethod>[], this.freeCancelHours, this.lateToleranceMinutes, this.acceptsNoPreference = true, this.distanceMeters,  List<DateTime> closedDays = const <DateTime>[], this.goesToClient = false, this.hasServices = true, this.isFavorite = false}): _nicheNames = nicheNames,_photos = photos,_weekHours = weekHours,_amenities = amenities,_paymentMethods = paymentMethods,_closedDays = closedDays,super._();
  

@override final  String id;
/// The address of its profile: `/places/<slug>`.
@override final  String slug;
@override final  String name;
/// The types of service it offers, in the order shown.
 final  List<String> _nicheNames;
/// The types of service it offers, in the order shown.
@override List<String> get nicheNames {
  if (_nicheNames is EqualUnmodifiableListView) return _nicheNames;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_nicheNames);
}

@override final  PlaceIdentity identity;
/// The cover first, then the other photos of the space.
 final  List<PlacePhoto> _photos;
/// The cover first, then the other photos of the space.
@override List<PlacePhoto> get photos {
  if (_photos is EqualUnmodifiableListView) return _photos;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_photos);
}

@override final  int reviewCount;
/// What it says about itself, in one or two sentences.
@override final  String about;
@override final  PlaceAddress address;
/// One entry for each day of the week it has hours for.
 final  List<DayHours> _weekHours;
/// One entry for each day of the week it has hours for.
@override List<DayHours> get weekHours {
  if (_weekHours is EqualUnmodifiableListView) return _weekHours;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_weekHours);
}

@override final  EstablishmentTimeZone timeZone;
/// From 1 to 5; null while it has no reviews.
@override final  double? rating;
/// Its WhatsApp number, digits only, with the country code.
@override final  String? whatsapp;
/// Its Instagram handle, without the `@`.
@override final  String? instagram;
 final  List<Amenity> _amenities;
@override@JsonKey() List<Amenity> get amenities {
  if (_amenities is EqualUnmodifiableListView) return _amenities;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_amenities);
}

 final  List<PaymentMethod> _paymentMethods;
@override@JsonKey() List<PaymentMethod> get paymentMethods {
  if (_paymentMethods is EqualUnmodifiableListView) return _paymentMethods;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_paymentMethods);
}

/// Until how many hours before a client can cancel or reschedule.
@override final  int? freeCancelHours;
/// How many minutes late a client can arrive.
@override final  int? lateToleranceMinutes;
/// Whether the salon takes "sem preferência" on booking (spec 005); off,
/// she chooses who attends.
@override@JsonKey() final  bool acceptsNoPreference;
/// How far it is from the client, in meters; null when her location is
/// not known (Q10a), and the distance is not shown.
@override final  int? distanceMeters;
/// The local days of the next two weeks it is closed by a recess or a
/// holiday (FR-028), as dates at midnight UTC.
 final  List<DateTime> _closedDays;
/// The local days of the next two weeks it is closed by a recess or a
/// holiday (FR-028), as dates at midnight UTC.
@override@JsonKey() List<DateTime> get closedDays {
  if (_closedDays is EqualUnmodifiableListView) return _closedDays;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_closedDays);
}

/// Whether it also goes to the home of the client (Q7).
@override@JsonKey() final  bool goesToClient;
/// Whether it has a service to book now. An approved place left without
/// one opens with "sem serviços no momento" (Q9d).
@override@JsonKey() final  bool hasServices;
/// Saved by this client.
@override@JsonKey() final  bool isFavorite;

/// Create a copy of Place
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PlaceCopyWith<_Place> get copyWith => __$PlaceCopyWithImpl<_Place>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Place&&(identical(other.id, id) || other.id == id)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.name, name) || other.name == name)&&const DeepCollectionEquality().equals(other.nicheNames, _nicheNames)&&(identical(other.identity, identity) || other.identity == identity)&&const DeepCollectionEquality().equals(other.photos, _photos)&&(identical(other.reviewCount, reviewCount) || other.reviewCount == reviewCount)&&(identical(other.about, about) || other.about == about)&&(identical(other.address, address) || other.address == address)&&const DeepCollectionEquality().equals(other.weekHours, _weekHours)&&(identical(other.timeZone, timeZone) || other.timeZone == timeZone)&&(identical(other.rating, rating) || other.rating == rating)&&(identical(other.whatsapp, whatsapp) || other.whatsapp == whatsapp)&&(identical(other.instagram, instagram) || other.instagram == instagram)&&const DeepCollectionEquality().equals(other.amenities, _amenities)&&const DeepCollectionEquality().equals(other.paymentMethods, _paymentMethods)&&(identical(other.freeCancelHours, freeCancelHours) || other.freeCancelHours == freeCancelHours)&&(identical(other.lateToleranceMinutes, lateToleranceMinutes) || other.lateToleranceMinutes == lateToleranceMinutes)&&(identical(other.acceptsNoPreference, acceptsNoPreference) || other.acceptsNoPreference == acceptsNoPreference)&&(identical(other.distanceMeters, distanceMeters) || other.distanceMeters == distanceMeters)&&const DeepCollectionEquality().equals(other.closedDays, _closedDays)&&(identical(other.goesToClient, goesToClient) || other.goesToClient == goesToClient)&&(identical(other.hasServices, hasServices) || other.hasServices == hasServices)&&(identical(other.isFavorite, isFavorite) || other.isFavorite == isFavorite));
}


@override
int get hashCode {
    return Object.hashAll([runtimeType,id,slug,name,const DeepCollectionEquality().hash(_nicheNames),identity,const DeepCollectionEquality().hash(_photos),reviewCount,about,address,const DeepCollectionEquality().hash(_weekHours),timeZone,rating,whatsapp,instagram,const DeepCollectionEquality().hash(_amenities),const DeepCollectionEquality().hash(_paymentMethods),freeCancelHours,lateToleranceMinutes,acceptsNoPreference,distanceMeters,const DeepCollectionEquality().hash(_closedDays),goesToClient,hasServices,isFavorite]);
}

@override
String toString() {
    return 'Place(id: $id, slug: $slug, name: $name, nicheNames: $nicheNames, identity: $identity, photos: $photos, reviewCount: $reviewCount, about: $about, address: $address, weekHours: $weekHours, timeZone: $timeZone, rating: $rating, whatsapp: $whatsapp, instagram: $instagram, amenities: $amenities, paymentMethods: $paymentMethods, freeCancelHours: $freeCancelHours, lateToleranceMinutes: $lateToleranceMinutes, acceptsNoPreference: $acceptsNoPreference, distanceMeters: $distanceMeters, closedDays: $closedDays, goesToClient: $goesToClient, hasServices: $hasServices, isFavorite: $isFavorite)';
}


}

/// @nodoc
abstract mixin class _$PlaceCopyWith<$Res> implements $PlaceCopyWith<$Res> {
  factory _$PlaceCopyWith(_Place value, $Res Function(_Place) _then) = __$PlaceCopyWithImpl;
@override @useResult
$Res call({
 String id, String slug, String name, List<String> nicheNames, PlaceIdentity identity, List<PlacePhoto> photos, int reviewCount, String about, PlaceAddress address, List<DayHours> weekHours, EstablishmentTimeZone timeZone, double? rating, String? whatsapp, String? instagram, List<Amenity> amenities, List<PaymentMethod> paymentMethods, int? freeCancelHours, int? lateToleranceMinutes, bool acceptsNoPreference, int? distanceMeters, List<DateTime> closedDays, bool goesToClient, bool hasServices, bool isFavorite
});


@override $PlaceIdentityCopyWith<$Res> get identity;@override $PlaceAddressCopyWith<$Res> get address;

}
/// @nodoc
class __$PlaceCopyWithImpl<$Res>
    implements _$PlaceCopyWith<$Res> {
  __$PlaceCopyWithImpl(this._self, this._then);

  final _Place _self;
  final $Res Function(_Place) _then;

/// Create a copy of Place
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? slug = null,Object? name = null,Object? nicheNames = null,Object? identity = null,Object? photos = null,Object? reviewCount = null,Object? about = null,Object? address = null,Object? weekHours = null,Object? timeZone = null,Object? rating = freezed,Object? whatsapp = freezed,Object? instagram = freezed,Object? amenities = null,Object? paymentMethods = null,Object? freeCancelHours = freezed,Object? lateToleranceMinutes = freezed,Object? acceptsNoPreference = null,Object? distanceMeters = freezed,Object? closedDays = null,Object? goesToClient = null,Object? hasServices = null,Object? isFavorite = null,}) {
  return _then(_Place(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,nicheNames: null == nicheNames ? _self._nicheNames : nicheNames // ignore: cast_nullable_to_non_nullable
as List<String>,identity: null == identity ? _self.identity : identity // ignore: cast_nullable_to_non_nullable
as PlaceIdentity,photos: null == photos ? _self._photos : photos // ignore: cast_nullable_to_non_nullable
as List<PlacePhoto>,reviewCount: null == reviewCount ? _self.reviewCount : reviewCount // ignore: cast_nullable_to_non_nullable
as int,about: null == about ? _self.about : about // ignore: cast_nullable_to_non_nullable
as String,address: null == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as PlaceAddress,weekHours: null == weekHours ? _self._weekHours : weekHours // ignore: cast_nullable_to_non_nullable
as List<DayHours>,timeZone: null == timeZone ? _self.timeZone : timeZone // ignore: cast_nullable_to_non_nullable
as EstablishmentTimeZone,rating: freezed == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as double?,whatsapp: freezed == whatsapp ? _self.whatsapp : whatsapp // ignore: cast_nullable_to_non_nullable
as String?,instagram: freezed == instagram ? _self.instagram : instagram // ignore: cast_nullable_to_non_nullable
as String?,amenities: null == amenities ? _self._amenities : amenities // ignore: cast_nullable_to_non_nullable
as List<Amenity>,paymentMethods: null == paymentMethods ? _self._paymentMethods : paymentMethods // ignore: cast_nullable_to_non_nullable
as List<PaymentMethod>,freeCancelHours: freezed == freeCancelHours ? _self.freeCancelHours : freeCancelHours // ignore: cast_nullable_to_non_nullable
as int?,lateToleranceMinutes: freezed == lateToleranceMinutes ? _self.lateToleranceMinutes : lateToleranceMinutes // ignore: cast_nullable_to_non_nullable
as int?,acceptsNoPreference: null == acceptsNoPreference ? _self.acceptsNoPreference : acceptsNoPreference // ignore: cast_nullable_to_non_nullable
as bool,distanceMeters: freezed == distanceMeters ? _self.distanceMeters : distanceMeters // ignore: cast_nullable_to_non_nullable
as int?,closedDays: null == closedDays ? _self._closedDays : closedDays // ignore: cast_nullable_to_non_nullable
as List<DateTime>,goesToClient: null == goesToClient ? _self.goesToClient : goesToClient // ignore: cast_nullable_to_non_nullable
as bool,hasServices: null == hasServices ? _self.hasServices : hasServices // ignore: cast_nullable_to_non_nullable
as bool,isFavorite: null == isFavorite ? _self.isFavorite : isFavorite // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of Place
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PlaceIdentityCopyWith<$Res> get identity {
  
  return $PlaceIdentityCopyWith<$Res>(_self.identity, (value) {
    return _then(_self.copyWith(identity: value));
  });
}/// Create a copy of Place
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PlaceAddressCopyWith<$Res> get address {
  
  return $PlaceAddressCopyWith<$Res>(_self.address, (value) {
    return _then(_self.copyWith(address: value));
  });
}
}

// dart format on
