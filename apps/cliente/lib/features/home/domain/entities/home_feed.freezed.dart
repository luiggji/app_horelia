// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'home_feed.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RebookSuggestion {

 String get serviceName; String get placeName; String get placeSlug;/// Where the photo of the service is: an asset path or a URL.
 String get imageRef;
/// Create a copy of RebookSuggestion
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RebookSuggestionCopyWith<RebookSuggestion> get copyWith => _$RebookSuggestionCopyWithImpl<RebookSuggestion>(this as RebookSuggestion, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RebookSuggestion;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RebookSuggestion&&(identical(other.serviceName, _this.serviceName) || other.serviceName == _this.serviceName)&&(identical(other.placeName, _this.placeName) || other.placeName == _this.placeName)&&(identical(other.placeSlug, _this.placeSlug) || other.placeSlug == _this.placeSlug)&&(identical(other.imageRef, _this.imageRef) || other.imageRef == _this.imageRef));
}


@override
int get hashCode {
  final _this = this as RebookSuggestion;
  return Object.hash(runtimeType,_this.serviceName,_this.placeName,_this.placeSlug,_this.imageRef);
}

@override
String toString() {
  final _this = this as RebookSuggestion;
  return 'RebookSuggestion(serviceName: ${_this.serviceName}, placeName: ${_this.placeName}, placeSlug: ${_this.placeSlug}, imageRef: ${_this.imageRef})';
}


}

/// @nodoc
abstract mixin class $RebookSuggestionCopyWith<$Res>  {
  factory $RebookSuggestionCopyWith(RebookSuggestion value, $Res Function(RebookSuggestion) _then) = _$RebookSuggestionCopyWithImpl;
@useResult
$Res call({
 String serviceName, String placeName, String placeSlug, String imageRef
});




}
/// @nodoc
class _$RebookSuggestionCopyWithImpl<$Res>
    implements $RebookSuggestionCopyWith<$Res> {
  _$RebookSuggestionCopyWithImpl(this._self, this._then);

  final RebookSuggestion _self;
  final $Res Function(RebookSuggestion) _then;

/// Create a copy of RebookSuggestion
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? serviceName = null,Object? placeName = null,Object? placeSlug = null,Object? imageRef = null,}) {
  return _then(RebookSuggestion(
serviceName: null == serviceName ? _self.serviceName : serviceName // ignore: cast_nullable_to_non_nullable
as String,placeName: null == placeName ? _self.placeName : placeName // ignore: cast_nullable_to_non_nullable
as String,placeSlug: null == placeSlug ? _self.placeSlug : placeSlug // ignore: cast_nullable_to_non_nullable
as String,imageRef: null == imageRef ? _self.imageRef : imageRef // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [RebookSuggestion].
extension RebookSuggestionPatterns on RebookSuggestion {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RebookSuggestion value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RebookSuggestion() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RebookSuggestion value)  $default,){
final _that = this;
switch (_that) {
case _RebookSuggestion():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RebookSuggestion value)?  $default,){
final _that = this;
switch (_that) {
case _RebookSuggestion() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String serviceName,  String placeName,  String placeSlug,  String imageRef)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RebookSuggestion() when $default != null:
return $default(_that.serviceName,_that.placeName,_that.placeSlug,_that.imageRef);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String serviceName,  String placeName,  String placeSlug,  String imageRef)  $default,) {final _that = this;
switch (_that) {
case _RebookSuggestion():
return $default(_that.serviceName,_that.placeName,_that.placeSlug,_that.imageRef);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String serviceName,  String placeName,  String placeSlug,  String imageRef)?  $default,) {final _that = this;
switch (_that) {
case _RebookSuggestion() when $default != null:
return $default(_that.serviceName,_that.placeName,_that.placeSlug,_that.imageRef);case _:
  return null;

}
}

}

/// @nodoc


class _RebookSuggestion implements RebookSuggestion {
  const _RebookSuggestion({required this.serviceName, required this.placeName, required this.placeSlug, required this.imageRef});
  

@override final  String serviceName;
@override final  String placeName;
@override final  String placeSlug;
/// Where the photo of the service is: an asset path or a URL.
@override final  String imageRef;

/// Create a copy of RebookSuggestion
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RebookSuggestionCopyWith<_RebookSuggestion> get copyWith => __$RebookSuggestionCopyWithImpl<_RebookSuggestion>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RebookSuggestion&&(identical(other.serviceName, serviceName) || other.serviceName == serviceName)&&(identical(other.placeName, placeName) || other.placeName == placeName)&&(identical(other.placeSlug, placeSlug) || other.placeSlug == placeSlug)&&(identical(other.imageRef, imageRef) || other.imageRef == imageRef));
}


@override
int get hashCode {
    return Object.hash(runtimeType,serviceName,placeName,placeSlug,imageRef);
}

@override
String toString() {
    return 'RebookSuggestion(serviceName: $serviceName, placeName: $placeName, placeSlug: $placeSlug, imageRef: $imageRef)';
}


}

/// @nodoc
abstract mixin class _$RebookSuggestionCopyWith<$Res> implements $RebookSuggestionCopyWith<$Res> {
  factory _$RebookSuggestionCopyWith(_RebookSuggestion value, $Res Function(_RebookSuggestion) _then) = __$RebookSuggestionCopyWithImpl;
@override @useResult
$Res call({
 String serviceName, String placeName, String placeSlug, String imageRef
});




}
/// @nodoc
class __$RebookSuggestionCopyWithImpl<$Res>
    implements _$RebookSuggestionCopyWith<$Res> {
  __$RebookSuggestionCopyWithImpl(this._self, this._then);

  final _RebookSuggestion _self;
  final $Res Function(_RebookSuggestion) _then;

/// Create a copy of RebookSuggestion
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? serviceName = null,Object? placeName = null,Object? placeSlug = null,Object? imageRef = null,}) {
  return _then(_RebookSuggestion(
serviceName: null == serviceName ? _self.serviceName : serviceName // ignore: cast_nullable_to_non_nullable
as String,placeName: null == placeName ? _self.placeName : placeName // ignore: cast_nullable_to_non_nullable
as String,placeSlug: null == placeSlug ? _self.placeSlug : placeSlug // ignore: cast_nullable_to_non_nullable
as String,imageRef: null == imageRef ? _self.imageRef : imageRef // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$CareReminder {

 String get title; String get message; String get placeSlug;
/// Create a copy of CareReminder
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CareReminderCopyWith<CareReminder> get copyWith => _$CareReminderCopyWithImpl<CareReminder>(this as CareReminder, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as CareReminder;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CareReminder&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.message, _this.message) || other.message == _this.message)&&(identical(other.placeSlug, _this.placeSlug) || other.placeSlug == _this.placeSlug));
}


@override
int get hashCode {
  final _this = this as CareReminder;
  return Object.hash(runtimeType,_this.title,_this.message,_this.placeSlug);
}

@override
String toString() {
  final _this = this as CareReminder;
  return 'CareReminder(title: ${_this.title}, message: ${_this.message}, placeSlug: ${_this.placeSlug})';
}


}

/// @nodoc
abstract mixin class $CareReminderCopyWith<$Res>  {
  factory $CareReminderCopyWith(CareReminder value, $Res Function(CareReminder) _then) = _$CareReminderCopyWithImpl;
@useResult
$Res call({
 String title, String message, String placeSlug
});




}
/// @nodoc
class _$CareReminderCopyWithImpl<$Res>
    implements $CareReminderCopyWith<$Res> {
  _$CareReminderCopyWithImpl(this._self, this._then);

  final CareReminder _self;
  final $Res Function(CareReminder) _then;

/// Create a copy of CareReminder
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? title = null,Object? message = null,Object? placeSlug = null,}) {
  return _then(CareReminder(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,placeSlug: null == placeSlug ? _self.placeSlug : placeSlug // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [CareReminder].
extension CareReminderPatterns on CareReminder {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CareReminder value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CareReminder() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CareReminder value)  $default,){
final _that = this;
switch (_that) {
case _CareReminder():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CareReminder value)?  $default,){
final _that = this;
switch (_that) {
case _CareReminder() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String title,  String message,  String placeSlug)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CareReminder() when $default != null:
return $default(_that.title,_that.message,_that.placeSlug);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String title,  String message,  String placeSlug)  $default,) {final _that = this;
switch (_that) {
case _CareReminder():
return $default(_that.title,_that.message,_that.placeSlug);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String title,  String message,  String placeSlug)?  $default,) {final _that = this;
switch (_that) {
case _CareReminder() when $default != null:
return $default(_that.title,_that.message,_that.placeSlug);case _:
  return null;

}
}

}

/// @nodoc


class _CareReminder implements CareReminder {
  const _CareReminder({required this.title, required this.message, required this.placeSlug});
  

@override final  String title;
@override final  String message;
@override final  String placeSlug;

/// Create a copy of CareReminder
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CareReminderCopyWith<_CareReminder> get copyWith => __$CareReminderCopyWithImpl<_CareReminder>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CareReminder&&(identical(other.title, title) || other.title == title)&&(identical(other.message, message) || other.message == message)&&(identical(other.placeSlug, placeSlug) || other.placeSlug == placeSlug));
}


@override
int get hashCode {
    return Object.hash(runtimeType,title,message,placeSlug);
}

@override
String toString() {
    return 'CareReminder(title: $title, message: $message, placeSlug: $placeSlug)';
}


}

/// @nodoc
abstract mixin class _$CareReminderCopyWith<$Res> implements $CareReminderCopyWith<$Res> {
  factory _$CareReminderCopyWith(_CareReminder value, $Res Function(_CareReminder) _then) = __$CareReminderCopyWithImpl;
@override @useResult
$Res call({
 String title, String message, String placeSlug
});




}
/// @nodoc
class __$CareReminderCopyWithImpl<$Res>
    implements _$CareReminderCopyWith<$Res> {
  __$CareReminderCopyWithImpl(this._self, this._then);

  final _CareReminder _self;
  final $Res Function(_CareReminder) _then;

/// Create a copy of CareReminder
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? title = null,Object? message = null,Object? placeSlug = null,}) {
  return _then(_CareReminder(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,placeSlug: null == placeSlug ? _self.placeSlug : placeSlug // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$HomeFeed {

 List<Niche> get niches; List<PlaceSummary> get nearby;/// The client's first name; null for a guest.
 String? get firstName;/// Where her photo is; null for a guest or without a photo.
 String? get avatarRef; int get unreadNotifications; AppointmentSummary? get nextAppointment; List<RebookSuggestion> get bookAgain; CareReminder? get reminder;
/// Create a copy of HomeFeed
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HomeFeedCopyWith<HomeFeed> get copyWith => _$HomeFeedCopyWithImpl<HomeFeed>(this as HomeFeed, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as HomeFeed;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HomeFeed&&const DeepCollectionEquality().equals(other.niches, _this.niches)&&const DeepCollectionEquality().equals(other.nearby, _this.nearby)&&(identical(other.firstName, _this.firstName) || other.firstName == _this.firstName)&&(identical(other.avatarRef, _this.avatarRef) || other.avatarRef == _this.avatarRef)&&(identical(other.unreadNotifications, _this.unreadNotifications) || other.unreadNotifications == _this.unreadNotifications)&&(identical(other.nextAppointment, _this.nextAppointment) || other.nextAppointment == _this.nextAppointment)&&const DeepCollectionEquality().equals(other.bookAgain, _this.bookAgain)&&(identical(other.reminder, _this.reminder) || other.reminder == _this.reminder));
}


@override
int get hashCode {
  final _this = this as HomeFeed;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.niches),const DeepCollectionEquality().hash(_this.nearby),_this.firstName,_this.avatarRef,_this.unreadNotifications,_this.nextAppointment,const DeepCollectionEquality().hash(_this.bookAgain),_this.reminder);
}

@override
String toString() {
  final _this = this as HomeFeed;
  return 'HomeFeed(niches: ${_this.niches}, nearby: ${_this.nearby}, firstName: ${_this.firstName}, avatarRef: ${_this.avatarRef}, unreadNotifications: ${_this.unreadNotifications}, nextAppointment: ${_this.nextAppointment}, bookAgain: ${_this.bookAgain}, reminder: ${_this.reminder})';
}


}

/// @nodoc
abstract mixin class $HomeFeedCopyWith<$Res>  {
  factory $HomeFeedCopyWith(HomeFeed value, $Res Function(HomeFeed) _then) = _$HomeFeedCopyWithImpl;
@useResult
$Res call({
 List<Niche> niches, List<PlaceSummary> nearby, String? firstName, String? avatarRef, int unreadNotifications, AppointmentSummary? nextAppointment, List<RebookSuggestion> bookAgain, CareReminder? reminder
});


$AppointmentSummaryCopyWith<$Res>? get nextAppointment;$CareReminderCopyWith<$Res>? get reminder;

}
/// @nodoc
class _$HomeFeedCopyWithImpl<$Res>
    implements $HomeFeedCopyWith<$Res> {
  _$HomeFeedCopyWithImpl(this._self, this._then);

  final HomeFeed _self;
  final $Res Function(HomeFeed) _then;

/// Create a copy of HomeFeed
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? niches = null,Object? nearby = null,Object? firstName = freezed,Object? avatarRef = freezed,Object? unreadNotifications = null,Object? nextAppointment = freezed,Object? bookAgain = null,Object? reminder = freezed,}) {
  return _then(HomeFeed(
niches: null == niches ? _self.niches : niches // ignore: cast_nullable_to_non_nullable
as List<Niche>,nearby: null == nearby ? _self.nearby : nearby // ignore: cast_nullable_to_non_nullable
as List<PlaceSummary>,firstName: freezed == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String?,avatarRef: freezed == avatarRef ? _self.avatarRef : avatarRef // ignore: cast_nullable_to_non_nullable
as String?,unreadNotifications: null == unreadNotifications ? _self.unreadNotifications : unreadNotifications // ignore: cast_nullable_to_non_nullable
as int,nextAppointment: freezed == nextAppointment ? _self.nextAppointment : nextAppointment // ignore: cast_nullable_to_non_nullable
as AppointmentSummary?,bookAgain: null == bookAgain ? _self.bookAgain : bookAgain // ignore: cast_nullable_to_non_nullable
as List<RebookSuggestion>,reminder: freezed == reminder ? _self.reminder : reminder // ignore: cast_nullable_to_non_nullable
as CareReminder?,
  ));
}
/// Create a copy of HomeFeed
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AppointmentSummaryCopyWith<$Res>? get nextAppointment {
    if (_self.nextAppointment == null) {
    return null;
  }

  return $AppointmentSummaryCopyWith<$Res>(_self.nextAppointment!, (value) {
    return _then(_self.copyWith(nextAppointment: value));
  });
}/// Create a copy of HomeFeed
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CareReminderCopyWith<$Res>? get reminder {
    if (_self.reminder == null) {
    return null;
  }

  return $CareReminderCopyWith<$Res>(_self.reminder!, (value) {
    return _then(_self.copyWith(reminder: value));
  });
}
}


/// Adds pattern-matching-related methods to [HomeFeed].
extension HomeFeedPatterns on HomeFeed {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HomeFeed value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HomeFeed() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HomeFeed value)  $default,){
final _that = this;
switch (_that) {
case _HomeFeed():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HomeFeed value)?  $default,){
final _that = this;
switch (_that) {
case _HomeFeed() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<Niche> niches,  List<PlaceSummary> nearby,  String? firstName,  String? avatarRef,  int unreadNotifications,  AppointmentSummary? nextAppointment,  List<RebookSuggestion> bookAgain,  CareReminder? reminder)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HomeFeed() when $default != null:
return $default(_that.niches,_that.nearby,_that.firstName,_that.avatarRef,_that.unreadNotifications,_that.nextAppointment,_that.bookAgain,_that.reminder);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<Niche> niches,  List<PlaceSummary> nearby,  String? firstName,  String? avatarRef,  int unreadNotifications,  AppointmentSummary? nextAppointment,  List<RebookSuggestion> bookAgain,  CareReminder? reminder)  $default,) {final _that = this;
switch (_that) {
case _HomeFeed():
return $default(_that.niches,_that.nearby,_that.firstName,_that.avatarRef,_that.unreadNotifications,_that.nextAppointment,_that.bookAgain,_that.reminder);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<Niche> niches,  List<PlaceSummary> nearby,  String? firstName,  String? avatarRef,  int unreadNotifications,  AppointmentSummary? nextAppointment,  List<RebookSuggestion> bookAgain,  CareReminder? reminder)?  $default,) {final _that = this;
switch (_that) {
case _HomeFeed() when $default != null:
return $default(_that.niches,_that.nearby,_that.firstName,_that.avatarRef,_that.unreadNotifications,_that.nextAppointment,_that.bookAgain,_that.reminder);case _:
  return null;

}
}

}

/// @nodoc


class _HomeFeed extends HomeFeed {
  const _HomeFeed({required  List<Niche> niches, required  List<PlaceSummary> nearby, this.firstName, this.avatarRef, this.unreadNotifications = 0, this.nextAppointment,  List<RebookSuggestion> bookAgain = const <RebookSuggestion>[], this.reminder}): _niches = niches,_nearby = nearby,_bookAgain = bookAgain,super._();
  

 final  List<Niche> _niches;
@override List<Niche> get niches {
  if (_niches is EqualUnmodifiableListView) return _niches;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_niches);
}

 final  List<PlaceSummary> _nearby;
@override List<PlaceSummary> get nearby {
  if (_nearby is EqualUnmodifiableListView) return _nearby;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_nearby);
}

/// The client's first name; null for a guest.
@override final  String? firstName;
/// Where her photo is; null for a guest or without a photo.
@override final  String? avatarRef;
@override@JsonKey() final  int unreadNotifications;
@override final  AppointmentSummary? nextAppointment;
 final  List<RebookSuggestion> _bookAgain;
@override@JsonKey() List<RebookSuggestion> get bookAgain {
  if (_bookAgain is EqualUnmodifiableListView) return _bookAgain;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_bookAgain);
}

@override final  CareReminder? reminder;

/// Create a copy of HomeFeed
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HomeFeedCopyWith<_HomeFeed> get copyWith => __$HomeFeedCopyWithImpl<_HomeFeed>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _HomeFeed&&const DeepCollectionEquality().equals(other.niches, _niches)&&const DeepCollectionEquality().equals(other.nearby, _nearby)&&(identical(other.firstName, firstName) || other.firstName == firstName)&&(identical(other.avatarRef, avatarRef) || other.avatarRef == avatarRef)&&(identical(other.unreadNotifications, unreadNotifications) || other.unreadNotifications == unreadNotifications)&&(identical(other.nextAppointment, nextAppointment) || other.nextAppointment == nextAppointment)&&const DeepCollectionEquality().equals(other.bookAgain, _bookAgain)&&(identical(other.reminder, reminder) || other.reminder == reminder));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_niches),const DeepCollectionEquality().hash(_nearby),firstName,avatarRef,unreadNotifications,nextAppointment,const DeepCollectionEquality().hash(_bookAgain),reminder);
}

@override
String toString() {
    return 'HomeFeed(niches: $niches, nearby: $nearby, firstName: $firstName, avatarRef: $avatarRef, unreadNotifications: $unreadNotifications, nextAppointment: $nextAppointment, bookAgain: $bookAgain, reminder: $reminder)';
}


}

/// @nodoc
abstract mixin class _$HomeFeedCopyWith<$Res> implements $HomeFeedCopyWith<$Res> {
  factory _$HomeFeedCopyWith(_HomeFeed value, $Res Function(_HomeFeed) _then) = __$HomeFeedCopyWithImpl;
@override @useResult
$Res call({
 List<Niche> niches, List<PlaceSummary> nearby, String? firstName, String? avatarRef, int unreadNotifications, AppointmentSummary? nextAppointment, List<RebookSuggestion> bookAgain, CareReminder? reminder
});


@override $AppointmentSummaryCopyWith<$Res>? get nextAppointment;@override $CareReminderCopyWith<$Res>? get reminder;

}
/// @nodoc
class __$HomeFeedCopyWithImpl<$Res>
    implements _$HomeFeedCopyWith<$Res> {
  __$HomeFeedCopyWithImpl(this._self, this._then);

  final _HomeFeed _self;
  final $Res Function(_HomeFeed) _then;

/// Create a copy of HomeFeed
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? niches = null,Object? nearby = null,Object? firstName = freezed,Object? avatarRef = freezed,Object? unreadNotifications = null,Object? nextAppointment = freezed,Object? bookAgain = null,Object? reminder = freezed,}) {
  return _then(_HomeFeed(
niches: null == niches ? _self._niches : niches // ignore: cast_nullable_to_non_nullable
as List<Niche>,nearby: null == nearby ? _self._nearby : nearby // ignore: cast_nullable_to_non_nullable
as List<PlaceSummary>,firstName: freezed == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String?,avatarRef: freezed == avatarRef ? _self.avatarRef : avatarRef // ignore: cast_nullable_to_non_nullable
as String?,unreadNotifications: null == unreadNotifications ? _self.unreadNotifications : unreadNotifications // ignore: cast_nullable_to_non_nullable
as int,nextAppointment: freezed == nextAppointment ? _self.nextAppointment : nextAppointment // ignore: cast_nullable_to_non_nullable
as AppointmentSummary?,bookAgain: null == bookAgain ? _self._bookAgain : bookAgain // ignore: cast_nullable_to_non_nullable
as List<RebookSuggestion>,reminder: freezed == reminder ? _self.reminder : reminder // ignore: cast_nullable_to_non_nullable
as CareReminder?,
  ));
}

/// Create a copy of HomeFeed
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AppointmentSummaryCopyWith<$Res>? get nextAppointment {
    if (_self.nextAppointment == null) {
    return null;
  }

  return $AppointmentSummaryCopyWith<$Res>(_self.nextAppointment!, (value) {
    return _then(_self.copyWith(nextAppointment: value));
  });
}/// Create a copy of HomeFeed
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CareReminderCopyWith<$Res>? get reminder {
    if (_self.reminder == null) {
    return null;
  }

  return $CareReminderCopyWith<$Res>(_self.reminder!, (value) {
    return _then(_self.copyWith(reminder: value));
  });
}
}

// dart format on
