// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'niche.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Niche {

 String get id; String get name;/// Where its round photo is: an asset path or a URL.
 String get imageRef;
/// Create a copy of Niche
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NicheCopyWith<Niche> get copyWith => _$NicheCopyWithImpl<Niche>(this as Niche, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Niche;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Niche&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.imageRef, _this.imageRef) || other.imageRef == _this.imageRef));
}


@override
int get hashCode {
  final _this = this as Niche;
  return Object.hash(runtimeType,_this.id,_this.name,_this.imageRef);
}

@override
String toString() {
  final _this = this as Niche;
  return 'Niche(id: ${_this.id}, name: ${_this.name}, imageRef: ${_this.imageRef})';
}


}

/// @nodoc
abstract mixin class $NicheCopyWith<$Res>  {
  factory $NicheCopyWith(Niche value, $Res Function(Niche) _then) = _$NicheCopyWithImpl;
@useResult
$Res call({
 String id, String name, String imageRef
});




}
/// @nodoc
class _$NicheCopyWithImpl<$Res>
    implements $NicheCopyWith<$Res> {
  _$NicheCopyWithImpl(this._self, this._then);

  final Niche _self;
  final $Res Function(Niche) _then;

/// Create a copy of Niche
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? imageRef = null,}) {
  return _then(Niche(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,imageRef: null == imageRef ? _self.imageRef : imageRef // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [Niche].
extension NichePatterns on Niche {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Niche value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Niche() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Niche value)  $default,){
final _that = this;
switch (_that) {
case _Niche():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Niche value)?  $default,){
final _that = this;
switch (_that) {
case _Niche() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String imageRef)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Niche() when $default != null:
return $default(_that.id,_that.name,_that.imageRef);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String imageRef)  $default,) {final _that = this;
switch (_that) {
case _Niche():
return $default(_that.id,_that.name,_that.imageRef);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String imageRef)?  $default,) {final _that = this;
switch (_that) {
case _Niche() when $default != null:
return $default(_that.id,_that.name,_that.imageRef);case _:
  return null;

}
}

}

/// @nodoc


class _Niche implements Niche {
  const _Niche({required this.id, required this.name, required this.imageRef});
  

@override final  String id;
@override final  String name;
/// Where its round photo is: an asset path or a URL.
@override final  String imageRef;

/// Create a copy of Niche
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NicheCopyWith<_Niche> get copyWith => __$NicheCopyWithImpl<_Niche>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Niche&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.imageRef, imageRef) || other.imageRef == imageRef));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,name,imageRef);
}

@override
String toString() {
    return 'Niche(id: $id, name: $name, imageRef: $imageRef)';
}


}

/// @nodoc
abstract mixin class _$NicheCopyWith<$Res> implements $NicheCopyWith<$Res> {
  factory _$NicheCopyWith(_Niche value, $Res Function(_Niche) _then) = __$NicheCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String imageRef
});




}
/// @nodoc
class __$NicheCopyWithImpl<$Res>
    implements _$NicheCopyWith<$Res> {
  __$NicheCopyWithImpl(this._self, this._then);

  final _Niche _self;
  final $Res Function(_Niche) _then;

/// Create a copy of Niche
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? imageRef = null,}) {
  return _then(_Niche(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,imageRef: null == imageRef ? _self.imageRef : imageRef // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
