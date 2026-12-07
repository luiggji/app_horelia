// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'web_notifications_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$WebNotificationsState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is WebNotificationsState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'WebNotificationsState()';
}


}

/// @nodoc
class $WebNotificationsStateCopyWith<$Res>  {
$WebNotificationsStateCopyWith(WebNotificationsState _, $Res Function(WebNotificationsState) __);
}


/// Adds pattern-matching-related methods to [WebNotificationsState].
extension WebNotificationsStatePatterns on WebNotificationsState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( WebNotificationsLoading value)?  loading,TResult Function( WebNotificationsReady value)?  ready,required TResult orElse(),}){
final _that = this;
switch (_that) {
case WebNotificationsLoading() when loading != null:
return loading(_that);case WebNotificationsReady() when ready != null:
return ready(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( WebNotificationsLoading value)  loading,required TResult Function( WebNotificationsReady value)  ready,}){
final _that = this;
switch (_that) {
case WebNotificationsLoading():
return loading(_that);case WebNotificationsReady():
return ready(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( WebNotificationsLoading value)?  loading,TResult? Function( WebNotificationsReady value)?  ready,}){
final _that = this;
switch (_that) {
case WebNotificationsLoading() when loading != null:
return loading(_that);case WebNotificationsReady() when ready != null:
return ready(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  loading,TResult Function( WebPushStatus status,  bool busy,  AppFailure? failure)?  ready,required TResult orElse(),}) {final _that = this;
switch (_that) {
case WebNotificationsLoading() when loading != null:
return loading();case WebNotificationsReady() when ready != null:
return ready(_that.status,_that.busy,_that.failure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  loading,required TResult Function( WebPushStatus status,  bool busy,  AppFailure? failure)  ready,}) {final _that = this;
switch (_that) {
case WebNotificationsLoading():
return loading();case WebNotificationsReady():
return ready(_that.status,_that.busy,_that.failure);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  loading,TResult? Function( WebPushStatus status,  bool busy,  AppFailure? failure)?  ready,}) {final _that = this;
switch (_that) {
case WebNotificationsLoading() when loading != null:
return loading();case WebNotificationsReady() when ready != null:
return ready(_that.status,_that.busy,_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class WebNotificationsLoading implements WebNotificationsState {
  const WebNotificationsLoading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is WebNotificationsLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'WebNotificationsState.loading()';
}


}




/// @nodoc


class WebNotificationsReady implements WebNotificationsState {
  const WebNotificationsReady(this.status, {this.busy = false, this.failure});
  

 final  WebPushStatus status;
@JsonKey() final  bool busy;
 final  AppFailure? failure;

/// Create a copy of WebNotificationsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WebNotificationsReadyCopyWith<WebNotificationsReady> get copyWith => _$WebNotificationsReadyCopyWithImpl<WebNotificationsReady>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is WebNotificationsReady&&(identical(other.status, status) || other.status == status)&&(identical(other.busy, busy) || other.busy == busy)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,busy,failure);
}

@override
String toString() {
    return 'WebNotificationsState.ready(status: $status, busy: $busy, failure: $failure)';
}


}

/// @nodoc
abstract mixin class $WebNotificationsReadyCopyWith<$Res> implements $WebNotificationsStateCopyWith<$Res> {
  factory $WebNotificationsReadyCopyWith(WebNotificationsReady value, $Res Function(WebNotificationsReady) _then) = _$WebNotificationsReadyCopyWithImpl;
@useResult
$Res call({
 WebPushStatus status, bool busy, AppFailure? failure
});




}
/// @nodoc
class _$WebNotificationsReadyCopyWithImpl<$Res>
    implements $WebNotificationsReadyCopyWith<$Res> {
  _$WebNotificationsReadyCopyWithImpl(this._self, this._then);

  final WebNotificationsReady _self;
  final $Res Function(WebNotificationsReady) _then;

/// Create a copy of WebNotificationsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? status = null,Object? busy = null,Object? failure = freezed,}) {
  return _then(WebNotificationsReady(
null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as WebPushStatus,busy: null == busy ? _self.busy : busy // ignore: cast_nullable_to_non_nullable
as bool,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure?,
  ));
}


}

// dart format on
