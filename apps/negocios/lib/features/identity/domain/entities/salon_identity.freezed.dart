// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'salon_identity.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$IdentityDraft {

/// `#RRGGBB`, upper case.
 String? get accentColor; String get tagline; String get initials; String get description; String get instagramHandle; Set<Amenity> get amenities; Set<PaymentMethod> get paymentMethods;
/// Create a copy of IdentityDraft
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$IdentityDraftCopyWith<IdentityDraft> get copyWith => _$IdentityDraftCopyWithImpl<IdentityDraft>(this as IdentityDraft, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as IdentityDraft;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is IdentityDraft&&(identical(other.accentColor, _this.accentColor) || other.accentColor == _this.accentColor)&&(identical(other.tagline, _this.tagline) || other.tagline == _this.tagline)&&(identical(other.initials, _this.initials) || other.initials == _this.initials)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.instagramHandle, _this.instagramHandle) || other.instagramHandle == _this.instagramHandle)&&const DeepCollectionEquality().equals(other.amenities, _this.amenities)&&const DeepCollectionEquality().equals(other.paymentMethods, _this.paymentMethods));
}


@override
int get hashCode {
  final _this = this as IdentityDraft;
  return Object.hash(runtimeType,_this.accentColor,_this.tagline,_this.initials,_this.description,_this.instagramHandle,const DeepCollectionEquality().hash(_this.amenities),const DeepCollectionEquality().hash(_this.paymentMethods));
}

@override
String toString() {
  final _this = this as IdentityDraft;
  return 'IdentityDraft(accentColor: ${_this.accentColor}, tagline: ${_this.tagline}, initials: ${_this.initials}, description: ${_this.description}, instagramHandle: ${_this.instagramHandle}, amenities: ${_this.amenities}, paymentMethods: ${_this.paymentMethods})';
}


}

/// @nodoc
abstract mixin class $IdentityDraftCopyWith<$Res>  {
  factory $IdentityDraftCopyWith(IdentityDraft value, $Res Function(IdentityDraft) _then) = _$IdentityDraftCopyWithImpl;
@useResult
$Res call({
 String? accentColor, String tagline, String initials, String description, String instagramHandle, Set<Amenity> amenities, Set<PaymentMethod> paymentMethods
});




}
/// @nodoc
class _$IdentityDraftCopyWithImpl<$Res>
    implements $IdentityDraftCopyWith<$Res> {
  _$IdentityDraftCopyWithImpl(this._self, this._then);

  final IdentityDraft _self;
  final $Res Function(IdentityDraft) _then;

/// Create a copy of IdentityDraft
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? accentColor = freezed,Object? tagline = null,Object? initials = null,Object? description = null,Object? instagramHandle = null,Object? amenities = null,Object? paymentMethods = null,}) {
  return _then(IdentityDraft(
accentColor: freezed == accentColor ? _self.accentColor : accentColor // ignore: cast_nullable_to_non_nullable
as String?,tagline: null == tagline ? _self.tagline : tagline // ignore: cast_nullable_to_non_nullable
as String,initials: null == initials ? _self.initials : initials // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,instagramHandle: null == instagramHandle ? _self.instagramHandle : instagramHandle // ignore: cast_nullable_to_non_nullable
as String,amenities: null == amenities ? _self.amenities : amenities // ignore: cast_nullable_to_non_nullable
as Set<Amenity>,paymentMethods: null == paymentMethods ? _self.paymentMethods : paymentMethods // ignore: cast_nullable_to_non_nullable
as Set<PaymentMethod>,
  ));
}

}


/// Adds pattern-matching-related methods to [IdentityDraft].
extension IdentityDraftPatterns on IdentityDraft {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _IdentityDraft value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _IdentityDraft() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _IdentityDraft value)  $default,){
final _that = this;
switch (_that) {
case _IdentityDraft():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _IdentityDraft value)?  $default,){
final _that = this;
switch (_that) {
case _IdentityDraft() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? accentColor,  String tagline,  String initials,  String description,  String instagramHandle,  Set<Amenity> amenities,  Set<PaymentMethod> paymentMethods)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _IdentityDraft() when $default != null:
return $default(_that.accentColor,_that.tagline,_that.initials,_that.description,_that.instagramHandle,_that.amenities,_that.paymentMethods);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? accentColor,  String tagline,  String initials,  String description,  String instagramHandle,  Set<Amenity> amenities,  Set<PaymentMethod> paymentMethods)  $default,) {final _that = this;
switch (_that) {
case _IdentityDraft():
return $default(_that.accentColor,_that.tagline,_that.initials,_that.description,_that.instagramHandle,_that.amenities,_that.paymentMethods);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? accentColor,  String tagline,  String initials,  String description,  String instagramHandle,  Set<Amenity> amenities,  Set<PaymentMethod> paymentMethods)?  $default,) {final _that = this;
switch (_that) {
case _IdentityDraft() when $default != null:
return $default(_that.accentColor,_that.tagline,_that.initials,_that.description,_that.instagramHandle,_that.amenities,_that.paymentMethods);case _:
  return null;

}
}

}

/// @nodoc


class _IdentityDraft extends IdentityDraft {
  const _IdentityDraft({this.accentColor, this.tagline = '', this.initials = '', this.description = '', this.instagramHandle = '',  Set<Amenity> amenities = const {},  Set<PaymentMethod> paymentMethods = const {}}): _amenities = amenities,_paymentMethods = paymentMethods,super._();
  

/// `#RRGGBB`, upper case.
@override final  String? accentColor;
@override@JsonKey() final  String tagline;
@override@JsonKey() final  String initials;
@override@JsonKey() final  String description;
@override@JsonKey() final  String instagramHandle;
 final  Set<Amenity> _amenities;
@override@JsonKey() Set<Amenity> get amenities {
  if (_amenities is EqualUnmodifiableSetView) return _amenities;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_amenities);
}

 final  Set<PaymentMethod> _paymentMethods;
@override@JsonKey() Set<PaymentMethod> get paymentMethods {
  if (_paymentMethods is EqualUnmodifiableSetView) return _paymentMethods;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_paymentMethods);
}


/// Create a copy of IdentityDraft
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$IdentityDraftCopyWith<_IdentityDraft> get copyWith => __$IdentityDraftCopyWithImpl<_IdentityDraft>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _IdentityDraft&&(identical(other.accentColor, accentColor) || other.accentColor == accentColor)&&(identical(other.tagline, tagline) || other.tagline == tagline)&&(identical(other.initials, initials) || other.initials == initials)&&(identical(other.description, description) || other.description == description)&&(identical(other.instagramHandle, instagramHandle) || other.instagramHandle == instagramHandle)&&const DeepCollectionEquality().equals(other.amenities, _amenities)&&const DeepCollectionEquality().equals(other.paymentMethods, _paymentMethods));
}


@override
int get hashCode {
    return Object.hash(runtimeType,accentColor,tagline,initials,description,instagramHandle,const DeepCollectionEquality().hash(_amenities),const DeepCollectionEquality().hash(_paymentMethods));
}

@override
String toString() {
    return 'IdentityDraft(accentColor: $accentColor, tagline: $tagline, initials: $initials, description: $description, instagramHandle: $instagramHandle, amenities: $amenities, paymentMethods: $paymentMethods)';
}


}

/// @nodoc
abstract mixin class _$IdentityDraftCopyWith<$Res> implements $IdentityDraftCopyWith<$Res> {
  factory _$IdentityDraftCopyWith(_IdentityDraft value, $Res Function(_IdentityDraft) _then) = __$IdentityDraftCopyWithImpl;
@override @useResult
$Res call({
 String? accentColor, String tagline, String initials, String description, String instagramHandle, Set<Amenity> amenities, Set<PaymentMethod> paymentMethods
});




}
/// @nodoc
class __$IdentityDraftCopyWithImpl<$Res>
    implements _$IdentityDraftCopyWith<$Res> {
  __$IdentityDraftCopyWithImpl(this._self, this._then);

  final _IdentityDraft _self;
  final $Res Function(_IdentityDraft) _then;

/// Create a copy of IdentityDraft
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? accentColor = freezed,Object? tagline = null,Object? initials = null,Object? description = null,Object? instagramHandle = null,Object? amenities = null,Object? paymentMethods = null,}) {
  return _then(_IdentityDraft(
accentColor: freezed == accentColor ? _self.accentColor : accentColor // ignore: cast_nullable_to_non_nullable
as String?,tagline: null == tagline ? _self.tagline : tagline // ignore: cast_nullable_to_non_nullable
as String,initials: null == initials ? _self.initials : initials // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,instagramHandle: null == instagramHandle ? _self.instagramHandle : instagramHandle // ignore: cast_nullable_to_non_nullable
as String,amenities: null == amenities ? _self._amenities : amenities // ignore: cast_nullable_to_non_nullable
as Set<Amenity>,paymentMethods: null == paymentMethods ? _self._paymentMethods : paymentMethods // ignore: cast_nullable_to_non_nullable
as Set<PaymentMethod>,
  ));
}


}

/// @nodoc
mixin _$SalonIdentity {

 bool get canEdit; String get name; IdentityDraft get saved;/// The initials the database would use when hers are blank.
 String? get suggestedInitials; CatalogPhoto? get logo; CatalogPhoto? get cover; List<CatalogPhoto> get gallery; PhotoLimits get limits;
/// Create a copy of SalonIdentity
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SalonIdentityCopyWith<SalonIdentity> get copyWith => _$SalonIdentityCopyWithImpl<SalonIdentity>(this as SalonIdentity, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SalonIdentity;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SalonIdentity&&(identical(other.canEdit, _this.canEdit) || other.canEdit == _this.canEdit)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.saved, _this.saved) || other.saved == _this.saved)&&(identical(other.suggestedInitials, _this.suggestedInitials) || other.suggestedInitials == _this.suggestedInitials)&&(identical(other.logo, _this.logo) || other.logo == _this.logo)&&(identical(other.cover, _this.cover) || other.cover == _this.cover)&&const DeepCollectionEquality().equals(other.gallery, _this.gallery)&&(identical(other.limits, _this.limits) || other.limits == _this.limits));
}


@override
int get hashCode {
  final _this = this as SalonIdentity;
  return Object.hash(runtimeType,_this.canEdit,_this.name,_this.saved,_this.suggestedInitials,_this.logo,_this.cover,const DeepCollectionEquality().hash(_this.gallery),_this.limits);
}

@override
String toString() {
  final _this = this as SalonIdentity;
  return 'SalonIdentity(canEdit: ${_this.canEdit}, name: ${_this.name}, saved: ${_this.saved}, suggestedInitials: ${_this.suggestedInitials}, logo: ${_this.logo}, cover: ${_this.cover}, gallery: ${_this.gallery}, limits: ${_this.limits})';
}


}

/// @nodoc
abstract mixin class $SalonIdentityCopyWith<$Res>  {
  factory $SalonIdentityCopyWith(SalonIdentity value, $Res Function(SalonIdentity) _then) = _$SalonIdentityCopyWithImpl;
@useResult
$Res call({
 bool canEdit, String name, IdentityDraft saved, String? suggestedInitials, CatalogPhoto? logo, CatalogPhoto? cover, List<CatalogPhoto> gallery, PhotoLimits limits
});


$IdentityDraftCopyWith<$Res> get saved;$CatalogPhotoCopyWith<$Res>? get logo;$CatalogPhotoCopyWith<$Res>? get cover;$PhotoLimitsCopyWith<$Res> get limits;

}
/// @nodoc
class _$SalonIdentityCopyWithImpl<$Res>
    implements $SalonIdentityCopyWith<$Res> {
  _$SalonIdentityCopyWithImpl(this._self, this._then);

  final SalonIdentity _self;
  final $Res Function(SalonIdentity) _then;

/// Create a copy of SalonIdentity
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? canEdit = null,Object? name = null,Object? saved = null,Object? suggestedInitials = freezed,Object? logo = freezed,Object? cover = freezed,Object? gallery = null,Object? limits = null,}) {
  return _then(SalonIdentity(
canEdit: null == canEdit ? _self.canEdit : canEdit // ignore: cast_nullable_to_non_nullable
as bool,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,saved: null == saved ? _self.saved : saved // ignore: cast_nullable_to_non_nullable
as IdentityDraft,suggestedInitials: freezed == suggestedInitials ? _self.suggestedInitials : suggestedInitials // ignore: cast_nullable_to_non_nullable
as String?,logo: freezed == logo ? _self.logo : logo // ignore: cast_nullable_to_non_nullable
as CatalogPhoto?,cover: freezed == cover ? _self.cover : cover // ignore: cast_nullable_to_non_nullable
as CatalogPhoto?,gallery: null == gallery ? _self.gallery : gallery // ignore: cast_nullable_to_non_nullable
as List<CatalogPhoto>,limits: null == limits ? _self.limits : limits // ignore: cast_nullable_to_non_nullable
as PhotoLimits,
  ));
}
/// Create a copy of SalonIdentity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$IdentityDraftCopyWith<$Res> get saved {
  
  return $IdentityDraftCopyWith<$Res>(_self.saved, (value) {
    return _then(_self.copyWith(saved: value));
  });
}/// Create a copy of SalonIdentity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CatalogPhotoCopyWith<$Res>? get logo {
    if (_self.logo == null) {
    return null;
  }

  return $CatalogPhotoCopyWith<$Res>(_self.logo!, (value) {
    return _then(_self.copyWith(logo: value));
  });
}/// Create a copy of SalonIdentity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CatalogPhotoCopyWith<$Res>? get cover {
    if (_self.cover == null) {
    return null;
  }

  return $CatalogPhotoCopyWith<$Res>(_self.cover!, (value) {
    return _then(_self.copyWith(cover: value));
  });
}/// Create a copy of SalonIdentity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PhotoLimitsCopyWith<$Res> get limits {
  
  return $PhotoLimitsCopyWith<$Res>(_self.limits, (value) {
    return _then(_self.copyWith(limits: value));
  });
}
}


/// Adds pattern-matching-related methods to [SalonIdentity].
extension SalonIdentityPatterns on SalonIdentity {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SalonIdentity value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SalonIdentity() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SalonIdentity value)  $default,){
final _that = this;
switch (_that) {
case _SalonIdentity():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SalonIdentity value)?  $default,){
final _that = this;
switch (_that) {
case _SalonIdentity() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool canEdit,  String name,  IdentityDraft saved,  String? suggestedInitials,  CatalogPhoto? logo,  CatalogPhoto? cover,  List<CatalogPhoto> gallery,  PhotoLimits limits)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SalonIdentity() when $default != null:
return $default(_that.canEdit,_that.name,_that.saved,_that.suggestedInitials,_that.logo,_that.cover,_that.gallery,_that.limits);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool canEdit,  String name,  IdentityDraft saved,  String? suggestedInitials,  CatalogPhoto? logo,  CatalogPhoto? cover,  List<CatalogPhoto> gallery,  PhotoLimits limits)  $default,) {final _that = this;
switch (_that) {
case _SalonIdentity():
return $default(_that.canEdit,_that.name,_that.saved,_that.suggestedInitials,_that.logo,_that.cover,_that.gallery,_that.limits);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool canEdit,  String name,  IdentityDraft saved,  String? suggestedInitials,  CatalogPhoto? logo,  CatalogPhoto? cover,  List<CatalogPhoto> gallery,  PhotoLimits limits)?  $default,) {final _that = this;
switch (_that) {
case _SalonIdentity() when $default != null:
return $default(_that.canEdit,_that.name,_that.saved,_that.suggestedInitials,_that.logo,_that.cover,_that.gallery,_that.limits);case _:
  return null;

}
}

}

/// @nodoc


class _SalonIdentity extends SalonIdentity {
  const _SalonIdentity({required this.canEdit, required this.name, required this.saved, this.suggestedInitials, this.logo, this.cover,  List<CatalogPhoto> gallery = const [], this.limits = const PhotoLimits()}): _gallery = gallery,super._();
  

@override final  bool canEdit;
@override final  String name;
@override final  IdentityDraft saved;
/// The initials the database would use when hers are blank.
@override final  String? suggestedInitials;
@override final  CatalogPhoto? logo;
@override final  CatalogPhoto? cover;
 final  List<CatalogPhoto> _gallery;
@override@JsonKey() List<CatalogPhoto> get gallery {
  if (_gallery is EqualUnmodifiableListView) return _gallery;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_gallery);
}

@override@JsonKey() final  PhotoLimits limits;

/// Create a copy of SalonIdentity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SalonIdentityCopyWith<_SalonIdentity> get copyWith => __$SalonIdentityCopyWithImpl<_SalonIdentity>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SalonIdentity&&(identical(other.canEdit, canEdit) || other.canEdit == canEdit)&&(identical(other.name, name) || other.name == name)&&(identical(other.saved, saved) || other.saved == saved)&&(identical(other.suggestedInitials, suggestedInitials) || other.suggestedInitials == suggestedInitials)&&(identical(other.logo, logo) || other.logo == logo)&&(identical(other.cover, cover) || other.cover == cover)&&const DeepCollectionEquality().equals(other.gallery, _gallery)&&(identical(other.limits, limits) || other.limits == limits));
}


@override
int get hashCode {
    return Object.hash(runtimeType,canEdit,name,saved,suggestedInitials,logo,cover,const DeepCollectionEquality().hash(_gallery),limits);
}

@override
String toString() {
    return 'SalonIdentity(canEdit: $canEdit, name: $name, saved: $saved, suggestedInitials: $suggestedInitials, logo: $logo, cover: $cover, gallery: $gallery, limits: $limits)';
}


}

/// @nodoc
abstract mixin class _$SalonIdentityCopyWith<$Res> implements $SalonIdentityCopyWith<$Res> {
  factory _$SalonIdentityCopyWith(_SalonIdentity value, $Res Function(_SalonIdentity) _then) = __$SalonIdentityCopyWithImpl;
@override @useResult
$Res call({
 bool canEdit, String name, IdentityDraft saved, String? suggestedInitials, CatalogPhoto? logo, CatalogPhoto? cover, List<CatalogPhoto> gallery, PhotoLimits limits
});


@override $IdentityDraftCopyWith<$Res> get saved;@override $CatalogPhotoCopyWith<$Res>? get logo;@override $CatalogPhotoCopyWith<$Res>? get cover;@override $PhotoLimitsCopyWith<$Res> get limits;

}
/// @nodoc
class __$SalonIdentityCopyWithImpl<$Res>
    implements _$SalonIdentityCopyWith<$Res> {
  __$SalonIdentityCopyWithImpl(this._self, this._then);

  final _SalonIdentity _self;
  final $Res Function(_SalonIdentity) _then;

/// Create a copy of SalonIdentity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? canEdit = null,Object? name = null,Object? saved = null,Object? suggestedInitials = freezed,Object? logo = freezed,Object? cover = freezed,Object? gallery = null,Object? limits = null,}) {
  return _then(_SalonIdentity(
canEdit: null == canEdit ? _self.canEdit : canEdit // ignore: cast_nullable_to_non_nullable
as bool,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,saved: null == saved ? _self.saved : saved // ignore: cast_nullable_to_non_nullable
as IdentityDraft,suggestedInitials: freezed == suggestedInitials ? _self.suggestedInitials : suggestedInitials // ignore: cast_nullable_to_non_nullable
as String?,logo: freezed == logo ? _self.logo : logo // ignore: cast_nullable_to_non_nullable
as CatalogPhoto?,cover: freezed == cover ? _self.cover : cover // ignore: cast_nullable_to_non_nullable
as CatalogPhoto?,gallery: null == gallery ? _self._gallery : gallery // ignore: cast_nullable_to_non_nullable
as List<CatalogPhoto>,limits: null == limits ? _self.limits : limits // ignore: cast_nullable_to_non_nullable
as PhotoLimits,
  ));
}

/// Create a copy of SalonIdentity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$IdentityDraftCopyWith<$Res> get saved {
  
  return $IdentityDraftCopyWith<$Res>(_self.saved, (value) {
    return _then(_self.copyWith(saved: value));
  });
}/// Create a copy of SalonIdentity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CatalogPhotoCopyWith<$Res>? get logo {
    if (_self.logo == null) {
    return null;
  }

  return $CatalogPhotoCopyWith<$Res>(_self.logo!, (value) {
    return _then(_self.copyWith(logo: value));
  });
}/// Create a copy of SalonIdentity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CatalogPhotoCopyWith<$Res>? get cover {
    if (_self.cover == null) {
    return null;
  }

  return $CatalogPhotoCopyWith<$Res>(_self.cover!, (value) {
    return _then(_self.copyWith(cover: value));
  });
}/// Create a copy of SalonIdentity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PhotoLimitsCopyWith<$Res> get limits {
  
  return $PhotoLimitsCopyWith<$Res>(_self.limits, (value) {
    return _then(_self.copyWith(limits: value));
  });
}
}

/// @nodoc
mixin _$ColorSuggestion {

 String get chosen; bool get valid; String? get suggested;
/// Create a copy of ColorSuggestion
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ColorSuggestionCopyWith<ColorSuggestion> get copyWith => _$ColorSuggestionCopyWithImpl<ColorSuggestion>(this as ColorSuggestion, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ColorSuggestion;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ColorSuggestion&&(identical(other.chosen, _this.chosen) || other.chosen == _this.chosen)&&(identical(other.valid, _this.valid) || other.valid == _this.valid)&&(identical(other.suggested, _this.suggested) || other.suggested == _this.suggested));
}


@override
int get hashCode {
  final _this = this as ColorSuggestion;
  return Object.hash(runtimeType,_this.chosen,_this.valid,_this.suggested);
}

@override
String toString() {
  final _this = this as ColorSuggestion;
  return 'ColorSuggestion(chosen: ${_this.chosen}, valid: ${_this.valid}, suggested: ${_this.suggested})';
}


}

/// @nodoc
abstract mixin class $ColorSuggestionCopyWith<$Res>  {
  factory $ColorSuggestionCopyWith(ColorSuggestion value, $Res Function(ColorSuggestion) _then) = _$ColorSuggestionCopyWithImpl;
@useResult
$Res call({
 String chosen, bool valid, String? suggested
});




}
/// @nodoc
class _$ColorSuggestionCopyWithImpl<$Res>
    implements $ColorSuggestionCopyWith<$Res> {
  _$ColorSuggestionCopyWithImpl(this._self, this._then);

  final ColorSuggestion _self;
  final $Res Function(ColorSuggestion) _then;

/// Create a copy of ColorSuggestion
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? chosen = null,Object? valid = null,Object? suggested = freezed,}) {
  return _then(ColorSuggestion(
chosen: null == chosen ? _self.chosen : chosen // ignore: cast_nullable_to_non_nullable
as String,valid: null == valid ? _self.valid : valid // ignore: cast_nullable_to_non_nullable
as bool,suggested: freezed == suggested ? _self.suggested : suggested // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ColorSuggestion].
extension ColorSuggestionPatterns on ColorSuggestion {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ColorSuggestion value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ColorSuggestion() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ColorSuggestion value)  $default,){
final _that = this;
switch (_that) {
case _ColorSuggestion():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ColorSuggestion value)?  $default,){
final _that = this;
switch (_that) {
case _ColorSuggestion() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String chosen,  bool valid,  String? suggested)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ColorSuggestion() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String chosen,  bool valid,  String? suggested)  $default,) {final _that = this;
switch (_that) {
case _ColorSuggestion():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String chosen,  bool valid,  String? suggested)?  $default,) {final _that = this;
switch (_that) {
case _ColorSuggestion() when $default != null:
return $default(_that.chosen,_that.valid,_that.suggested);case _:
  return null;

}
}

}

/// @nodoc


class _ColorSuggestion implements ColorSuggestion {
  const _ColorSuggestion({required this.chosen, required this.valid, this.suggested});
  

@override final  String chosen;
@override final  bool valid;
@override final  String? suggested;

/// Create a copy of ColorSuggestion
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ColorSuggestionCopyWith<_ColorSuggestion> get copyWith => __$ColorSuggestionCopyWithImpl<_ColorSuggestion>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ColorSuggestion&&(identical(other.chosen, chosen) || other.chosen == chosen)&&(identical(other.valid, valid) || other.valid == valid)&&(identical(other.suggested, suggested) || other.suggested == suggested));
}


@override
int get hashCode {
    return Object.hash(runtimeType,chosen,valid,suggested);
}

@override
String toString() {
    return 'ColorSuggestion(chosen: $chosen, valid: $valid, suggested: $suggested)';
}


}

/// @nodoc
abstract mixin class _$ColorSuggestionCopyWith<$Res> implements $ColorSuggestionCopyWith<$Res> {
  factory _$ColorSuggestionCopyWith(_ColorSuggestion value, $Res Function(_ColorSuggestion) _then) = __$ColorSuggestionCopyWithImpl;
@override @useResult
$Res call({
 String chosen, bool valid, String? suggested
});




}
/// @nodoc
class __$ColorSuggestionCopyWithImpl<$Res>
    implements _$ColorSuggestionCopyWith<$Res> {
  __$ColorSuggestionCopyWithImpl(this._self, this._then);

  final _ColorSuggestion _self;
  final $Res Function(_ColorSuggestion) _then;

/// Create a copy of ColorSuggestion
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? chosen = null,Object? valid = null,Object? suggested = freezed,}) {
  return _then(_ColorSuggestion(
chosen: null == chosen ? _self.chosen : chosen // ignore: cast_nullable_to_non_nullable
as String,valid: null == valid ? _self.valid : valid // ignore: cast_nullable_to_non_nullable
as bool,suggested: freezed == suggested ? _self.suggested : suggested // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
