// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'notification_channels.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$NotificationChannels {

/// The list of notifications of the app (CLI-51).
 bool get inApp; bool get email; bool get whatsapp; bool get push;
/// Create a copy of NotificationChannels
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NotificationChannelsCopyWith<NotificationChannels> get copyWith => _$NotificationChannelsCopyWithImpl<NotificationChannels>(this as NotificationChannels, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as NotificationChannels;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NotificationChannels&&(identical(other.inApp, _this.inApp) || other.inApp == _this.inApp)&&(identical(other.email, _this.email) || other.email == _this.email)&&(identical(other.whatsapp, _this.whatsapp) || other.whatsapp == _this.whatsapp)&&(identical(other.push, _this.push) || other.push == _this.push));
}


@override
int get hashCode {
  final _this = this as NotificationChannels;
  return Object.hash(runtimeType,_this.inApp,_this.email,_this.whatsapp,_this.push);
}

@override
String toString() {
  final _this = this as NotificationChannels;
  return 'NotificationChannels(inApp: ${_this.inApp}, email: ${_this.email}, whatsapp: ${_this.whatsapp}, push: ${_this.push})';
}


}

/// @nodoc
abstract mixin class $NotificationChannelsCopyWith<$Res>  {
  factory $NotificationChannelsCopyWith(NotificationChannels value, $Res Function(NotificationChannels) _then) = _$NotificationChannelsCopyWithImpl;
@useResult
$Res call({
 bool inApp, bool email, bool whatsapp, bool push
});




}
/// @nodoc
class _$NotificationChannelsCopyWithImpl<$Res>
    implements $NotificationChannelsCopyWith<$Res> {
  _$NotificationChannelsCopyWithImpl(this._self, this._then);

  final NotificationChannels _self;
  final $Res Function(NotificationChannels) _then;

/// Create a copy of NotificationChannels
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? inApp = null,Object? email = null,Object? whatsapp = null,Object? push = null,}) {
  return _then(NotificationChannels(
inApp: null == inApp ? _self.inApp : inApp // ignore: cast_nullable_to_non_nullable
as bool,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as bool,whatsapp: null == whatsapp ? _self.whatsapp : whatsapp // ignore: cast_nullable_to_non_nullable
as bool,push: null == push ? _self.push : push // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [NotificationChannels].
extension NotificationChannelsPatterns on NotificationChannels {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NotificationChannels value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NotificationChannels() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NotificationChannels value)  $default,){
final _that = this;
switch (_that) {
case _NotificationChannels():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NotificationChannels value)?  $default,){
final _that = this;
switch (_that) {
case _NotificationChannels() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool inApp,  bool email,  bool whatsapp,  bool push)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NotificationChannels() when $default != null:
return $default(_that.inApp,_that.email,_that.whatsapp,_that.push);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool inApp,  bool email,  bool whatsapp,  bool push)  $default,) {final _that = this;
switch (_that) {
case _NotificationChannels():
return $default(_that.inApp,_that.email,_that.whatsapp,_that.push);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool inApp,  bool email,  bool whatsapp,  bool push)?  $default,) {final _that = this;
switch (_that) {
case _NotificationChannels() when $default != null:
return $default(_that.inApp,_that.email,_that.whatsapp,_that.push);case _:
  return null;

}
}

}

/// @nodoc


class _NotificationChannels implements NotificationChannels {
  const _NotificationChannels({this.inApp = true, this.email = false, this.whatsapp = false, this.push = false});
  

/// The list of notifications of the app (CLI-51).
@override@JsonKey() final  bool inApp;
@override@JsonKey() final  bool email;
@override@JsonKey() final  bool whatsapp;
@override@JsonKey() final  bool push;

/// Create a copy of NotificationChannels
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NotificationChannelsCopyWith<_NotificationChannels> get copyWith => __$NotificationChannelsCopyWithImpl<_NotificationChannels>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NotificationChannels&&(identical(other.inApp, inApp) || other.inApp == inApp)&&(identical(other.email, email) || other.email == email)&&(identical(other.whatsapp, whatsapp) || other.whatsapp == whatsapp)&&(identical(other.push, push) || other.push == push));
}


@override
int get hashCode {
    return Object.hash(runtimeType,inApp,email,whatsapp,push);
}

@override
String toString() {
    return 'NotificationChannels(inApp: $inApp, email: $email, whatsapp: $whatsapp, push: $push)';
}


}

/// @nodoc
abstract mixin class _$NotificationChannelsCopyWith<$Res> implements $NotificationChannelsCopyWith<$Res> {
  factory _$NotificationChannelsCopyWith(_NotificationChannels value, $Res Function(_NotificationChannels) _then) = __$NotificationChannelsCopyWithImpl;
@override @useResult
$Res call({
 bool inApp, bool email, bool whatsapp, bool push
});




}
/// @nodoc
class __$NotificationChannelsCopyWithImpl<$Res>
    implements _$NotificationChannelsCopyWith<$Res> {
  __$NotificationChannelsCopyWithImpl(this._self, this._then);

  final _NotificationChannels _self;
  final $Res Function(_NotificationChannels) _then;

/// Create a copy of NotificationChannels
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? inApp = null,Object? email = null,Object? whatsapp = null,Object? push = null,}) {
  return _then(_NotificationChannels(
inApp: null == inApp ? _self.inApp : inApp // ignore: cast_nullable_to_non_nullable
as bool,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as bool,whatsapp: null == whatsapp ? _self.whatsapp : whatsapp // ignore: cast_nullable_to_non_nullable
as bool,push: null == push ? _self.push : push // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
