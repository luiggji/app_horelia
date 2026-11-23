// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'professional.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PortfolioItem {

 String get id;/// An asset path or a URL.
 String get imageRef;/// What was done: "Penteado meio preso".
 String get title;/// The same in one word, over the small photo: "Penteado".
 String? get tag;/// What the photo shows, for screen readers.
 String? get description;/// A larger version for the full screen; [imageRef] when null.
 String? get largeImageRef;/// The service of the place this work is.
 String? get serviceId;
/// Create a copy of PortfolioItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PortfolioItemCopyWith<PortfolioItem> get copyWith => _$PortfolioItemCopyWithImpl<PortfolioItem>(this as PortfolioItem, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PortfolioItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PortfolioItem&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.imageRef, _this.imageRef) || other.imageRef == _this.imageRef)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.tag, _this.tag) || other.tag == _this.tag)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.largeImageRef, _this.largeImageRef) || other.largeImageRef == _this.largeImageRef)&&(identical(other.serviceId, _this.serviceId) || other.serviceId == _this.serviceId));
}


@override
int get hashCode {
  final _this = this as PortfolioItem;
  return Object.hash(runtimeType,_this.id,_this.imageRef,_this.title,_this.tag,_this.description,_this.largeImageRef,_this.serviceId);
}

@override
String toString() {
  final _this = this as PortfolioItem;
  return 'PortfolioItem(id: ${_this.id}, imageRef: ${_this.imageRef}, title: ${_this.title}, tag: ${_this.tag}, description: ${_this.description}, largeImageRef: ${_this.largeImageRef}, serviceId: ${_this.serviceId})';
}


}

/// @nodoc
abstract mixin class $PortfolioItemCopyWith<$Res>  {
  factory $PortfolioItemCopyWith(PortfolioItem value, $Res Function(PortfolioItem) _then) = _$PortfolioItemCopyWithImpl;
@useResult
$Res call({
 String id, String imageRef, String title, String? tag, String? description, String? largeImageRef, String? serviceId
});




}
/// @nodoc
class _$PortfolioItemCopyWithImpl<$Res>
    implements $PortfolioItemCopyWith<$Res> {
  _$PortfolioItemCopyWithImpl(this._self, this._then);

  final PortfolioItem _self;
  final $Res Function(PortfolioItem) _then;

/// Create a copy of PortfolioItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? imageRef = null,Object? title = null,Object? tag = freezed,Object? description = freezed,Object? largeImageRef = freezed,Object? serviceId = freezed,}) {
  return _then(PortfolioItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,imageRef: null == imageRef ? _self.imageRef : imageRef // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,tag: freezed == tag ? _self.tag : tag // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,largeImageRef: freezed == largeImageRef ? _self.largeImageRef : largeImageRef // ignore: cast_nullable_to_non_nullable
as String?,serviceId: freezed == serviceId ? _self.serviceId : serviceId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [PortfolioItem].
extension PortfolioItemPatterns on PortfolioItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PortfolioItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PortfolioItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PortfolioItem value)  $default,){
final _that = this;
switch (_that) {
case _PortfolioItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PortfolioItem value)?  $default,){
final _that = this;
switch (_that) {
case _PortfolioItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String imageRef,  String title,  String? tag,  String? description,  String? largeImageRef,  String? serviceId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PortfolioItem() when $default != null:
return $default(_that.id,_that.imageRef,_that.title,_that.tag,_that.description,_that.largeImageRef,_that.serviceId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String imageRef,  String title,  String? tag,  String? description,  String? largeImageRef,  String? serviceId)  $default,) {final _that = this;
switch (_that) {
case _PortfolioItem():
return $default(_that.id,_that.imageRef,_that.title,_that.tag,_that.description,_that.largeImageRef,_that.serviceId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String imageRef,  String title,  String? tag,  String? description,  String? largeImageRef,  String? serviceId)?  $default,) {final _that = this;
switch (_that) {
case _PortfolioItem() when $default != null:
return $default(_that.id,_that.imageRef,_that.title,_that.tag,_that.description,_that.largeImageRef,_that.serviceId);case _:
  return null;

}
}

}

/// @nodoc


class _PortfolioItem implements PortfolioItem {
  const _PortfolioItem({required this.id, required this.imageRef, required this.title, this.tag, this.description, this.largeImageRef, this.serviceId});
  

@override final  String id;
/// An asset path or a URL.
@override final  String imageRef;
/// What was done: "Penteado meio preso".
@override final  String title;
/// The same in one word, over the small photo: "Penteado".
@override final  String? tag;
/// What the photo shows, for screen readers.
@override final  String? description;
/// A larger version for the full screen; [imageRef] when null.
@override final  String? largeImageRef;
/// The service of the place this work is.
@override final  String? serviceId;

/// Create a copy of PortfolioItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PortfolioItemCopyWith<_PortfolioItem> get copyWith => __$PortfolioItemCopyWithImpl<_PortfolioItem>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PortfolioItem&&(identical(other.id, id) || other.id == id)&&(identical(other.imageRef, imageRef) || other.imageRef == imageRef)&&(identical(other.title, title) || other.title == title)&&(identical(other.tag, tag) || other.tag == tag)&&(identical(other.description, description) || other.description == description)&&(identical(other.largeImageRef, largeImageRef) || other.largeImageRef == largeImageRef)&&(identical(other.serviceId, serviceId) || other.serviceId == serviceId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,imageRef,title,tag,description,largeImageRef,serviceId);
}

@override
String toString() {
    return 'PortfolioItem(id: $id, imageRef: $imageRef, title: $title, tag: $tag, description: $description, largeImageRef: $largeImageRef, serviceId: $serviceId)';
}


}

/// @nodoc
abstract mixin class _$PortfolioItemCopyWith<$Res> implements $PortfolioItemCopyWith<$Res> {
  factory _$PortfolioItemCopyWith(_PortfolioItem value, $Res Function(_PortfolioItem) _then) = __$PortfolioItemCopyWithImpl;
@override @useResult
$Res call({
 String id, String imageRef, String title, String? tag, String? description, String? largeImageRef, String? serviceId
});




}
/// @nodoc
class __$PortfolioItemCopyWithImpl<$Res>
    implements _$PortfolioItemCopyWith<$Res> {
  __$PortfolioItemCopyWithImpl(this._self, this._then);

  final _PortfolioItem _self;
  final $Res Function(_PortfolioItem) _then;

/// Create a copy of PortfolioItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? imageRef = null,Object? title = null,Object? tag = freezed,Object? description = freezed,Object? largeImageRef = freezed,Object? serviceId = freezed,}) {
  return _then(_PortfolioItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,imageRef: null == imageRef ? _self.imageRef : imageRef // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,tag: freezed == tag ? _self.tag : tag // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,largeImageRef: freezed == largeImageRef ? _self.largeImageRef : largeImageRef // ignore: cast_nullable_to_non_nullable
as String?,serviceId: freezed == serviceId ? _self.serviceId : serviceId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$Professional {

 String get id; String get placeId; String get name;/// What she does, in short: "Cabeleireira · cor e cachos".
 String get role; String get bio;/// The services of the place she does.
 List<String> get serviceIds;/// The longer version of [role] for her own page; [role] when null.
 String? get fullRole;/// An asset path or a URL; null while she has no photo.
 String? get photoRef; List<PortfolioItem> get portfolio;/// Her next free time, in the zone of the place; null when her agenda
/// is full.
 ZonedDateTime? get nextFreeSlot;
/// Create a copy of Professional
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProfessionalCopyWith<Professional> get copyWith => _$ProfessionalCopyWithImpl<Professional>(this as Professional, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Professional;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Professional&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.placeId, _this.placeId) || other.placeId == _this.placeId)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.role, _this.role) || other.role == _this.role)&&(identical(other.bio, _this.bio) || other.bio == _this.bio)&&const DeepCollectionEquality().equals(other.serviceIds, _this.serviceIds)&&(identical(other.fullRole, _this.fullRole) || other.fullRole == _this.fullRole)&&(identical(other.photoRef, _this.photoRef) || other.photoRef == _this.photoRef)&&const DeepCollectionEquality().equals(other.portfolio, _this.portfolio)&&(identical(other.nextFreeSlot, _this.nextFreeSlot) || other.nextFreeSlot == _this.nextFreeSlot));
}


@override
int get hashCode {
  final _this = this as Professional;
  return Object.hash(runtimeType,_this.id,_this.placeId,_this.name,_this.role,_this.bio,const DeepCollectionEquality().hash(_this.serviceIds),_this.fullRole,_this.photoRef,const DeepCollectionEquality().hash(_this.portfolio),_this.nextFreeSlot);
}

@override
String toString() {
  final _this = this as Professional;
  return 'Professional(id: ${_this.id}, placeId: ${_this.placeId}, name: ${_this.name}, role: ${_this.role}, bio: ${_this.bio}, serviceIds: ${_this.serviceIds}, fullRole: ${_this.fullRole}, photoRef: ${_this.photoRef}, portfolio: ${_this.portfolio}, nextFreeSlot: ${_this.nextFreeSlot})';
}


}

/// @nodoc
abstract mixin class $ProfessionalCopyWith<$Res>  {
  factory $ProfessionalCopyWith(Professional value, $Res Function(Professional) _then) = _$ProfessionalCopyWithImpl;
@useResult
$Res call({
 String id, String placeId, String name, String role, String bio, List<String> serviceIds, String? fullRole, String? photoRef, List<PortfolioItem> portfolio, ZonedDateTime? nextFreeSlot
});




}
/// @nodoc
class _$ProfessionalCopyWithImpl<$Res>
    implements $ProfessionalCopyWith<$Res> {
  _$ProfessionalCopyWithImpl(this._self, this._then);

  final Professional _self;
  final $Res Function(Professional) _then;

/// Create a copy of Professional
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? placeId = null,Object? name = null,Object? role = null,Object? bio = null,Object? serviceIds = null,Object? fullRole = freezed,Object? photoRef = freezed,Object? portfolio = null,Object? nextFreeSlot = freezed,}) {
  return _then(Professional(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,placeId: null == placeId ? _self.placeId : placeId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as String,bio: null == bio ? _self.bio : bio // ignore: cast_nullable_to_non_nullable
as String,serviceIds: null == serviceIds ? _self.serviceIds : serviceIds // ignore: cast_nullable_to_non_nullable
as List<String>,fullRole: freezed == fullRole ? _self.fullRole : fullRole // ignore: cast_nullable_to_non_nullable
as String?,photoRef: freezed == photoRef ? _self.photoRef : photoRef // ignore: cast_nullable_to_non_nullable
as String?,portfolio: null == portfolio ? _self.portfolio : portfolio // ignore: cast_nullable_to_non_nullable
as List<PortfolioItem>,nextFreeSlot: freezed == nextFreeSlot ? _self.nextFreeSlot : nextFreeSlot // ignore: cast_nullable_to_non_nullable
as ZonedDateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [Professional].
extension ProfessionalPatterns on Professional {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Professional value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Professional() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Professional value)  $default,){
final _that = this;
switch (_that) {
case _Professional():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Professional value)?  $default,){
final _that = this;
switch (_that) {
case _Professional() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String placeId,  String name,  String role,  String bio,  List<String> serviceIds,  String? fullRole,  String? photoRef,  List<PortfolioItem> portfolio,  ZonedDateTime? nextFreeSlot)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Professional() when $default != null:
return $default(_that.id,_that.placeId,_that.name,_that.role,_that.bio,_that.serviceIds,_that.fullRole,_that.photoRef,_that.portfolio,_that.nextFreeSlot);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String placeId,  String name,  String role,  String bio,  List<String> serviceIds,  String? fullRole,  String? photoRef,  List<PortfolioItem> portfolio,  ZonedDateTime? nextFreeSlot)  $default,) {final _that = this;
switch (_that) {
case _Professional():
return $default(_that.id,_that.placeId,_that.name,_that.role,_that.bio,_that.serviceIds,_that.fullRole,_that.photoRef,_that.portfolio,_that.nextFreeSlot);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String placeId,  String name,  String role,  String bio,  List<String> serviceIds,  String? fullRole,  String? photoRef,  List<PortfolioItem> portfolio,  ZonedDateTime? nextFreeSlot)?  $default,) {final _that = this;
switch (_that) {
case _Professional() when $default != null:
return $default(_that.id,_that.placeId,_that.name,_that.role,_that.bio,_that.serviceIds,_that.fullRole,_that.photoRef,_that.portfolio,_that.nextFreeSlot);case _:
  return null;

}
}

}

/// @nodoc


class _Professional extends Professional {
  const _Professional({required this.id, required this.placeId, required this.name, required this.role, required this.bio, required  List<String> serviceIds, this.fullRole, this.photoRef,  List<PortfolioItem> portfolio = const <PortfolioItem>[], this.nextFreeSlot}): _serviceIds = serviceIds,_portfolio = portfolio,super._();
  

@override final  String id;
@override final  String placeId;
@override final  String name;
/// What she does, in short: "Cabeleireira · cor e cachos".
@override final  String role;
@override final  String bio;
/// The services of the place she does.
 final  List<String> _serviceIds;
/// The services of the place she does.
@override List<String> get serviceIds {
  if (_serviceIds is EqualUnmodifiableListView) return _serviceIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_serviceIds);
}

/// The longer version of [role] for her own page; [role] when null.
@override final  String? fullRole;
/// An asset path or a URL; null while she has no photo.
@override final  String? photoRef;
 final  List<PortfolioItem> _portfolio;
@override@JsonKey() List<PortfolioItem> get portfolio {
  if (_portfolio is EqualUnmodifiableListView) return _portfolio;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_portfolio);
}

/// Her next free time, in the zone of the place; null when her agenda
/// is full.
@override final  ZonedDateTime? nextFreeSlot;

/// Create a copy of Professional
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProfessionalCopyWith<_Professional> get copyWith => __$ProfessionalCopyWithImpl<_Professional>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Professional&&(identical(other.id, id) || other.id == id)&&(identical(other.placeId, placeId) || other.placeId == placeId)&&(identical(other.name, name) || other.name == name)&&(identical(other.role, role) || other.role == role)&&(identical(other.bio, bio) || other.bio == bio)&&const DeepCollectionEquality().equals(other.serviceIds, _serviceIds)&&(identical(other.fullRole, fullRole) || other.fullRole == fullRole)&&(identical(other.photoRef, photoRef) || other.photoRef == photoRef)&&const DeepCollectionEquality().equals(other.portfolio, _portfolio)&&(identical(other.nextFreeSlot, nextFreeSlot) || other.nextFreeSlot == nextFreeSlot));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,placeId,name,role,bio,const DeepCollectionEquality().hash(_serviceIds),fullRole,photoRef,const DeepCollectionEquality().hash(_portfolio),nextFreeSlot);
}

@override
String toString() {
    return 'Professional(id: $id, placeId: $placeId, name: $name, role: $role, bio: $bio, serviceIds: $serviceIds, fullRole: $fullRole, photoRef: $photoRef, portfolio: $portfolio, nextFreeSlot: $nextFreeSlot)';
}


}

/// @nodoc
abstract mixin class _$ProfessionalCopyWith<$Res> implements $ProfessionalCopyWith<$Res> {
  factory _$ProfessionalCopyWith(_Professional value, $Res Function(_Professional) _then) = __$ProfessionalCopyWithImpl;
@override @useResult
$Res call({
 String id, String placeId, String name, String role, String bio, List<String> serviceIds, String? fullRole, String? photoRef, List<PortfolioItem> portfolio, ZonedDateTime? nextFreeSlot
});




}
/// @nodoc
class __$ProfessionalCopyWithImpl<$Res>
    implements _$ProfessionalCopyWith<$Res> {
  __$ProfessionalCopyWithImpl(this._self, this._then);

  final _Professional _self;
  final $Res Function(_Professional) _then;

/// Create a copy of Professional
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? placeId = null,Object? name = null,Object? role = null,Object? bio = null,Object? serviceIds = null,Object? fullRole = freezed,Object? photoRef = freezed,Object? portfolio = null,Object? nextFreeSlot = freezed,}) {
  return _then(_Professional(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,placeId: null == placeId ? _self.placeId : placeId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as String,bio: null == bio ? _self.bio : bio // ignore: cast_nullable_to_non_nullable
as String,serviceIds: null == serviceIds ? _self._serviceIds : serviceIds // ignore: cast_nullable_to_non_nullable
as List<String>,fullRole: freezed == fullRole ? _self.fullRole : fullRole // ignore: cast_nullable_to_non_nullable
as String?,photoRef: freezed == photoRef ? _self.photoRef : photoRef // ignore: cast_nullable_to_non_nullable
as String?,portfolio: null == portfolio ? _self._portfolio : portfolio // ignore: cast_nullable_to_non_nullable
as List<PortfolioItem>,nextFreeSlot: freezed == nextFreeSlot ? _self.nextFreeSlot : nextFreeSlot // ignore: cast_nullable_to_non_nullable
as ZonedDateTime?,
  ));
}


}

// dart format on
