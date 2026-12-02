// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'review_context.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ReviewPlace {

 String get id; String get slug; String get name;/// The two letters shown while the place has no logo: "BF".
 String get initials;/// The color of the place, as 0xAARRGGBB; only on details (DS-02).
 int get accentColor;/// The address of the logo; null shows the initials.
 String? get logoUrl;
/// Create a copy of ReviewPlace
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReviewPlaceCopyWith<ReviewPlace> get copyWith => _$ReviewPlaceCopyWithImpl<ReviewPlace>(this as ReviewPlace, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ReviewPlace;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReviewPlace&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.slug, _this.slug) || other.slug == _this.slug)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.initials, _this.initials) || other.initials == _this.initials)&&(identical(other.accentColor, _this.accentColor) || other.accentColor == _this.accentColor)&&(identical(other.logoUrl, _this.logoUrl) || other.logoUrl == _this.logoUrl));
}


@override
int get hashCode {
  final _this = this as ReviewPlace;
  return Object.hash(runtimeType,_this.id,_this.slug,_this.name,_this.initials,_this.accentColor,_this.logoUrl);
}

@override
String toString() {
  final _this = this as ReviewPlace;
  return 'ReviewPlace(id: ${_this.id}, slug: ${_this.slug}, name: ${_this.name}, initials: ${_this.initials}, accentColor: ${_this.accentColor}, logoUrl: ${_this.logoUrl})';
}


}

/// @nodoc
abstract mixin class $ReviewPlaceCopyWith<$Res>  {
  factory $ReviewPlaceCopyWith(ReviewPlace value, $Res Function(ReviewPlace) _then) = _$ReviewPlaceCopyWithImpl;
@useResult
$Res call({
 String id, String slug, String name, String initials, int accentColor, String? logoUrl
});




}
/// @nodoc
class _$ReviewPlaceCopyWithImpl<$Res>
    implements $ReviewPlaceCopyWith<$Res> {
  _$ReviewPlaceCopyWithImpl(this._self, this._then);

  final ReviewPlace _self;
  final $Res Function(ReviewPlace) _then;

/// Create a copy of ReviewPlace
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? slug = null,Object? name = null,Object? initials = null,Object? accentColor = null,Object? logoUrl = freezed,}) {
  return _then(ReviewPlace(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,initials: null == initials ? _self.initials : initials // ignore: cast_nullable_to_non_nullable
as String,accentColor: null == accentColor ? _self.accentColor : accentColor // ignore: cast_nullable_to_non_nullable
as int,logoUrl: freezed == logoUrl ? _self.logoUrl : logoUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ReviewPlace].
extension ReviewPlacePatterns on ReviewPlace {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ReviewPlace value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReviewPlace() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ReviewPlace value)  $default,){
final _that = this;
switch (_that) {
case _ReviewPlace():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ReviewPlace value)?  $default,){
final _that = this;
switch (_that) {
case _ReviewPlace() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String slug,  String name,  String initials,  int accentColor,  String? logoUrl)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ReviewPlace() when $default != null:
return $default(_that.id,_that.slug,_that.name,_that.initials,_that.accentColor,_that.logoUrl);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String slug,  String name,  String initials,  int accentColor,  String? logoUrl)  $default,) {final _that = this;
switch (_that) {
case _ReviewPlace():
return $default(_that.id,_that.slug,_that.name,_that.initials,_that.accentColor,_that.logoUrl);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String slug,  String name,  String initials,  int accentColor,  String? logoUrl)?  $default,) {final _that = this;
switch (_that) {
case _ReviewPlace() when $default != null:
return $default(_that.id,_that.slug,_that.name,_that.initials,_that.accentColor,_that.logoUrl);case _:
  return null;

}
}

}

/// @nodoc


class _ReviewPlace implements ReviewPlace {
  const _ReviewPlace({required this.id, required this.slug, required this.name, required this.initials, required this.accentColor, this.logoUrl});
  

@override final  String id;
@override final  String slug;
@override final  String name;
/// The two letters shown while the place has no logo: "BF".
@override final  String initials;
/// The color of the place, as 0xAARRGGBB; only on details (DS-02).
@override final  int accentColor;
/// The address of the logo; null shows the initials.
@override final  String? logoUrl;

/// Create a copy of ReviewPlace
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReviewPlaceCopyWith<_ReviewPlace> get copyWith => __$ReviewPlaceCopyWithImpl<_ReviewPlace>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReviewPlace&&(identical(other.id, id) || other.id == id)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.name, name) || other.name == name)&&(identical(other.initials, initials) || other.initials == initials)&&(identical(other.accentColor, accentColor) || other.accentColor == accentColor)&&(identical(other.logoUrl, logoUrl) || other.logoUrl == logoUrl));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,slug,name,initials,accentColor,logoUrl);
}

@override
String toString() {
    return 'ReviewPlace(id: $id, slug: $slug, name: $name, initials: $initials, accentColor: $accentColor, logoUrl: $logoUrl)';
}


}

/// @nodoc
abstract mixin class _$ReviewPlaceCopyWith<$Res> implements $ReviewPlaceCopyWith<$Res> {
  factory _$ReviewPlaceCopyWith(_ReviewPlace value, $Res Function(_ReviewPlace) _then) = __$ReviewPlaceCopyWithImpl;
@override @useResult
$Res call({
 String id, String slug, String name, String initials, int accentColor, String? logoUrl
});




}
/// @nodoc
class __$ReviewPlaceCopyWithImpl<$Res>
    implements _$ReviewPlaceCopyWith<$Res> {
  __$ReviewPlaceCopyWithImpl(this._self, this._then);

  final _ReviewPlace _self;
  final $Res Function(_ReviewPlace) _then;

/// Create a copy of ReviewPlace
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? slug = null,Object? name = null,Object? initials = null,Object? accentColor = null,Object? logoUrl = freezed,}) {
  return _then(_ReviewPlace(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,initials: null == initials ? _self.initials : initials // ignore: cast_nullable_to_non_nullable
as String,accentColor: null == accentColor ? _self.accentColor : accentColor // ignore: cast_nullable_to_non_nullable
as int,logoUrl: freezed == logoUrl ? _self.logoUrl : logoUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$ReviewContext {

 String get appointmentId; ReviewContextState get state; ReviewPlace get place;/// The names of the services, in order.
 List<String> get services;/// Until when the visit can be reviewed, in the time zone of the place.
 ZonedDateTime? get deadline;/// Her review, with [ReviewContextState.reviewed].
 MyReview? get review;
/// Create a copy of ReviewContext
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReviewContextCopyWith<ReviewContext> get copyWith => _$ReviewContextCopyWithImpl<ReviewContext>(this as ReviewContext, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ReviewContext;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReviewContext&&(identical(other.appointmentId, _this.appointmentId) || other.appointmentId == _this.appointmentId)&&(identical(other.state, _this.state) || other.state == _this.state)&&(identical(other.place, _this.place) || other.place == _this.place)&&const DeepCollectionEquality().equals(other.services, _this.services)&&(identical(other.deadline, _this.deadline) || other.deadline == _this.deadline)&&(identical(other.review, _this.review) || other.review == _this.review));
}


@override
int get hashCode {
  final _this = this as ReviewContext;
  return Object.hash(runtimeType,_this.appointmentId,_this.state,_this.place,const DeepCollectionEquality().hash(_this.services),_this.deadline,_this.review);
}

@override
String toString() {
  final _this = this as ReviewContext;
  return 'ReviewContext(appointmentId: ${_this.appointmentId}, state: ${_this.state}, place: ${_this.place}, services: ${_this.services}, deadline: ${_this.deadline}, review: ${_this.review})';
}


}

/// @nodoc
abstract mixin class $ReviewContextCopyWith<$Res>  {
  factory $ReviewContextCopyWith(ReviewContext value, $Res Function(ReviewContext) _then) = _$ReviewContextCopyWithImpl;
@useResult
$Res call({
 String appointmentId, ReviewContextState state, ReviewPlace place, List<String> services, ZonedDateTime? deadline, MyReview? review
});


$ReviewPlaceCopyWith<$Res> get place;$MyReviewCopyWith<$Res>? get review;

}
/// @nodoc
class _$ReviewContextCopyWithImpl<$Res>
    implements $ReviewContextCopyWith<$Res> {
  _$ReviewContextCopyWithImpl(this._self, this._then);

  final ReviewContext _self;
  final $Res Function(ReviewContext) _then;

/// Create a copy of ReviewContext
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? appointmentId = null,Object? state = null,Object? place = null,Object? services = null,Object? deadline = freezed,Object? review = freezed,}) {
  return _then(ReviewContext(
appointmentId: null == appointmentId ? _self.appointmentId : appointmentId // ignore: cast_nullable_to_non_nullable
as String,state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as ReviewContextState,place: null == place ? _self.place : place // ignore: cast_nullable_to_non_nullable
as ReviewPlace,services: null == services ? _self.services : services // ignore: cast_nullable_to_non_nullable
as List<String>,deadline: freezed == deadline ? _self.deadline : deadline // ignore: cast_nullable_to_non_nullable
as ZonedDateTime?,review: freezed == review ? _self.review : review // ignore: cast_nullable_to_non_nullable
as MyReview?,
  ));
}
/// Create a copy of ReviewContext
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ReviewPlaceCopyWith<$Res> get place {
  
  return $ReviewPlaceCopyWith<$Res>(_self.place, (value) {
    return _then(_self.copyWith(place: value));
  });
}/// Create a copy of ReviewContext
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MyReviewCopyWith<$Res>? get review {
    if (_self.review == null) {
    return null;
  }

  return $MyReviewCopyWith<$Res>(_self.review!, (value) {
    return _then(_self.copyWith(review: value));
  });
}
}


/// Adds pattern-matching-related methods to [ReviewContext].
extension ReviewContextPatterns on ReviewContext {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ReviewContext value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReviewContext() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ReviewContext value)  $default,){
final _that = this;
switch (_that) {
case _ReviewContext():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ReviewContext value)?  $default,){
final _that = this;
switch (_that) {
case _ReviewContext() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String appointmentId,  ReviewContextState state,  ReviewPlace place,  List<String> services,  ZonedDateTime? deadline,  MyReview? review)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ReviewContext() when $default != null:
return $default(_that.appointmentId,_that.state,_that.place,_that.services,_that.deadline,_that.review);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String appointmentId,  ReviewContextState state,  ReviewPlace place,  List<String> services,  ZonedDateTime? deadline,  MyReview? review)  $default,) {final _that = this;
switch (_that) {
case _ReviewContext():
return $default(_that.appointmentId,_that.state,_that.place,_that.services,_that.deadline,_that.review);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String appointmentId,  ReviewContextState state,  ReviewPlace place,  List<String> services,  ZonedDateTime? deadline,  MyReview? review)?  $default,) {final _that = this;
switch (_that) {
case _ReviewContext() when $default != null:
return $default(_that.appointmentId,_that.state,_that.place,_that.services,_that.deadline,_that.review);case _:
  return null;

}
}

}

/// @nodoc


class _ReviewContext implements ReviewContext {
  const _ReviewContext({required this.appointmentId, required this.state, required this.place, required  List<String> services, this.deadline, this.review}): _services = services;
  

@override final  String appointmentId;
@override final  ReviewContextState state;
@override final  ReviewPlace place;
/// The names of the services, in order.
 final  List<String> _services;
/// The names of the services, in order.
@override List<String> get services {
  if (_services is EqualUnmodifiableListView) return _services;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_services);
}

/// Until when the visit can be reviewed, in the time zone of the place.
@override final  ZonedDateTime? deadline;
/// Her review, with [ReviewContextState.reviewed].
@override final  MyReview? review;

/// Create a copy of ReviewContext
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReviewContextCopyWith<_ReviewContext> get copyWith => __$ReviewContextCopyWithImpl<_ReviewContext>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReviewContext&&(identical(other.appointmentId, appointmentId) || other.appointmentId == appointmentId)&&(identical(other.state, state) || other.state == state)&&(identical(other.place, place) || other.place == place)&&const DeepCollectionEquality().equals(other.services, _services)&&(identical(other.deadline, deadline) || other.deadline == deadline)&&(identical(other.review, review) || other.review == review));
}


@override
int get hashCode {
    return Object.hash(runtimeType,appointmentId,state,place,const DeepCollectionEquality().hash(_services),deadline,review);
}

@override
String toString() {
    return 'ReviewContext(appointmentId: $appointmentId, state: $state, place: $place, services: $services, deadline: $deadline, review: $review)';
}


}

/// @nodoc
abstract mixin class _$ReviewContextCopyWith<$Res> implements $ReviewContextCopyWith<$Res> {
  factory _$ReviewContextCopyWith(_ReviewContext value, $Res Function(_ReviewContext) _then) = __$ReviewContextCopyWithImpl;
@override @useResult
$Res call({
 String appointmentId, ReviewContextState state, ReviewPlace place, List<String> services, ZonedDateTime? deadline, MyReview? review
});


@override $ReviewPlaceCopyWith<$Res> get place;@override $MyReviewCopyWith<$Res>? get review;

}
/// @nodoc
class __$ReviewContextCopyWithImpl<$Res>
    implements _$ReviewContextCopyWith<$Res> {
  __$ReviewContextCopyWithImpl(this._self, this._then);

  final _ReviewContext _self;
  final $Res Function(_ReviewContext) _then;

/// Create a copy of ReviewContext
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? appointmentId = null,Object? state = null,Object? place = null,Object? services = null,Object? deadline = freezed,Object? review = freezed,}) {
  return _then(_ReviewContext(
appointmentId: null == appointmentId ? _self.appointmentId : appointmentId // ignore: cast_nullable_to_non_nullable
as String,state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as ReviewContextState,place: null == place ? _self.place : place // ignore: cast_nullable_to_non_nullable
as ReviewPlace,services: null == services ? _self._services : services // ignore: cast_nullable_to_non_nullable
as List<String>,deadline: freezed == deadline ? _self.deadline : deadline // ignore: cast_nullable_to_non_nullable
as ZonedDateTime?,review: freezed == review ? _self.review : review // ignore: cast_nullable_to_non_nullable
as MyReview?,
  ));
}

/// Create a copy of ReviewContext
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ReviewPlaceCopyWith<$Res> get place {
  
  return $ReviewPlaceCopyWith<$Res>(_self.place, (value) {
    return _then(_self.copyWith(place: value));
  });
}/// Create a copy of ReviewContext
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MyReviewCopyWith<$Res>? get review {
    if (_self.review == null) {
    return null;
  }

  return $MyReviewCopyWith<$Res>(_self.review!, (value) {
    return _then(_self.copyWith(review: value));
  });
}
}

// dart format on
