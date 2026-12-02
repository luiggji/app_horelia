// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'salon_reviews_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ReviewPhotoDto {

 String? get id; String? get path; String? get smallPath; bool get takenDown;
/// Create a copy of ReviewPhotoDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReviewPhotoDtoCopyWith<ReviewPhotoDto> get copyWith => _$ReviewPhotoDtoCopyWithImpl<ReviewPhotoDto>(this as ReviewPhotoDto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ReviewPhotoDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReviewPhotoDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.path, _this.path) || other.path == _this.path)&&(identical(other.smallPath, _this.smallPath) || other.smallPath == _this.smallPath)&&(identical(other.takenDown, _this.takenDown) || other.takenDown == _this.takenDown));
}


@override
int get hashCode {
  final _this = this as ReviewPhotoDto;
  return Object.hash(runtimeType,_this.id,_this.path,_this.smallPath,_this.takenDown);
}

@override
String toString() {
  final _this = this as ReviewPhotoDto;
  return 'ReviewPhotoDto(id: ${_this.id}, path: ${_this.path}, smallPath: ${_this.smallPath}, takenDown: ${_this.takenDown})';
}


}

/// @nodoc
abstract mixin class $ReviewPhotoDtoCopyWith<$Res>  {
  factory $ReviewPhotoDtoCopyWith(ReviewPhotoDto value, $Res Function(ReviewPhotoDto) _then) = _$ReviewPhotoDtoCopyWithImpl;
@useResult
$Res call({
 String? id, String? path, String? smallPath, bool takenDown
});




}
/// @nodoc
class _$ReviewPhotoDtoCopyWithImpl<$Res>
    implements $ReviewPhotoDtoCopyWith<$Res> {
  _$ReviewPhotoDtoCopyWithImpl(this._self, this._then);

  final ReviewPhotoDto _self;
  final $Res Function(ReviewPhotoDto) _then;

/// Create a copy of ReviewPhotoDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? path = freezed,Object? smallPath = freezed,Object? takenDown = null,}) {
  return _then(ReviewPhotoDto(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,path: freezed == path ? _self.path : path // ignore: cast_nullable_to_non_nullable
as String?,smallPath: freezed == smallPath ? _self.smallPath : smallPath // ignore: cast_nullable_to_non_nullable
as String?,takenDown: null == takenDown ? _self.takenDown : takenDown // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [ReviewPhotoDto].
extension ReviewPhotoDtoPatterns on ReviewPhotoDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ReviewPhotoDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReviewPhotoDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ReviewPhotoDto value)  $default,){
final _that = this;
switch (_that) {
case _ReviewPhotoDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ReviewPhotoDto value)?  $default,){
final _that = this;
switch (_that) {
case _ReviewPhotoDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? id,  String? path,  String? smallPath,  bool takenDown)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ReviewPhotoDto() when $default != null:
return $default(_that.id,_that.path,_that.smallPath,_that.takenDown);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? id,  String? path,  String? smallPath,  bool takenDown)  $default,) {final _that = this;
switch (_that) {
case _ReviewPhotoDto():
return $default(_that.id,_that.path,_that.smallPath,_that.takenDown);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? id,  String? path,  String? smallPath,  bool takenDown)?  $default,) {final _that = this;
switch (_that) {
case _ReviewPhotoDto() when $default != null:
return $default(_that.id,_that.path,_that.smallPath,_that.takenDown);case _:
  return null;

}
}

}

/// @nodoc


class _ReviewPhotoDto implements ReviewPhotoDto {
  const _ReviewPhotoDto({this.id, this.path, this.smallPath, this.takenDown = false});
  

@override final  String? id;
@override final  String? path;
@override final  String? smallPath;
@override@JsonKey() final  bool takenDown;

/// Create a copy of ReviewPhotoDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReviewPhotoDtoCopyWith<_ReviewPhotoDto> get copyWith => __$ReviewPhotoDtoCopyWithImpl<_ReviewPhotoDto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReviewPhotoDto&&(identical(other.id, id) || other.id == id)&&(identical(other.path, path) || other.path == path)&&(identical(other.smallPath, smallPath) || other.smallPath == smallPath)&&(identical(other.takenDown, takenDown) || other.takenDown == takenDown));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,path,smallPath,takenDown);
}

@override
String toString() {
    return 'ReviewPhotoDto(id: $id, path: $path, smallPath: $smallPath, takenDown: $takenDown)';
}


}

/// @nodoc
abstract mixin class _$ReviewPhotoDtoCopyWith<$Res> implements $ReviewPhotoDtoCopyWith<$Res> {
  factory _$ReviewPhotoDtoCopyWith(_ReviewPhotoDto value, $Res Function(_ReviewPhotoDto) _then) = __$ReviewPhotoDtoCopyWithImpl;
@override @useResult
$Res call({
 String? id, String? path, String? smallPath, bool takenDown
});




}
/// @nodoc
class __$ReviewPhotoDtoCopyWithImpl<$Res>
    implements _$ReviewPhotoDtoCopyWith<$Res> {
  __$ReviewPhotoDtoCopyWithImpl(this._self, this._then);

  final _ReviewPhotoDto _self;
  final $Res Function(_ReviewPhotoDto) _then;

/// Create a copy of ReviewPhotoDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? path = freezed,Object? smallPath = freezed,Object? takenDown = null,}) {
  return _then(_ReviewPhotoDto(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,path: freezed == path ? _self.path : path // ignore: cast_nullable_to_non_nullable
as String?,smallPath: freezed == smallPath ? _self.smallPath : smallPath // ignore: cast_nullable_to_non_nullable
as String?,takenDown: null == takenDown ? _self.takenDown : takenDown // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
mixin _$ReviewReplyDto {

 String? get body; String? get updatedAt; bool get edited; bool get public; String? get notPublicReason;
/// Create a copy of ReviewReplyDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReviewReplyDtoCopyWith<ReviewReplyDto> get copyWith => _$ReviewReplyDtoCopyWithImpl<ReviewReplyDto>(this as ReviewReplyDto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ReviewReplyDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReviewReplyDto&&(identical(other.body, _this.body) || other.body == _this.body)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.edited, _this.edited) || other.edited == _this.edited)&&(identical(other.public, _this.public) || other.public == _this.public)&&(identical(other.notPublicReason, _this.notPublicReason) || other.notPublicReason == _this.notPublicReason));
}


@override
int get hashCode {
  final _this = this as ReviewReplyDto;
  return Object.hash(runtimeType,_this.body,_this.updatedAt,_this.edited,_this.public,_this.notPublicReason);
}

@override
String toString() {
  final _this = this as ReviewReplyDto;
  return 'ReviewReplyDto(body: ${_this.body}, updatedAt: ${_this.updatedAt}, edited: ${_this.edited}, public: ${_this.public}, notPublicReason: ${_this.notPublicReason})';
}


}

/// @nodoc
abstract mixin class $ReviewReplyDtoCopyWith<$Res>  {
  factory $ReviewReplyDtoCopyWith(ReviewReplyDto value, $Res Function(ReviewReplyDto) _then) = _$ReviewReplyDtoCopyWithImpl;
@useResult
$Res call({
 String? body, String? updatedAt, bool edited, bool public, String? notPublicReason
});




}
/// @nodoc
class _$ReviewReplyDtoCopyWithImpl<$Res>
    implements $ReviewReplyDtoCopyWith<$Res> {
  _$ReviewReplyDtoCopyWithImpl(this._self, this._then);

  final ReviewReplyDto _self;
  final $Res Function(ReviewReplyDto) _then;

/// Create a copy of ReviewReplyDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? body = freezed,Object? updatedAt = freezed,Object? edited = null,Object? public = null,Object? notPublicReason = freezed,}) {
  return _then(ReviewReplyDto(
body: freezed == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String?,edited: null == edited ? _self.edited : edited // ignore: cast_nullable_to_non_nullable
as bool,public: null == public ? _self.public : public // ignore: cast_nullable_to_non_nullable
as bool,notPublicReason: freezed == notPublicReason ? _self.notPublicReason : notPublicReason // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ReviewReplyDto].
extension ReviewReplyDtoPatterns on ReviewReplyDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ReviewReplyDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReviewReplyDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ReviewReplyDto value)  $default,){
final _that = this;
switch (_that) {
case _ReviewReplyDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ReviewReplyDto value)?  $default,){
final _that = this;
switch (_that) {
case _ReviewReplyDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? body,  String? updatedAt,  bool edited,  bool public,  String? notPublicReason)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ReviewReplyDto() when $default != null:
return $default(_that.body,_that.updatedAt,_that.edited,_that.public,_that.notPublicReason);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? body,  String? updatedAt,  bool edited,  bool public,  String? notPublicReason)  $default,) {final _that = this;
switch (_that) {
case _ReviewReplyDto():
return $default(_that.body,_that.updatedAt,_that.edited,_that.public,_that.notPublicReason);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? body,  String? updatedAt,  bool edited,  bool public,  String? notPublicReason)?  $default,) {final _that = this;
switch (_that) {
case _ReviewReplyDto() when $default != null:
return $default(_that.body,_that.updatedAt,_that.edited,_that.public,_that.notPublicReason);case _:
  return null;

}
}

}

/// @nodoc


class _ReviewReplyDto implements ReviewReplyDto {
  const _ReviewReplyDto({this.body, this.updatedAt, this.edited = false, this.public = true, this.notPublicReason});
  

@override final  String? body;
@override final  String? updatedAt;
@override@JsonKey() final  bool edited;
@override@JsonKey() final  bool public;
@override final  String? notPublicReason;

/// Create a copy of ReviewReplyDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReviewReplyDtoCopyWith<_ReviewReplyDto> get copyWith => __$ReviewReplyDtoCopyWithImpl<_ReviewReplyDto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReviewReplyDto&&(identical(other.body, body) || other.body == body)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.edited, edited) || other.edited == edited)&&(identical(other.public, public) || other.public == public)&&(identical(other.notPublicReason, notPublicReason) || other.notPublicReason == notPublicReason));
}


@override
int get hashCode {
    return Object.hash(runtimeType,body,updatedAt,edited,public,notPublicReason);
}

@override
String toString() {
    return 'ReviewReplyDto(body: $body, updatedAt: $updatedAt, edited: $edited, public: $public, notPublicReason: $notPublicReason)';
}


}

/// @nodoc
abstract mixin class _$ReviewReplyDtoCopyWith<$Res> implements $ReviewReplyDtoCopyWith<$Res> {
  factory _$ReviewReplyDtoCopyWith(_ReviewReplyDto value, $Res Function(_ReviewReplyDto) _then) = __$ReviewReplyDtoCopyWithImpl;
@override @useResult
$Res call({
 String? body, String? updatedAt, bool edited, bool public, String? notPublicReason
});




}
/// @nodoc
class __$ReviewReplyDtoCopyWithImpl<$Res>
    implements _$ReviewReplyDtoCopyWith<$Res> {
  __$ReviewReplyDtoCopyWithImpl(this._self, this._then);

  final _ReviewReplyDto _self;
  final $Res Function(_ReviewReplyDto) _then;

/// Create a copy of ReviewReplyDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? body = freezed,Object? updatedAt = freezed,Object? edited = null,Object? public = null,Object? notPublicReason = freezed,}) {
  return _then(_ReviewReplyDto(
body: freezed == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String?,edited: null == edited ? _self.edited : edited // ignore: cast_nullable_to_non_nullable
as bool,public: null == public ? _self.public : public // ignore: cast_nullable_to_non_nullable
as bool,notPublicReason: freezed == notPublicReason ? _self.notPublicReason : notPublicReason // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$ReviewReportDto {

 String? get id; String? get status; String? get reason; String? get decisionReason; String? get decidedAt; String? get createdAt;
/// Create a copy of ReviewReportDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReviewReportDtoCopyWith<ReviewReportDto> get copyWith => _$ReviewReportDtoCopyWithImpl<ReviewReportDto>(this as ReviewReportDto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ReviewReportDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReviewReportDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.reason, _this.reason) || other.reason == _this.reason)&&(identical(other.decisionReason, _this.decisionReason) || other.decisionReason == _this.decisionReason)&&(identical(other.decidedAt, _this.decidedAt) || other.decidedAt == _this.decidedAt)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}


@override
int get hashCode {
  final _this = this as ReviewReportDto;
  return Object.hash(runtimeType,_this.id,_this.status,_this.reason,_this.decisionReason,_this.decidedAt,_this.createdAt);
}

@override
String toString() {
  final _this = this as ReviewReportDto;
  return 'ReviewReportDto(id: ${_this.id}, status: ${_this.status}, reason: ${_this.reason}, decisionReason: ${_this.decisionReason}, decidedAt: ${_this.decidedAt}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $ReviewReportDtoCopyWith<$Res>  {
  factory $ReviewReportDtoCopyWith(ReviewReportDto value, $Res Function(ReviewReportDto) _then) = _$ReviewReportDtoCopyWithImpl;
@useResult
$Res call({
 String? id, String? status, String? reason, String? decisionReason, String? decidedAt, String? createdAt
});




}
/// @nodoc
class _$ReviewReportDtoCopyWithImpl<$Res>
    implements $ReviewReportDtoCopyWith<$Res> {
  _$ReviewReportDtoCopyWithImpl(this._self, this._then);

  final ReviewReportDto _self;
  final $Res Function(ReviewReportDto) _then;

/// Create a copy of ReviewReportDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? status = freezed,Object? reason = freezed,Object? decisionReason = freezed,Object? decidedAt = freezed,Object? createdAt = freezed,}) {
  return _then(ReviewReportDto(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String?,reason: freezed == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String?,decisionReason: freezed == decisionReason ? _self.decisionReason : decisionReason // ignore: cast_nullable_to_non_nullable
as String?,decidedAt: freezed == decidedAt ? _self.decidedAt : decidedAt // ignore: cast_nullable_to_non_nullable
as String?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ReviewReportDto].
extension ReviewReportDtoPatterns on ReviewReportDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ReviewReportDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReviewReportDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ReviewReportDto value)  $default,){
final _that = this;
switch (_that) {
case _ReviewReportDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ReviewReportDto value)?  $default,){
final _that = this;
switch (_that) {
case _ReviewReportDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? id,  String? status,  String? reason,  String? decisionReason,  String? decidedAt,  String? createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ReviewReportDto() when $default != null:
return $default(_that.id,_that.status,_that.reason,_that.decisionReason,_that.decidedAt,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? id,  String? status,  String? reason,  String? decisionReason,  String? decidedAt,  String? createdAt)  $default,) {final _that = this;
switch (_that) {
case _ReviewReportDto():
return $default(_that.id,_that.status,_that.reason,_that.decisionReason,_that.decidedAt,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? id,  String? status,  String? reason,  String? decisionReason,  String? decidedAt,  String? createdAt)?  $default,) {final _that = this;
switch (_that) {
case _ReviewReportDto() when $default != null:
return $default(_that.id,_that.status,_that.reason,_that.decisionReason,_that.decidedAt,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc


class _ReviewReportDto implements ReviewReportDto {
  const _ReviewReportDto({this.id, this.status, this.reason, this.decisionReason, this.decidedAt, this.createdAt});
  

@override final  String? id;
@override final  String? status;
@override final  String? reason;
@override final  String? decisionReason;
@override final  String? decidedAt;
@override final  String? createdAt;

/// Create a copy of ReviewReportDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReviewReportDtoCopyWith<_ReviewReportDto> get copyWith => __$ReviewReportDtoCopyWithImpl<_ReviewReportDto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReviewReportDto&&(identical(other.id, id) || other.id == id)&&(identical(other.status, status) || other.status == status)&&(identical(other.reason, reason) || other.reason == reason)&&(identical(other.decisionReason, decisionReason) || other.decisionReason == decisionReason)&&(identical(other.decidedAt, decidedAt) || other.decidedAt == decidedAt)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,status,reason,decisionReason,decidedAt,createdAt);
}

@override
String toString() {
    return 'ReviewReportDto(id: $id, status: $status, reason: $reason, decisionReason: $decisionReason, decidedAt: $decidedAt, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$ReviewReportDtoCopyWith<$Res> implements $ReviewReportDtoCopyWith<$Res> {
  factory _$ReviewReportDtoCopyWith(_ReviewReportDto value, $Res Function(_ReviewReportDto) _then) = __$ReviewReportDtoCopyWithImpl;
@override @useResult
$Res call({
 String? id, String? status, String? reason, String? decisionReason, String? decidedAt, String? createdAt
});




}
/// @nodoc
class __$ReviewReportDtoCopyWithImpl<$Res>
    implements _$ReviewReportDtoCopyWith<$Res> {
  __$ReviewReportDtoCopyWithImpl(this._self, this._then);

  final _ReviewReportDto _self;
  final $Res Function(_ReviewReportDto) _then;

/// Create a copy of ReviewReportDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? status = freezed,Object? reason = freezed,Object? decisionReason = freezed,Object? decidedAt = freezed,Object? createdAt = freezed,}) {
  return _then(_ReviewReportDto(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String?,reason: freezed == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String?,decisionReason: freezed == decisionReason ? _self.decisionReason : decisionReason // ignore: cast_nullable_to_non_nullable
as String?,decidedAt: freezed == decidedAt ? _self.decidedAt : decidedAt // ignore: cast_nullable_to_non_nullable
as String?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$SalonReviewDto {

 String? get id; String? get authorName; String? get initials; String? get publishedAt; List<String> get serviceNames; int? get rating; List<String> get highlights; String? get body; List<ReviewPhotoDto> get photos; String? get status; String? get takenDownReason; ReviewReplyDto? get reply; ReviewReportDto? get report; bool get authorAccountDeleted;
/// Create a copy of SalonReviewDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SalonReviewDtoCopyWith<SalonReviewDto> get copyWith => _$SalonReviewDtoCopyWithImpl<SalonReviewDto>(this as SalonReviewDto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SalonReviewDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SalonReviewDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.authorName, _this.authorName) || other.authorName == _this.authorName)&&(identical(other.initials, _this.initials) || other.initials == _this.initials)&&(identical(other.publishedAt, _this.publishedAt) || other.publishedAt == _this.publishedAt)&&const DeepCollectionEquality().equals(other.serviceNames, _this.serviceNames)&&(identical(other.rating, _this.rating) || other.rating == _this.rating)&&const DeepCollectionEquality().equals(other.highlights, _this.highlights)&&(identical(other.body, _this.body) || other.body == _this.body)&&const DeepCollectionEquality().equals(other.photos, _this.photos)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.takenDownReason, _this.takenDownReason) || other.takenDownReason == _this.takenDownReason)&&(identical(other.reply, _this.reply) || other.reply == _this.reply)&&(identical(other.report, _this.report) || other.report == _this.report)&&(identical(other.authorAccountDeleted, _this.authorAccountDeleted) || other.authorAccountDeleted == _this.authorAccountDeleted));
}


@override
int get hashCode {
  final _this = this as SalonReviewDto;
  return Object.hash(runtimeType,_this.id,_this.authorName,_this.initials,_this.publishedAt,const DeepCollectionEquality().hash(_this.serviceNames),_this.rating,const DeepCollectionEquality().hash(_this.highlights),_this.body,const DeepCollectionEquality().hash(_this.photos),_this.status,_this.takenDownReason,_this.reply,_this.report,_this.authorAccountDeleted);
}

@override
String toString() {
  final _this = this as SalonReviewDto;
  return 'SalonReviewDto(id: ${_this.id}, authorName: ${_this.authorName}, initials: ${_this.initials}, publishedAt: ${_this.publishedAt}, serviceNames: ${_this.serviceNames}, rating: ${_this.rating}, highlights: ${_this.highlights}, body: ${_this.body}, photos: ${_this.photos}, status: ${_this.status}, takenDownReason: ${_this.takenDownReason}, reply: ${_this.reply}, report: ${_this.report}, authorAccountDeleted: ${_this.authorAccountDeleted})';
}


}

/// @nodoc
abstract mixin class $SalonReviewDtoCopyWith<$Res>  {
  factory $SalonReviewDtoCopyWith(SalonReviewDto value, $Res Function(SalonReviewDto) _then) = _$SalonReviewDtoCopyWithImpl;
@useResult
$Res call({
 String? id, String? authorName, String? initials, String? publishedAt, List<String> serviceNames, int? rating, List<String> highlights, String? body, List<ReviewPhotoDto> photos, String? status, String? takenDownReason, ReviewReplyDto? reply, ReviewReportDto? report, bool authorAccountDeleted
});


$ReviewReplyDtoCopyWith<$Res>? get reply;$ReviewReportDtoCopyWith<$Res>? get report;

}
/// @nodoc
class _$SalonReviewDtoCopyWithImpl<$Res>
    implements $SalonReviewDtoCopyWith<$Res> {
  _$SalonReviewDtoCopyWithImpl(this._self, this._then);

  final SalonReviewDto _self;
  final $Res Function(SalonReviewDto) _then;

/// Create a copy of SalonReviewDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? authorName = freezed,Object? initials = freezed,Object? publishedAt = freezed,Object? serviceNames = null,Object? rating = freezed,Object? highlights = null,Object? body = freezed,Object? photos = null,Object? status = freezed,Object? takenDownReason = freezed,Object? reply = freezed,Object? report = freezed,Object? authorAccountDeleted = null,}) {
  return _then(SalonReviewDto(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,authorName: freezed == authorName ? _self.authorName : authorName // ignore: cast_nullable_to_non_nullable
as String?,initials: freezed == initials ? _self.initials : initials // ignore: cast_nullable_to_non_nullable
as String?,publishedAt: freezed == publishedAt ? _self.publishedAt : publishedAt // ignore: cast_nullable_to_non_nullable
as String?,serviceNames: null == serviceNames ? _self.serviceNames : serviceNames // ignore: cast_nullable_to_non_nullable
as List<String>,rating: freezed == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as int?,highlights: null == highlights ? _self.highlights : highlights // ignore: cast_nullable_to_non_nullable
as List<String>,body: freezed == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String?,photos: null == photos ? _self.photos : photos // ignore: cast_nullable_to_non_nullable
as List<ReviewPhotoDto>,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String?,takenDownReason: freezed == takenDownReason ? _self.takenDownReason : takenDownReason // ignore: cast_nullable_to_non_nullable
as String?,reply: freezed == reply ? _self.reply : reply // ignore: cast_nullable_to_non_nullable
as ReviewReplyDto?,report: freezed == report ? _self.report : report // ignore: cast_nullable_to_non_nullable
as ReviewReportDto?,authorAccountDeleted: null == authorAccountDeleted ? _self.authorAccountDeleted : authorAccountDeleted // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of SalonReviewDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ReviewReplyDtoCopyWith<$Res>? get reply {
    if (_self.reply == null) {
    return null;
  }

  return $ReviewReplyDtoCopyWith<$Res>(_self.reply!, (value) {
    return _then(_self.copyWith(reply: value));
  });
}/// Create a copy of SalonReviewDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ReviewReportDtoCopyWith<$Res>? get report {
    if (_self.report == null) {
    return null;
  }

  return $ReviewReportDtoCopyWith<$Res>(_self.report!, (value) {
    return _then(_self.copyWith(report: value));
  });
}
}


/// Adds pattern-matching-related methods to [SalonReviewDto].
extension SalonReviewDtoPatterns on SalonReviewDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SalonReviewDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SalonReviewDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SalonReviewDto value)  $default,){
final _that = this;
switch (_that) {
case _SalonReviewDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SalonReviewDto value)?  $default,){
final _that = this;
switch (_that) {
case _SalonReviewDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? id,  String? authorName,  String? initials,  String? publishedAt,  List<String> serviceNames,  int? rating,  List<String> highlights,  String? body,  List<ReviewPhotoDto> photos,  String? status,  String? takenDownReason,  ReviewReplyDto? reply,  ReviewReportDto? report,  bool authorAccountDeleted)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SalonReviewDto() when $default != null:
return $default(_that.id,_that.authorName,_that.initials,_that.publishedAt,_that.serviceNames,_that.rating,_that.highlights,_that.body,_that.photos,_that.status,_that.takenDownReason,_that.reply,_that.report,_that.authorAccountDeleted);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? id,  String? authorName,  String? initials,  String? publishedAt,  List<String> serviceNames,  int? rating,  List<String> highlights,  String? body,  List<ReviewPhotoDto> photos,  String? status,  String? takenDownReason,  ReviewReplyDto? reply,  ReviewReportDto? report,  bool authorAccountDeleted)  $default,) {final _that = this;
switch (_that) {
case _SalonReviewDto():
return $default(_that.id,_that.authorName,_that.initials,_that.publishedAt,_that.serviceNames,_that.rating,_that.highlights,_that.body,_that.photos,_that.status,_that.takenDownReason,_that.reply,_that.report,_that.authorAccountDeleted);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? id,  String? authorName,  String? initials,  String? publishedAt,  List<String> serviceNames,  int? rating,  List<String> highlights,  String? body,  List<ReviewPhotoDto> photos,  String? status,  String? takenDownReason,  ReviewReplyDto? reply,  ReviewReportDto? report,  bool authorAccountDeleted)?  $default,) {final _that = this;
switch (_that) {
case _SalonReviewDto() when $default != null:
return $default(_that.id,_that.authorName,_that.initials,_that.publishedAt,_that.serviceNames,_that.rating,_that.highlights,_that.body,_that.photos,_that.status,_that.takenDownReason,_that.reply,_that.report,_that.authorAccountDeleted);case _:
  return null;

}
}

}

/// @nodoc


class _SalonReviewDto implements SalonReviewDto {
  const _SalonReviewDto({this.id, this.authorName, this.initials, this.publishedAt,  List<String> serviceNames = const <String>[], this.rating,  List<String> highlights = const <String>[], this.body,  List<ReviewPhotoDto> photos = const <ReviewPhotoDto>[], this.status, this.takenDownReason, this.reply, this.report, this.authorAccountDeleted = false}): _serviceNames = serviceNames,_highlights = highlights,_photos = photos;
  

@override final  String? id;
@override final  String? authorName;
@override final  String? initials;
@override final  String? publishedAt;
 final  List<String> _serviceNames;
@override@JsonKey() List<String> get serviceNames {
  if (_serviceNames is EqualUnmodifiableListView) return _serviceNames;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_serviceNames);
}

@override final  int? rating;
 final  List<String> _highlights;
@override@JsonKey() List<String> get highlights {
  if (_highlights is EqualUnmodifiableListView) return _highlights;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_highlights);
}

@override final  String? body;
 final  List<ReviewPhotoDto> _photos;
@override@JsonKey() List<ReviewPhotoDto> get photos {
  if (_photos is EqualUnmodifiableListView) return _photos;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_photos);
}

@override final  String? status;
@override final  String? takenDownReason;
@override final  ReviewReplyDto? reply;
@override final  ReviewReportDto? report;
@override@JsonKey() final  bool authorAccountDeleted;

/// Create a copy of SalonReviewDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SalonReviewDtoCopyWith<_SalonReviewDto> get copyWith => __$SalonReviewDtoCopyWithImpl<_SalonReviewDto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SalonReviewDto&&(identical(other.id, id) || other.id == id)&&(identical(other.authorName, authorName) || other.authorName == authorName)&&(identical(other.initials, initials) || other.initials == initials)&&(identical(other.publishedAt, publishedAt) || other.publishedAt == publishedAt)&&const DeepCollectionEquality().equals(other.serviceNames, _serviceNames)&&(identical(other.rating, rating) || other.rating == rating)&&const DeepCollectionEquality().equals(other.highlights, _highlights)&&(identical(other.body, body) || other.body == body)&&const DeepCollectionEquality().equals(other.photos, _photos)&&(identical(other.status, status) || other.status == status)&&(identical(other.takenDownReason, takenDownReason) || other.takenDownReason == takenDownReason)&&(identical(other.reply, reply) || other.reply == reply)&&(identical(other.report, report) || other.report == report)&&(identical(other.authorAccountDeleted, authorAccountDeleted) || other.authorAccountDeleted == authorAccountDeleted));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,authorName,initials,publishedAt,const DeepCollectionEquality().hash(_serviceNames),rating,const DeepCollectionEquality().hash(_highlights),body,const DeepCollectionEquality().hash(_photos),status,takenDownReason,reply,report,authorAccountDeleted);
}

@override
String toString() {
    return 'SalonReviewDto(id: $id, authorName: $authorName, initials: $initials, publishedAt: $publishedAt, serviceNames: $serviceNames, rating: $rating, highlights: $highlights, body: $body, photos: $photos, status: $status, takenDownReason: $takenDownReason, reply: $reply, report: $report, authorAccountDeleted: $authorAccountDeleted)';
}


}

/// @nodoc
abstract mixin class _$SalonReviewDtoCopyWith<$Res> implements $SalonReviewDtoCopyWith<$Res> {
  factory _$SalonReviewDtoCopyWith(_SalonReviewDto value, $Res Function(_SalonReviewDto) _then) = __$SalonReviewDtoCopyWithImpl;
@override @useResult
$Res call({
 String? id, String? authorName, String? initials, String? publishedAt, List<String> serviceNames, int? rating, List<String> highlights, String? body, List<ReviewPhotoDto> photos, String? status, String? takenDownReason, ReviewReplyDto? reply, ReviewReportDto? report, bool authorAccountDeleted
});


@override $ReviewReplyDtoCopyWith<$Res>? get reply;@override $ReviewReportDtoCopyWith<$Res>? get report;

}
/// @nodoc
class __$SalonReviewDtoCopyWithImpl<$Res>
    implements _$SalonReviewDtoCopyWith<$Res> {
  __$SalonReviewDtoCopyWithImpl(this._self, this._then);

  final _SalonReviewDto _self;
  final $Res Function(_SalonReviewDto) _then;

/// Create a copy of SalonReviewDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? authorName = freezed,Object? initials = freezed,Object? publishedAt = freezed,Object? serviceNames = null,Object? rating = freezed,Object? highlights = null,Object? body = freezed,Object? photos = null,Object? status = freezed,Object? takenDownReason = freezed,Object? reply = freezed,Object? report = freezed,Object? authorAccountDeleted = null,}) {
  return _then(_SalonReviewDto(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,authorName: freezed == authorName ? _self.authorName : authorName // ignore: cast_nullable_to_non_nullable
as String?,initials: freezed == initials ? _self.initials : initials // ignore: cast_nullable_to_non_nullable
as String?,publishedAt: freezed == publishedAt ? _self.publishedAt : publishedAt // ignore: cast_nullable_to_non_nullable
as String?,serviceNames: null == serviceNames ? _self._serviceNames : serviceNames // ignore: cast_nullable_to_non_nullable
as List<String>,rating: freezed == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as int?,highlights: null == highlights ? _self._highlights : highlights // ignore: cast_nullable_to_non_nullable
as List<String>,body: freezed == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String?,photos: null == photos ? _self._photos : photos // ignore: cast_nullable_to_non_nullable
as List<ReviewPhotoDto>,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String?,takenDownReason: freezed == takenDownReason ? _self.takenDownReason : takenDownReason // ignore: cast_nullable_to_non_nullable
as String?,reply: freezed == reply ? _self.reply : reply // ignore: cast_nullable_to_non_nullable
as ReviewReplyDto?,report: freezed == report ? _self.report : report // ignore: cast_nullable_to_non_nullable
as ReviewReportDto?,authorAccountDeleted: null == authorAccountDeleted ? _self.authorAccountDeleted : authorAccountDeleted // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of SalonReviewDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ReviewReplyDtoCopyWith<$Res>? get reply {
    if (_self.reply == null) {
    return null;
  }

  return $ReviewReplyDtoCopyWith<$Res>(_self.reply!, (value) {
    return _then(_self.copyWith(reply: value));
  });
}/// Create a copy of SalonReviewDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ReviewReportDtoCopyWith<$Res>? get report {
    if (_self.report == null) {
    return null;
  }

  return $ReviewReportDtoCopyWith<$Res>(_self.report!, (value) {
    return _then(_self.copyWith(report: value));
  });
}
}

/// @nodoc
mixin _$SalonReviewsSummaryDto {

 double? get average; int get count; int get unanswered; int get publicThreshold;
/// Create a copy of SalonReviewsSummaryDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SalonReviewsSummaryDtoCopyWith<SalonReviewsSummaryDto> get copyWith => _$SalonReviewsSummaryDtoCopyWithImpl<SalonReviewsSummaryDto>(this as SalonReviewsSummaryDto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SalonReviewsSummaryDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SalonReviewsSummaryDto&&(identical(other.average, _this.average) || other.average == _this.average)&&(identical(other.count, _this.count) || other.count == _this.count)&&(identical(other.unanswered, _this.unanswered) || other.unanswered == _this.unanswered)&&(identical(other.publicThreshold, _this.publicThreshold) || other.publicThreshold == _this.publicThreshold));
}


@override
int get hashCode {
  final _this = this as SalonReviewsSummaryDto;
  return Object.hash(runtimeType,_this.average,_this.count,_this.unanswered,_this.publicThreshold);
}

@override
String toString() {
  final _this = this as SalonReviewsSummaryDto;
  return 'SalonReviewsSummaryDto(average: ${_this.average}, count: ${_this.count}, unanswered: ${_this.unanswered}, publicThreshold: ${_this.publicThreshold})';
}


}

/// @nodoc
abstract mixin class $SalonReviewsSummaryDtoCopyWith<$Res>  {
  factory $SalonReviewsSummaryDtoCopyWith(SalonReviewsSummaryDto value, $Res Function(SalonReviewsSummaryDto) _then) = _$SalonReviewsSummaryDtoCopyWithImpl;
@useResult
$Res call({
 double? average, int count, int unanswered, int publicThreshold
});




}
/// @nodoc
class _$SalonReviewsSummaryDtoCopyWithImpl<$Res>
    implements $SalonReviewsSummaryDtoCopyWith<$Res> {
  _$SalonReviewsSummaryDtoCopyWithImpl(this._self, this._then);

  final SalonReviewsSummaryDto _self;
  final $Res Function(SalonReviewsSummaryDto) _then;

/// Create a copy of SalonReviewsSummaryDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? average = freezed,Object? count = null,Object? unanswered = null,Object? publicThreshold = null,}) {
  return _then(SalonReviewsSummaryDto(
average: freezed == average ? _self.average : average // ignore: cast_nullable_to_non_nullable
as double?,count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,unanswered: null == unanswered ? _self.unanswered : unanswered // ignore: cast_nullable_to_non_nullable
as int,publicThreshold: null == publicThreshold ? _self.publicThreshold : publicThreshold // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [SalonReviewsSummaryDto].
extension SalonReviewsSummaryDtoPatterns on SalonReviewsSummaryDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SalonReviewsSummaryDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SalonReviewsSummaryDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SalonReviewsSummaryDto value)  $default,){
final _that = this;
switch (_that) {
case _SalonReviewsSummaryDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SalonReviewsSummaryDto value)?  $default,){
final _that = this;
switch (_that) {
case _SalonReviewsSummaryDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( double? average,  int count,  int unanswered,  int publicThreshold)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SalonReviewsSummaryDto() when $default != null:
return $default(_that.average,_that.count,_that.unanswered,_that.publicThreshold);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( double? average,  int count,  int unanswered,  int publicThreshold)  $default,) {final _that = this;
switch (_that) {
case _SalonReviewsSummaryDto():
return $default(_that.average,_that.count,_that.unanswered,_that.publicThreshold);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( double? average,  int count,  int unanswered,  int publicThreshold)?  $default,) {final _that = this;
switch (_that) {
case _SalonReviewsSummaryDto() when $default != null:
return $default(_that.average,_that.count,_that.unanswered,_that.publicThreshold);case _:
  return null;

}
}

}

/// @nodoc


class _SalonReviewsSummaryDto implements SalonReviewsSummaryDto {
  const _SalonReviewsSummaryDto({this.average, this.count = 0, this.unanswered = 0, this.publicThreshold = 3});
  

@override final  double? average;
@override@JsonKey() final  int count;
@override@JsonKey() final  int unanswered;
@override@JsonKey() final  int publicThreshold;

/// Create a copy of SalonReviewsSummaryDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SalonReviewsSummaryDtoCopyWith<_SalonReviewsSummaryDto> get copyWith => __$SalonReviewsSummaryDtoCopyWithImpl<_SalonReviewsSummaryDto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SalonReviewsSummaryDto&&(identical(other.average, average) || other.average == average)&&(identical(other.count, count) || other.count == count)&&(identical(other.unanswered, unanswered) || other.unanswered == unanswered)&&(identical(other.publicThreshold, publicThreshold) || other.publicThreshold == publicThreshold));
}


@override
int get hashCode {
    return Object.hash(runtimeType,average,count,unanswered,publicThreshold);
}

@override
String toString() {
    return 'SalonReviewsSummaryDto(average: $average, count: $count, unanswered: $unanswered, publicThreshold: $publicThreshold)';
}


}

/// @nodoc
abstract mixin class _$SalonReviewsSummaryDtoCopyWith<$Res> implements $SalonReviewsSummaryDtoCopyWith<$Res> {
  factory _$SalonReviewsSummaryDtoCopyWith(_SalonReviewsSummaryDto value, $Res Function(_SalonReviewsSummaryDto) _then) = __$SalonReviewsSummaryDtoCopyWithImpl;
@override @useResult
$Res call({
 double? average, int count, int unanswered, int publicThreshold
});




}
/// @nodoc
class __$SalonReviewsSummaryDtoCopyWithImpl<$Res>
    implements _$SalonReviewsSummaryDtoCopyWith<$Res> {
  __$SalonReviewsSummaryDtoCopyWithImpl(this._self, this._then);

  final _SalonReviewsSummaryDto _self;
  final $Res Function(_SalonReviewsSummaryDto) _then;

/// Create a copy of SalonReviewsSummaryDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? average = freezed,Object? count = null,Object? unanswered = null,Object? publicThreshold = null,}) {
  return _then(_SalonReviewsSummaryDto(
average: freezed == average ? _self.average : average // ignore: cast_nullable_to_non_nullable
as double?,count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,unanswered: null == unanswered ? _self.unanswered : unanswered // ignore: cast_nullable_to_non_nullable
as int,publicThreshold: null == publicThreshold ? _self.publicThreshold : publicThreshold // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc
mixin _$SalonReviewsPageDto {

 String? get role; bool get canReply; SalonReviewsSummaryDto get summary; List<SalonReviewDto> get reviews; String? get nextCursor;
/// Create a copy of SalonReviewsPageDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SalonReviewsPageDtoCopyWith<SalonReviewsPageDto> get copyWith => _$SalonReviewsPageDtoCopyWithImpl<SalonReviewsPageDto>(this as SalonReviewsPageDto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SalonReviewsPageDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SalonReviewsPageDto&&(identical(other.role, _this.role) || other.role == _this.role)&&(identical(other.canReply, _this.canReply) || other.canReply == _this.canReply)&&(identical(other.summary, _this.summary) || other.summary == _this.summary)&&const DeepCollectionEquality().equals(other.reviews, _this.reviews)&&(identical(other.nextCursor, _this.nextCursor) || other.nextCursor == _this.nextCursor));
}


@override
int get hashCode {
  final _this = this as SalonReviewsPageDto;
  return Object.hash(runtimeType,_this.role,_this.canReply,_this.summary,const DeepCollectionEquality().hash(_this.reviews),_this.nextCursor);
}

@override
String toString() {
  final _this = this as SalonReviewsPageDto;
  return 'SalonReviewsPageDto(role: ${_this.role}, canReply: ${_this.canReply}, summary: ${_this.summary}, reviews: ${_this.reviews}, nextCursor: ${_this.nextCursor})';
}


}

/// @nodoc
abstract mixin class $SalonReviewsPageDtoCopyWith<$Res>  {
  factory $SalonReviewsPageDtoCopyWith(SalonReviewsPageDto value, $Res Function(SalonReviewsPageDto) _then) = _$SalonReviewsPageDtoCopyWithImpl;
@useResult
$Res call({
 String? role, bool canReply, SalonReviewsSummaryDto summary, List<SalonReviewDto> reviews, String? nextCursor
});


$SalonReviewsSummaryDtoCopyWith<$Res> get summary;

}
/// @nodoc
class _$SalonReviewsPageDtoCopyWithImpl<$Res>
    implements $SalonReviewsPageDtoCopyWith<$Res> {
  _$SalonReviewsPageDtoCopyWithImpl(this._self, this._then);

  final SalonReviewsPageDto _self;
  final $Res Function(SalonReviewsPageDto) _then;

/// Create a copy of SalonReviewsPageDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? role = freezed,Object? canReply = null,Object? summary = null,Object? reviews = null,Object? nextCursor = freezed,}) {
  return _then(SalonReviewsPageDto(
role: freezed == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as String?,canReply: null == canReply ? _self.canReply : canReply // ignore: cast_nullable_to_non_nullable
as bool,summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as SalonReviewsSummaryDto,reviews: null == reviews ? _self.reviews : reviews // ignore: cast_nullable_to_non_nullable
as List<SalonReviewDto>,nextCursor: freezed == nextCursor ? _self.nextCursor : nextCursor // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of SalonReviewsPageDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SalonReviewsSummaryDtoCopyWith<$Res> get summary {
  
  return $SalonReviewsSummaryDtoCopyWith<$Res>(_self.summary, (value) {
    return _then(_self.copyWith(summary: value));
  });
}
}


/// Adds pattern-matching-related methods to [SalonReviewsPageDto].
extension SalonReviewsPageDtoPatterns on SalonReviewsPageDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SalonReviewsPageDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SalonReviewsPageDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SalonReviewsPageDto value)  $default,){
final _that = this;
switch (_that) {
case _SalonReviewsPageDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SalonReviewsPageDto value)?  $default,){
final _that = this;
switch (_that) {
case _SalonReviewsPageDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? role,  bool canReply,  SalonReviewsSummaryDto summary,  List<SalonReviewDto> reviews,  String? nextCursor)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SalonReviewsPageDto() when $default != null:
return $default(_that.role,_that.canReply,_that.summary,_that.reviews,_that.nextCursor);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? role,  bool canReply,  SalonReviewsSummaryDto summary,  List<SalonReviewDto> reviews,  String? nextCursor)  $default,) {final _that = this;
switch (_that) {
case _SalonReviewsPageDto():
return $default(_that.role,_that.canReply,_that.summary,_that.reviews,_that.nextCursor);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? role,  bool canReply,  SalonReviewsSummaryDto summary,  List<SalonReviewDto> reviews,  String? nextCursor)?  $default,) {final _that = this;
switch (_that) {
case _SalonReviewsPageDto() when $default != null:
return $default(_that.role,_that.canReply,_that.summary,_that.reviews,_that.nextCursor);case _:
  return null;

}
}

}

/// @nodoc


class _SalonReviewsPageDto implements SalonReviewsPageDto {
  const _SalonReviewsPageDto({this.role, this.canReply = false, this.summary = const SalonReviewsSummaryDto(),  List<SalonReviewDto> reviews = const <SalonReviewDto>[], this.nextCursor}): _reviews = reviews;
  

@override final  String? role;
@override@JsonKey() final  bool canReply;
@override@JsonKey() final  SalonReviewsSummaryDto summary;
 final  List<SalonReviewDto> _reviews;
@override@JsonKey() List<SalonReviewDto> get reviews {
  if (_reviews is EqualUnmodifiableListView) return _reviews;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_reviews);
}

@override final  String? nextCursor;

/// Create a copy of SalonReviewsPageDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SalonReviewsPageDtoCopyWith<_SalonReviewsPageDto> get copyWith => __$SalonReviewsPageDtoCopyWithImpl<_SalonReviewsPageDto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SalonReviewsPageDto&&(identical(other.role, role) || other.role == role)&&(identical(other.canReply, canReply) || other.canReply == canReply)&&(identical(other.summary, summary) || other.summary == summary)&&const DeepCollectionEquality().equals(other.reviews, _reviews)&&(identical(other.nextCursor, nextCursor) || other.nextCursor == nextCursor));
}


@override
int get hashCode {
    return Object.hash(runtimeType,role,canReply,summary,const DeepCollectionEquality().hash(_reviews),nextCursor);
}

@override
String toString() {
    return 'SalonReviewsPageDto(role: $role, canReply: $canReply, summary: $summary, reviews: $reviews, nextCursor: $nextCursor)';
}


}

/// @nodoc
abstract mixin class _$SalonReviewsPageDtoCopyWith<$Res> implements $SalonReviewsPageDtoCopyWith<$Res> {
  factory _$SalonReviewsPageDtoCopyWith(_SalonReviewsPageDto value, $Res Function(_SalonReviewsPageDto) _then) = __$SalonReviewsPageDtoCopyWithImpl;
@override @useResult
$Res call({
 String? role, bool canReply, SalonReviewsSummaryDto summary, List<SalonReviewDto> reviews, String? nextCursor
});


@override $SalonReviewsSummaryDtoCopyWith<$Res> get summary;

}
/// @nodoc
class __$SalonReviewsPageDtoCopyWithImpl<$Res>
    implements _$SalonReviewsPageDtoCopyWith<$Res> {
  __$SalonReviewsPageDtoCopyWithImpl(this._self, this._then);

  final _SalonReviewsPageDto _self;
  final $Res Function(_SalonReviewsPageDto) _then;

/// Create a copy of SalonReviewsPageDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? role = freezed,Object? canReply = null,Object? summary = null,Object? reviews = null,Object? nextCursor = freezed,}) {
  return _then(_SalonReviewsPageDto(
role: freezed == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as String?,canReply: null == canReply ? _self.canReply : canReply // ignore: cast_nullable_to_non_nullable
as bool,summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as SalonReviewsSummaryDto,reviews: null == reviews ? _self._reviews : reviews // ignore: cast_nullable_to_non_nullable
as List<SalonReviewDto>,nextCursor: freezed == nextCursor ? _self.nextCursor : nextCursor // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of SalonReviewsPageDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SalonReviewsSummaryDtoCopyWith<$Res> get summary {
  
  return $SalonReviewsSummaryDtoCopyWith<$Res>(_self.summary, (value) {
    return _then(_self.copyWith(summary: value));
  });
}
}

/// @nodoc
mixin _$PlaceReviewStatsDto {

 List<int>? get starCounts; List<(String, int,)> get topHighlights; String? get timezone;
/// Create a copy of PlaceReviewStatsDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlaceReviewStatsDtoCopyWith<PlaceReviewStatsDto> get copyWith => _$PlaceReviewStatsDtoCopyWithImpl<PlaceReviewStatsDto>(this as PlaceReviewStatsDto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PlaceReviewStatsDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlaceReviewStatsDto&&const DeepCollectionEquality().equals(other.starCounts, _this.starCounts)&&const DeepCollectionEquality().equals(other.topHighlights, _this.topHighlights)&&(identical(other.timezone, _this.timezone) || other.timezone == _this.timezone));
}


@override
int get hashCode {
  final _this = this as PlaceReviewStatsDto;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.starCounts),const DeepCollectionEquality().hash(_this.topHighlights),_this.timezone);
}

@override
String toString() {
  final _this = this as PlaceReviewStatsDto;
  return 'PlaceReviewStatsDto(starCounts: ${_this.starCounts}, topHighlights: ${_this.topHighlights}, timezone: ${_this.timezone})';
}


}

/// @nodoc
abstract mixin class $PlaceReviewStatsDtoCopyWith<$Res>  {
  factory $PlaceReviewStatsDtoCopyWith(PlaceReviewStatsDto value, $Res Function(PlaceReviewStatsDto) _then) = _$PlaceReviewStatsDtoCopyWithImpl;
@useResult
$Res call({
 List<int>? starCounts, List<(String, int,)> topHighlights, String? timezone
});




}
/// @nodoc
class _$PlaceReviewStatsDtoCopyWithImpl<$Res>
    implements $PlaceReviewStatsDtoCopyWith<$Res> {
  _$PlaceReviewStatsDtoCopyWithImpl(this._self, this._then);

  final PlaceReviewStatsDto _self;
  final $Res Function(PlaceReviewStatsDto) _then;

/// Create a copy of PlaceReviewStatsDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? starCounts = freezed,Object? topHighlights = null,Object? timezone = freezed,}) {
  return _then(PlaceReviewStatsDto(
starCounts: freezed == starCounts ? _self.starCounts : starCounts // ignore: cast_nullable_to_non_nullable
as List<int>?,topHighlights: null == topHighlights ? _self.topHighlights : topHighlights // ignore: cast_nullable_to_non_nullable
as List<(String, int,)>,timezone: freezed == timezone ? _self.timezone : timezone // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [PlaceReviewStatsDto].
extension PlaceReviewStatsDtoPatterns on PlaceReviewStatsDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PlaceReviewStatsDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PlaceReviewStatsDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PlaceReviewStatsDto value)  $default,){
final _that = this;
switch (_that) {
case _PlaceReviewStatsDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PlaceReviewStatsDto value)?  $default,){
final _that = this;
switch (_that) {
case _PlaceReviewStatsDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<int>? starCounts,  List<(String, int,)> topHighlights,  String? timezone)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PlaceReviewStatsDto() when $default != null:
return $default(_that.starCounts,_that.topHighlights,_that.timezone);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<int>? starCounts,  List<(String, int,)> topHighlights,  String? timezone)  $default,) {final _that = this;
switch (_that) {
case _PlaceReviewStatsDto():
return $default(_that.starCounts,_that.topHighlights,_that.timezone);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<int>? starCounts,  List<(String, int,)> topHighlights,  String? timezone)?  $default,) {final _that = this;
switch (_that) {
case _PlaceReviewStatsDto() when $default != null:
return $default(_that.starCounts,_that.topHighlights,_that.timezone);case _:
  return null;

}
}

}

/// @nodoc


class _PlaceReviewStatsDto implements PlaceReviewStatsDto {
  const _PlaceReviewStatsDto({ List<int>? starCounts,  List<(String, int,)> topHighlights = const <(String, int)>[], this.timezone}): _starCounts = starCounts,_topHighlights = topHighlights;
  

 final  List<int>? _starCounts;
@override List<int>? get starCounts {
  final value = _starCounts;
  if (value == null) return null;
  if (_starCounts is EqualUnmodifiableListView) return _starCounts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

 final  List<(String, int,)> _topHighlights;
@override@JsonKey() List<(String, int,)> get topHighlights {
  if (_topHighlights is EqualUnmodifiableListView) return _topHighlights;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_topHighlights);
}

@override final  String? timezone;

/// Create a copy of PlaceReviewStatsDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PlaceReviewStatsDtoCopyWith<_PlaceReviewStatsDto> get copyWith => __$PlaceReviewStatsDtoCopyWithImpl<_PlaceReviewStatsDto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PlaceReviewStatsDto&&const DeepCollectionEquality().equals(other.starCounts, _starCounts)&&const DeepCollectionEquality().equals(other.topHighlights, _topHighlights)&&(identical(other.timezone, timezone) || other.timezone == timezone));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_starCounts),const DeepCollectionEquality().hash(_topHighlights),timezone);
}

@override
String toString() {
    return 'PlaceReviewStatsDto(starCounts: $starCounts, topHighlights: $topHighlights, timezone: $timezone)';
}


}

/// @nodoc
abstract mixin class _$PlaceReviewStatsDtoCopyWith<$Res> implements $PlaceReviewStatsDtoCopyWith<$Res> {
  factory _$PlaceReviewStatsDtoCopyWith(_PlaceReviewStatsDto value, $Res Function(_PlaceReviewStatsDto) _then) = __$PlaceReviewStatsDtoCopyWithImpl;
@override @useResult
$Res call({
 List<int>? starCounts, List<(String, int,)> topHighlights, String? timezone
});




}
/// @nodoc
class __$PlaceReviewStatsDtoCopyWithImpl<$Res>
    implements _$PlaceReviewStatsDtoCopyWith<$Res> {
  __$PlaceReviewStatsDtoCopyWithImpl(this._self, this._then);

  final _PlaceReviewStatsDto _self;
  final $Res Function(_PlaceReviewStatsDto) _then;

/// Create a copy of PlaceReviewStatsDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? starCounts = freezed,Object? topHighlights = null,Object? timezone = freezed,}) {
  return _then(_PlaceReviewStatsDto(
starCounts: freezed == starCounts ? _self._starCounts : starCounts // ignore: cast_nullable_to_non_nullable
as List<int>?,topHighlights: null == topHighlights ? _self._topHighlights : topHighlights // ignore: cast_nullable_to_non_nullable
as List<(String, int,)>,timezone: freezed == timezone ? _self.timezone : timezone // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
