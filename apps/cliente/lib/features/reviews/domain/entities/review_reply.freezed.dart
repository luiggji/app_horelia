// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'review_reply.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ReviewReply {

 String get body;/// "Resposta do {name}".
 String get establishmentName;/// When it was written or last edited, in the time zone of the place.
 ZonedDateTime get updatedAt; bool get edited;
/// Create a copy of ReviewReply
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReviewReplyCopyWith<ReviewReply> get copyWith => _$ReviewReplyCopyWithImpl<ReviewReply>(this as ReviewReply, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ReviewReply;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReviewReply&&(identical(other.body, _this.body) || other.body == _this.body)&&(identical(other.establishmentName, _this.establishmentName) || other.establishmentName == _this.establishmentName)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.edited, _this.edited) || other.edited == _this.edited));
}


@override
int get hashCode {
  final _this = this as ReviewReply;
  return Object.hash(runtimeType,_this.body,_this.establishmentName,_this.updatedAt,_this.edited);
}

@override
String toString() {
  final _this = this as ReviewReply;
  return 'ReviewReply(body: ${_this.body}, establishmentName: ${_this.establishmentName}, updatedAt: ${_this.updatedAt}, edited: ${_this.edited})';
}


}

/// @nodoc
abstract mixin class $ReviewReplyCopyWith<$Res>  {
  factory $ReviewReplyCopyWith(ReviewReply value, $Res Function(ReviewReply) _then) = _$ReviewReplyCopyWithImpl;
@useResult
$Res call({
 String body, String establishmentName, ZonedDateTime updatedAt, bool edited
});




}
/// @nodoc
class _$ReviewReplyCopyWithImpl<$Res>
    implements $ReviewReplyCopyWith<$Res> {
  _$ReviewReplyCopyWithImpl(this._self, this._then);

  final ReviewReply _self;
  final $Res Function(ReviewReply) _then;

/// Create a copy of ReviewReply
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? body = null,Object? establishmentName = null,Object? updatedAt = null,Object? edited = null,}) {
  return _then(ReviewReply(
body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String,establishmentName: null == establishmentName ? _self.establishmentName : establishmentName // ignore: cast_nullable_to_non_nullable
as String,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as ZonedDateTime,edited: null == edited ? _self.edited : edited // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [ReviewReply].
extension ReviewReplyPatterns on ReviewReply {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ReviewReply value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReviewReply() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ReviewReply value)  $default,){
final _that = this;
switch (_that) {
case _ReviewReply():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ReviewReply value)?  $default,){
final _that = this;
switch (_that) {
case _ReviewReply() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String body,  String establishmentName,  ZonedDateTime updatedAt,  bool edited)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ReviewReply() when $default != null:
return $default(_that.body,_that.establishmentName,_that.updatedAt,_that.edited);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String body,  String establishmentName,  ZonedDateTime updatedAt,  bool edited)  $default,) {final _that = this;
switch (_that) {
case _ReviewReply():
return $default(_that.body,_that.establishmentName,_that.updatedAt,_that.edited);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String body,  String establishmentName,  ZonedDateTime updatedAt,  bool edited)?  $default,) {final _that = this;
switch (_that) {
case _ReviewReply() when $default != null:
return $default(_that.body,_that.establishmentName,_that.updatedAt,_that.edited);case _:
  return null;

}
}

}

/// @nodoc


class _ReviewReply implements ReviewReply {
  const _ReviewReply({required this.body, required this.establishmentName, required this.updatedAt, this.edited = false});
  

@override final  String body;
/// "Resposta do {name}".
@override final  String establishmentName;
/// When it was written or last edited, in the time zone of the place.
@override final  ZonedDateTime updatedAt;
@override@JsonKey() final  bool edited;

/// Create a copy of ReviewReply
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReviewReplyCopyWith<_ReviewReply> get copyWith => __$ReviewReplyCopyWithImpl<_ReviewReply>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReviewReply&&(identical(other.body, body) || other.body == body)&&(identical(other.establishmentName, establishmentName) || other.establishmentName == establishmentName)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.edited, edited) || other.edited == edited));
}


@override
int get hashCode {
    return Object.hash(runtimeType,body,establishmentName,updatedAt,edited);
}

@override
String toString() {
    return 'ReviewReply(body: $body, establishmentName: $establishmentName, updatedAt: $updatedAt, edited: $edited)';
}


}

/// @nodoc
abstract mixin class _$ReviewReplyCopyWith<$Res> implements $ReviewReplyCopyWith<$Res> {
  factory _$ReviewReplyCopyWith(_ReviewReply value, $Res Function(_ReviewReply) _then) = __$ReviewReplyCopyWithImpl;
@override @useResult
$Res call({
 String body, String establishmentName, ZonedDateTime updatedAt, bool edited
});




}
/// @nodoc
class __$ReviewReplyCopyWithImpl<$Res>
    implements _$ReviewReplyCopyWith<$Res> {
  __$ReviewReplyCopyWithImpl(this._self, this._then);

  final _ReviewReply _self;
  final $Res Function(_ReviewReply) _then;

/// Create a copy of ReviewReply
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? body = null,Object? establishmentName = null,Object? updatedAt = null,Object? edited = null,}) {
  return _then(_ReviewReply(
body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String,establishmentName: null == establishmentName ? _self.establishmentName : establishmentName // ignore: cast_nullable_to_non_nullable
as String,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as ZonedDateTime,edited: null == edited ? _self.edited : edited // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
