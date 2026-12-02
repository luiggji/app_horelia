// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'favorites_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$FavoriteSetDto {

 String get establishmentId; bool get isFavorite;/// When it was saved; null when it was removed.
 String? get favoritedAt;
/// Create a copy of FavoriteSetDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FavoriteSetDtoCopyWith<FavoriteSetDto> get copyWith => _$FavoriteSetDtoCopyWithImpl<FavoriteSetDto>(this as FavoriteSetDto, _$identity);

  /// Serializes this FavoriteSetDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as FavoriteSetDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FavoriteSetDto&&(identical(other.establishmentId, _this.establishmentId) || other.establishmentId == _this.establishmentId)&&(identical(other.isFavorite, _this.isFavorite) || other.isFavorite == _this.isFavorite)&&(identical(other.favoritedAt, _this.favoritedAt) || other.favoritedAt == _this.favoritedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as FavoriteSetDto;
  return Object.hash(runtimeType,_this.establishmentId,_this.isFavorite,_this.favoritedAt);
}

@override
String toString() {
  final _this = this as FavoriteSetDto;
  return 'FavoriteSetDto(establishmentId: ${_this.establishmentId}, isFavorite: ${_this.isFavorite}, favoritedAt: ${_this.favoritedAt})';
}


}

/// @nodoc
abstract mixin class $FavoriteSetDtoCopyWith<$Res>  {
  factory $FavoriteSetDtoCopyWith(FavoriteSetDto value, $Res Function(FavoriteSetDto) _then) = _$FavoriteSetDtoCopyWithImpl;
@useResult
$Res call({
 String establishmentId, bool isFavorite, String? favoritedAt
});




}
/// @nodoc
class _$FavoriteSetDtoCopyWithImpl<$Res>
    implements $FavoriteSetDtoCopyWith<$Res> {
  _$FavoriteSetDtoCopyWithImpl(this._self, this._then);

  final FavoriteSetDto _self;
  final $Res Function(FavoriteSetDto) _then;

/// Create a copy of FavoriteSetDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? establishmentId = null,Object? isFavorite = null,Object? favoritedAt = freezed,}) {
  return _then(FavoriteSetDto(
establishmentId: null == establishmentId ? _self.establishmentId : establishmentId // ignore: cast_nullable_to_non_nullable
as String,isFavorite: null == isFavorite ? _self.isFavorite : isFavorite // ignore: cast_nullable_to_non_nullable
as bool,favoritedAt: freezed == favoritedAt ? _self.favoritedAt : favoritedAt // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [FavoriteSetDto].
extension FavoriteSetDtoPatterns on FavoriteSetDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FavoriteSetDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FavoriteSetDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FavoriteSetDto value)  $default,){
final _that = this;
switch (_that) {
case _FavoriteSetDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FavoriteSetDto value)?  $default,){
final _that = this;
switch (_that) {
case _FavoriteSetDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String establishmentId,  bool isFavorite,  String? favoritedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FavoriteSetDto() when $default != null:
return $default(_that.establishmentId,_that.isFavorite,_that.favoritedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String establishmentId,  bool isFavorite,  String? favoritedAt)  $default,) {final _that = this;
switch (_that) {
case _FavoriteSetDto():
return $default(_that.establishmentId,_that.isFavorite,_that.favoritedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String establishmentId,  bool isFavorite,  String? favoritedAt)?  $default,) {final _that = this;
switch (_that) {
case _FavoriteSetDto() when $default != null:
return $default(_that.establishmentId,_that.isFavorite,_that.favoritedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _FavoriteSetDto implements FavoriteSetDto {
  const _FavoriteSetDto({required this.establishmentId, required this.isFavorite, this.favoritedAt});
  factory _FavoriteSetDto.fromJson(Map<String, dynamic> json) => _$FavoriteSetDtoFromJson(json);

@override final  String establishmentId;
@override final  bool isFavorite;
/// When it was saved; null when it was removed.
@override final  String? favoritedAt;

/// Create a copy of FavoriteSetDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FavoriteSetDtoCopyWith<_FavoriteSetDto> get copyWith => __$FavoriteSetDtoCopyWithImpl<_FavoriteSetDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FavoriteSetDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FavoriteSetDto&&(identical(other.establishmentId, establishmentId) || other.establishmentId == establishmentId)&&(identical(other.isFavorite, isFavorite) || other.isFavorite == isFavorite)&&(identical(other.favoritedAt, favoritedAt) || other.favoritedAt == favoritedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,establishmentId,isFavorite,favoritedAt);
}

@override
String toString() {
    return 'FavoriteSetDto(establishmentId: $establishmentId, isFavorite: $isFavorite, favoritedAt: $favoritedAt)';
}


}

/// @nodoc
abstract mixin class _$FavoriteSetDtoCopyWith<$Res> implements $FavoriteSetDtoCopyWith<$Res> {
  factory _$FavoriteSetDtoCopyWith(_FavoriteSetDto value, $Res Function(_FavoriteSetDto) _then) = __$FavoriteSetDtoCopyWithImpl;
@override @useResult
$Res call({
 String establishmentId, bool isFavorite, String? favoritedAt
});




}
/// @nodoc
class __$FavoriteSetDtoCopyWithImpl<$Res>
    implements _$FavoriteSetDtoCopyWith<$Res> {
  __$FavoriteSetDtoCopyWithImpl(this._self, this._then);

  final _FavoriteSetDto _self;
  final $Res Function(_FavoriteSetDto) _then;

/// Create a copy of FavoriteSetDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? establishmentId = null,Object? isFavorite = null,Object? favoritedAt = freezed,}) {
  return _then(_FavoriteSetDto(
establishmentId: null == establishmentId ? _self.establishmentId : establishmentId // ignore: cast_nullable_to_non_nullable
as String,isFavorite: null == isFavorite ? _self.isFavorite : isFavorite // ignore: cast_nullable_to_non_nullable
as bool,favoritedAt: freezed == favoritedAt ? _self.favoritedAt : favoritedAt // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$FavoritesAnswerDto {

 int get total; List<PublicPlaceDto> get places;
/// Create a copy of FavoritesAnswerDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FavoritesAnswerDtoCopyWith<FavoritesAnswerDto> get copyWith => _$FavoritesAnswerDtoCopyWithImpl<FavoritesAnswerDto>(this as FavoritesAnswerDto, _$identity);

  /// Serializes this FavoritesAnswerDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as FavoritesAnswerDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FavoritesAnswerDto&&(identical(other.total, _this.total) || other.total == _this.total)&&const DeepCollectionEquality().equals(other.places, _this.places));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as FavoritesAnswerDto;
  return Object.hash(runtimeType,_this.total,const DeepCollectionEquality().hash(_this.places));
}

@override
String toString() {
  final _this = this as FavoritesAnswerDto;
  return 'FavoritesAnswerDto(total: ${_this.total}, places: ${_this.places})';
}


}

/// @nodoc
abstract mixin class $FavoritesAnswerDtoCopyWith<$Res>  {
  factory $FavoritesAnswerDtoCopyWith(FavoritesAnswerDto value, $Res Function(FavoritesAnswerDto) _then) = _$FavoritesAnswerDtoCopyWithImpl;
@useResult
$Res call({
 int total, List<PublicPlaceDto> places
});




}
/// @nodoc
class _$FavoritesAnswerDtoCopyWithImpl<$Res>
    implements $FavoritesAnswerDtoCopyWith<$Res> {
  _$FavoritesAnswerDtoCopyWithImpl(this._self, this._then);

  final FavoritesAnswerDto _self;
  final $Res Function(FavoritesAnswerDto) _then;

/// Create a copy of FavoritesAnswerDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? total = null,Object? places = null,}) {
  return _then(FavoritesAnswerDto(
total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,places: null == places ? _self.places : places // ignore: cast_nullable_to_non_nullable
as List<PublicPlaceDto>,
  ));
}

}


/// Adds pattern-matching-related methods to [FavoritesAnswerDto].
extension FavoritesAnswerDtoPatterns on FavoritesAnswerDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FavoritesAnswerDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FavoritesAnswerDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FavoritesAnswerDto value)  $default,){
final _that = this;
switch (_that) {
case _FavoritesAnswerDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FavoritesAnswerDto value)?  $default,){
final _that = this;
switch (_that) {
case _FavoritesAnswerDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int total,  List<PublicPlaceDto> places)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FavoritesAnswerDto() when $default != null:
return $default(_that.total,_that.places);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int total,  List<PublicPlaceDto> places)  $default,) {final _that = this;
switch (_that) {
case _FavoritesAnswerDto():
return $default(_that.total,_that.places);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int total,  List<PublicPlaceDto> places)?  $default,) {final _that = this;
switch (_that) {
case _FavoritesAnswerDto() when $default != null:
return $default(_that.total,_that.places);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _FavoritesAnswerDto implements FavoritesAnswerDto {
  const _FavoritesAnswerDto({this.total = 0,  List<PublicPlaceDto> places = const <PublicPlaceDto>[]}): _places = places;
  factory _FavoritesAnswerDto.fromJson(Map<String, dynamic> json) => _$FavoritesAnswerDtoFromJson(json);

@override@JsonKey() final  int total;
 final  List<PublicPlaceDto> _places;
@override@JsonKey() List<PublicPlaceDto> get places {
  if (_places is EqualUnmodifiableListView) return _places;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_places);
}


/// Create a copy of FavoritesAnswerDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FavoritesAnswerDtoCopyWith<_FavoritesAnswerDto> get copyWith => __$FavoritesAnswerDtoCopyWithImpl<_FavoritesAnswerDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FavoritesAnswerDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FavoritesAnswerDto&&(identical(other.total, total) || other.total == total)&&const DeepCollectionEquality().equals(other.places, _places));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,total,const DeepCollectionEquality().hash(_places));
}

@override
String toString() {
    return 'FavoritesAnswerDto(total: $total, places: $places)';
}


}

/// @nodoc
abstract mixin class _$FavoritesAnswerDtoCopyWith<$Res> implements $FavoritesAnswerDtoCopyWith<$Res> {
  factory _$FavoritesAnswerDtoCopyWith(_FavoritesAnswerDto value, $Res Function(_FavoritesAnswerDto) _then) = __$FavoritesAnswerDtoCopyWithImpl;
@override @useResult
$Res call({
 int total, List<PublicPlaceDto> places
});




}
/// @nodoc
class __$FavoritesAnswerDtoCopyWithImpl<$Res>
    implements _$FavoritesAnswerDtoCopyWith<$Res> {
  __$FavoritesAnswerDtoCopyWithImpl(this._self, this._then);

  final _FavoritesAnswerDto _self;
  final $Res Function(_FavoritesAnswerDto) _then;

/// Create a copy of FavoritesAnswerDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? total = null,Object? places = null,}) {
  return _then(_FavoritesAnswerDto(
total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,places: null == places ? _self._places : places // ignore: cast_nullable_to_non_nullable
as List<PublicPlaceDto>,
  ));
}


}

// dart format on
