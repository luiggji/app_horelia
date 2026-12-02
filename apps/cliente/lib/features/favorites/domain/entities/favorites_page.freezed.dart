// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'favorites_page.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$FavoritesPage {

/// The places of this page, in order.
 List<PlaceSummary> get places;/// How many public places are saved in all, for the title ("3
/// lugares"); places suspended, closed or not approved do not count
/// (FR-006).
 int get total;
/// Create a copy of FavoritesPage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FavoritesPageCopyWith<FavoritesPage> get copyWith => _$FavoritesPageCopyWithImpl<FavoritesPage>(this as FavoritesPage, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as FavoritesPage;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FavoritesPage&&const DeepCollectionEquality().equals(other.places, _this.places)&&(identical(other.total, _this.total) || other.total == _this.total));
}


@override
int get hashCode {
  final _this = this as FavoritesPage;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.places),_this.total);
}

@override
String toString() {
  final _this = this as FavoritesPage;
  return 'FavoritesPage(places: ${_this.places}, total: ${_this.total})';
}


}

/// @nodoc
abstract mixin class $FavoritesPageCopyWith<$Res>  {
  factory $FavoritesPageCopyWith(FavoritesPage value, $Res Function(FavoritesPage) _then) = _$FavoritesPageCopyWithImpl;
@useResult
$Res call({
 List<PlaceSummary> places, int total
});




}
/// @nodoc
class _$FavoritesPageCopyWithImpl<$Res>
    implements $FavoritesPageCopyWith<$Res> {
  _$FavoritesPageCopyWithImpl(this._self, this._then);

  final FavoritesPage _self;
  final $Res Function(FavoritesPage) _then;

/// Create a copy of FavoritesPage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? places = null,Object? total = null,}) {
  return _then(FavoritesPage(
places: null == places ? _self.places : places // ignore: cast_nullable_to_non_nullable
as List<PlaceSummary>,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [FavoritesPage].
extension FavoritesPagePatterns on FavoritesPage {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FavoritesPage value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FavoritesPage() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FavoritesPage value)  $default,){
final _that = this;
switch (_that) {
case _FavoritesPage():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FavoritesPage value)?  $default,){
final _that = this;
switch (_that) {
case _FavoritesPage() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<PlaceSummary> places,  int total)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FavoritesPage() when $default != null:
return $default(_that.places,_that.total);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<PlaceSummary> places,  int total)  $default,) {final _that = this;
switch (_that) {
case _FavoritesPage():
return $default(_that.places,_that.total);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<PlaceSummary> places,  int total)?  $default,) {final _that = this;
switch (_that) {
case _FavoritesPage() when $default != null:
return $default(_that.places,_that.total);case _:
  return null;

}
}

}

/// @nodoc


class _FavoritesPage implements FavoritesPage {
  const _FavoritesPage({required  List<PlaceSummary> places, required this.total}): _places = places;
  

/// The places of this page, in order.
 final  List<PlaceSummary> _places;
/// The places of this page, in order.
@override List<PlaceSummary> get places {
  if (_places is EqualUnmodifiableListView) return _places;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_places);
}

/// How many public places are saved in all, for the title ("3
/// lugares"); places suspended, closed or not approved do not count
/// (FR-006).
@override final  int total;

/// Create a copy of FavoritesPage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FavoritesPageCopyWith<_FavoritesPage> get copyWith => __$FavoritesPageCopyWithImpl<_FavoritesPage>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FavoritesPage&&const DeepCollectionEquality().equals(other.places, _places)&&(identical(other.total, total) || other.total == total));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_places),total);
}

@override
String toString() {
    return 'FavoritesPage(places: $places, total: $total)';
}


}

/// @nodoc
abstract mixin class _$FavoritesPageCopyWith<$Res> implements $FavoritesPageCopyWith<$Res> {
  factory _$FavoritesPageCopyWith(_FavoritesPage value, $Res Function(_FavoritesPage) _then) = __$FavoritesPageCopyWithImpl;
@override @useResult
$Res call({
 List<PlaceSummary> places, int total
});




}
/// @nodoc
class __$FavoritesPageCopyWithImpl<$Res>
    implements _$FavoritesPageCopyWith<$Res> {
  __$FavoritesPageCopyWithImpl(this._self, this._then);

  final _FavoritesPage _self;
  final $Res Function(_FavoritesPage) _then;

/// Create a copy of FavoritesPage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? places = null,Object? total = null,}) {
  return _then(_FavoritesPage(
places: null == places ? _self._places : places // ignore: cast_nullable_to_non_nullable
as List<PlaceSummary>,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
