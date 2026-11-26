// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'waitlist_offer.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$WaitlistOffer {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is WaitlistOffer);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'WaitlistOffer()';
}


}

/// @nodoc
class $WaitlistOfferCopyWith<$Res>  {
$WaitlistOfferCopyWith(WaitlistOffer _, $Res Function(WaitlistOffer) __);
}


/// Adds pattern-matching-related methods to [WaitlistOffer].
extension WaitlistOfferPatterns on WaitlistOffer {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( WaitlistOfferOpen value)?  open,TResult Function( WaitlistOfferExpired value)?  expired,required TResult orElse(),}){
final _that = this;
switch (_that) {
case WaitlistOfferOpen() when open != null:
return open(_that);case WaitlistOfferExpired() when expired != null:
return expired(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( WaitlistOfferOpen value)  open,required TResult Function( WaitlistOfferExpired value)  expired,}){
final _that = this;
switch (_that) {
case WaitlistOfferOpen():
return open(_that);case WaitlistOfferExpired():
return expired(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( WaitlistOfferOpen value)?  open,TResult? Function( WaitlistOfferExpired value)?  expired,}){
final _that = this;
switch (_that) {
case WaitlistOfferOpen() when open != null:
return open(_that);case WaitlistOfferExpired() when expired != null:
return expired(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( String slug,  List<String> serviceCodes,  ZonedDateTime day,  String? professionalId)?  open,TResult Function()?  expired,required TResult orElse(),}) {final _that = this;
switch (_that) {
case WaitlistOfferOpen() when open != null:
return open(_that.slug,_that.serviceCodes,_that.day,_that.professionalId);case WaitlistOfferExpired() when expired != null:
return expired();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( String slug,  List<String> serviceCodes,  ZonedDateTime day,  String? professionalId)  open,required TResult Function()  expired,}) {final _that = this;
switch (_that) {
case WaitlistOfferOpen():
return open(_that.slug,_that.serviceCodes,_that.day,_that.professionalId);case WaitlistOfferExpired():
return expired();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( String slug,  List<String> serviceCodes,  ZonedDateTime day,  String? professionalId)?  open,TResult? Function()?  expired,}) {final _that = this;
switch (_that) {
case WaitlistOfferOpen() when open != null:
return open(_that.slug,_that.serviceCodes,_that.day,_that.professionalId);case WaitlistOfferExpired() when expired != null:
return expired();case _:
  return null;

}
}

}

/// @nodoc


class WaitlistOfferOpen implements WaitlistOffer {
  const WaitlistOfferOpen({required this.slug, required  List<String> serviceCodes, required this.day, this.professionalId}): _serviceCodes = serviceCodes;
  

/// The place, as in `/places/<slug>`.
 final  String slug;
/// One `ServiceChoice.code` for each service she asked for.
 final  List<String> _serviceCodes;
/// One `ServiceChoice.code` for each service she asked for.
 List<String> get serviceCodes {
  if (_serviceCodes is EqualUnmodifiableListView) return _serviceCodes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_serviceCodes);
}

/// The day, at its first instant in the time zone of the place.
 final  ZonedDateTime day;
/// Who she was waiting for; null when anyone of the place would do.
 final  String? professionalId;

/// Create a copy of WaitlistOffer
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WaitlistOfferOpenCopyWith<WaitlistOfferOpen> get copyWith => _$WaitlistOfferOpenCopyWithImpl<WaitlistOfferOpen>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is WaitlistOfferOpen&&(identical(other.slug, slug) || other.slug == slug)&&const DeepCollectionEquality().equals(other.serviceCodes, _serviceCodes)&&(identical(other.day, day) || other.day == day)&&(identical(other.professionalId, professionalId) || other.professionalId == professionalId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,slug,const DeepCollectionEquality().hash(_serviceCodes),day,professionalId);
}

@override
String toString() {
    return 'WaitlistOffer.open(slug: $slug, serviceCodes: $serviceCodes, day: $day, professionalId: $professionalId)';
}


}

/// @nodoc
abstract mixin class $WaitlistOfferOpenCopyWith<$Res> implements $WaitlistOfferCopyWith<$Res> {
  factory $WaitlistOfferOpenCopyWith(WaitlistOfferOpen value, $Res Function(WaitlistOfferOpen) _then) = _$WaitlistOfferOpenCopyWithImpl;
@useResult
$Res call({
 String slug, List<String> serviceCodes, ZonedDateTime day, String? professionalId
});




}
/// @nodoc
class _$WaitlistOfferOpenCopyWithImpl<$Res>
    implements $WaitlistOfferOpenCopyWith<$Res> {
  _$WaitlistOfferOpenCopyWithImpl(this._self, this._then);

  final WaitlistOfferOpen _self;
  final $Res Function(WaitlistOfferOpen) _then;

/// Create a copy of WaitlistOffer
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? slug = null,Object? serviceCodes = null,Object? day = null,Object? professionalId = freezed,}) {
  return _then(WaitlistOfferOpen(
slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,serviceCodes: null == serviceCodes ? _self._serviceCodes : serviceCodes // ignore: cast_nullable_to_non_nullable
as List<String>,day: null == day ? _self.day : day // ignore: cast_nullable_to_non_nullable
as ZonedDateTime,professionalId: freezed == professionalId ? _self.professionalId : professionalId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class WaitlistOfferExpired implements WaitlistOffer {
  const WaitlistOfferExpired();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is WaitlistOfferExpired);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'WaitlistOffer.expired()';
}


}




// dart format on
