// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'salon_context.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SalonContext {

 EstablishmentTimeZone get zone; MyEstablishment? get salon; PlaceReviewStats? get stats;
/// Create a copy of SalonContext
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SalonContextCopyWith<SalonContext> get copyWith => _$SalonContextCopyWithImpl<SalonContext>(this as SalonContext, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SalonContext;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SalonContext&&(identical(other.zone, _this.zone) || other.zone == _this.zone)&&(identical(other.salon, _this.salon) || other.salon == _this.salon)&&(identical(other.stats, _this.stats) || other.stats == _this.stats));
}


@override
int get hashCode {
  final _this = this as SalonContext;
  return Object.hash(runtimeType,_this.zone,_this.salon,_this.stats);
}

@override
String toString() {
  final _this = this as SalonContext;
  return 'SalonContext(zone: ${_this.zone}, salon: ${_this.salon}, stats: ${_this.stats})';
}


}

/// @nodoc
abstract mixin class $SalonContextCopyWith<$Res>  {
  factory $SalonContextCopyWith(SalonContext value, $Res Function(SalonContext) _then) = _$SalonContextCopyWithImpl;
@useResult
$Res call({
 EstablishmentTimeZone zone, MyEstablishment? salon, PlaceReviewStats? stats
});


$PlaceReviewStatsCopyWith<$Res>? get stats;

}
/// @nodoc
class _$SalonContextCopyWithImpl<$Res>
    implements $SalonContextCopyWith<$Res> {
  _$SalonContextCopyWithImpl(this._self, this._then);

  final SalonContext _self;
  final $Res Function(SalonContext) _then;

/// Create a copy of SalonContext
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? zone = null,Object? salon = freezed,Object? stats = freezed,}) {
  return _then(SalonContext(
zone: null == zone ? _self.zone : zone // ignore: cast_nullable_to_non_nullable
as EstablishmentTimeZone,salon: freezed == salon ? _self.salon : salon // ignore: cast_nullable_to_non_nullable
as MyEstablishment?,stats: freezed == stats ? _self.stats : stats // ignore: cast_nullable_to_non_nullable
as PlaceReviewStats?,
  ));
}
/// Create a copy of SalonContext
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PlaceReviewStatsCopyWith<$Res>? get stats {
    if (_self.stats == null) {
    return null;
  }

  return $PlaceReviewStatsCopyWith<$Res>(_self.stats!, (value) {
    return _then(_self.copyWith(stats: value));
  });
}
}


/// Adds pattern-matching-related methods to [SalonContext].
extension SalonContextPatterns on SalonContext {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SalonContext value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SalonContext() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SalonContext value)  $default,){
final _that = this;
switch (_that) {
case _SalonContext():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SalonContext value)?  $default,){
final _that = this;
switch (_that) {
case _SalonContext() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( EstablishmentTimeZone zone,  MyEstablishment? salon,  PlaceReviewStats? stats)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SalonContext() when $default != null:
return $default(_that.zone,_that.salon,_that.stats);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( EstablishmentTimeZone zone,  MyEstablishment? salon,  PlaceReviewStats? stats)  $default,) {final _that = this;
switch (_that) {
case _SalonContext():
return $default(_that.zone,_that.salon,_that.stats);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( EstablishmentTimeZone zone,  MyEstablishment? salon,  PlaceReviewStats? stats)?  $default,) {final _that = this;
switch (_that) {
case _SalonContext() when $default != null:
return $default(_that.zone,_that.salon,_that.stats);case _:
  return null;

}
}

}

/// @nodoc


class _SalonContext implements SalonContext {
  const _SalonContext({required this.zone, this.salon, this.stats});
  

@override final  EstablishmentTimeZone zone;
@override final  MyEstablishment? salon;
@override final  PlaceReviewStats? stats;

/// Create a copy of SalonContext
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SalonContextCopyWith<_SalonContext> get copyWith => __$SalonContextCopyWithImpl<_SalonContext>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SalonContext&&(identical(other.zone, zone) || other.zone == zone)&&(identical(other.salon, salon) || other.salon == salon)&&(identical(other.stats, stats) || other.stats == stats));
}


@override
int get hashCode {
    return Object.hash(runtimeType,zone,salon,stats);
}

@override
String toString() {
    return 'SalonContext(zone: $zone, salon: $salon, stats: $stats)';
}


}

/// @nodoc
abstract mixin class _$SalonContextCopyWith<$Res> implements $SalonContextCopyWith<$Res> {
  factory _$SalonContextCopyWith(_SalonContext value, $Res Function(_SalonContext) _then) = __$SalonContextCopyWithImpl;
@override @useResult
$Res call({
 EstablishmentTimeZone zone, MyEstablishment? salon, PlaceReviewStats? stats
});


@override $PlaceReviewStatsCopyWith<$Res>? get stats;

}
/// @nodoc
class __$SalonContextCopyWithImpl<$Res>
    implements _$SalonContextCopyWith<$Res> {
  __$SalonContextCopyWithImpl(this._self, this._then);

  final _SalonContext _self;
  final $Res Function(_SalonContext) _then;

/// Create a copy of SalonContext
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? zone = null,Object? salon = freezed,Object? stats = freezed,}) {
  return _then(_SalonContext(
zone: null == zone ? _self.zone : zone // ignore: cast_nullable_to_non_nullable
as EstablishmentTimeZone,salon: freezed == salon ? _self.salon : salon // ignore: cast_nullable_to_non_nullable
as MyEstablishment?,stats: freezed == stats ? _self.stats : stats // ignore: cast_nullable_to_non_nullable
as PlaceReviewStats?,
  ));
}

/// Create a copy of SalonContext
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PlaceReviewStatsCopyWith<$Res>? get stats {
    if (_self.stats == null) {
    return null;
  }

  return $PlaceReviewStatsCopyWith<$Res>(_self.stats!, (value) {
    return _then(_self.copyWith(stats: value));
  });
}
}

// dart format on
