// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'notifications_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$NotificationsState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NotificationsState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'NotificationsState()';
}


}

/// @nodoc
class $NotificationsStateCopyWith<$Res>  {
$NotificationsStateCopyWith(NotificationsState _, $Res Function(NotificationsState) __);
}


/// Adds pattern-matching-related methods to [NotificationsState].
extension NotificationsStatePatterns on NotificationsState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( NotificationsInitial value)?  initial,TResult Function( NotificationsLoading value)?  loading,TResult Function( NotificationsSuccess value)?  success,TResult Function( NotificationsEmpty value)?  empty,TResult Function( NotificationsGuest value)?  guest,TResult Function( NotificationsFailure value)?  failure,required TResult orElse(),}){
final _that = this;
switch (_that) {
case NotificationsInitial() when initial != null:
return initial(_that);case NotificationsLoading() when loading != null:
return loading(_that);case NotificationsSuccess() when success != null:
return success(_that);case NotificationsEmpty() when empty != null:
return empty(_that);case NotificationsGuest() when guest != null:
return guest(_that);case NotificationsFailure() when failure != null:
return failure(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( NotificationsInitial value)  initial,required TResult Function( NotificationsLoading value)  loading,required TResult Function( NotificationsSuccess value)  success,required TResult Function( NotificationsEmpty value)  empty,required TResult Function( NotificationsGuest value)  guest,required TResult Function( NotificationsFailure value)  failure,}){
final _that = this;
switch (_that) {
case NotificationsInitial():
return initial(_that);case NotificationsLoading():
return loading(_that);case NotificationsSuccess():
return success(_that);case NotificationsEmpty():
return empty(_that);case NotificationsGuest():
return guest(_that);case NotificationsFailure():
return failure(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( NotificationsInitial value)?  initial,TResult? Function( NotificationsLoading value)?  loading,TResult? Function( NotificationsSuccess value)?  success,TResult? Function( NotificationsEmpty value)?  empty,TResult? Function( NotificationsGuest value)?  guest,TResult? Function( NotificationsFailure value)?  failure,}){
final _that = this;
switch (_that) {
case NotificationsInitial() when initial != null:
return initial(_that);case NotificationsLoading() when loading != null:
return loading(_that);case NotificationsSuccess() when success != null:
return success(_that);case NotificationsEmpty() when empty != null:
return empty(_that);case NotificationsGuest() when guest != null:
return guest(_that);case NotificationsFailure() when failure != null:
return failure(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function()?  loading,TResult Function( List<NotificationItem> items,  String? openingId,  bool offerExpired,  AppFailure? offerFailure)?  success,TResult Function()?  empty,TResult Function()?  guest,TResult Function( AppFailure failure)?  failure,required TResult orElse(),}) {final _that = this;
switch (_that) {
case NotificationsInitial() when initial != null:
return initial();case NotificationsLoading() when loading != null:
return loading();case NotificationsSuccess() when success != null:
return success(_that.items,_that.openingId,_that.offerExpired,_that.offerFailure);case NotificationsEmpty() when empty != null:
return empty();case NotificationsGuest() when guest != null:
return guest();case NotificationsFailure() when failure != null:
return failure(_that.failure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function()  loading,required TResult Function( List<NotificationItem> items,  String? openingId,  bool offerExpired,  AppFailure? offerFailure)  success,required TResult Function()  empty,required TResult Function()  guest,required TResult Function( AppFailure failure)  failure,}) {final _that = this;
switch (_that) {
case NotificationsInitial():
return initial();case NotificationsLoading():
return loading();case NotificationsSuccess():
return success(_that.items,_that.openingId,_that.offerExpired,_that.offerFailure);case NotificationsEmpty():
return empty();case NotificationsGuest():
return guest();case NotificationsFailure():
return failure(_that.failure);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function()?  loading,TResult? Function( List<NotificationItem> items,  String? openingId,  bool offerExpired,  AppFailure? offerFailure)?  success,TResult? Function()?  empty,TResult? Function()?  guest,TResult? Function( AppFailure failure)?  failure,}) {final _that = this;
switch (_that) {
case NotificationsInitial() when initial != null:
return initial();case NotificationsLoading() when loading != null:
return loading();case NotificationsSuccess() when success != null:
return success(_that.items,_that.openingId,_that.offerExpired,_that.offerFailure);case NotificationsEmpty() when empty != null:
return empty();case NotificationsGuest() when guest != null:
return guest();case NotificationsFailure() when failure != null:
return failure(_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class NotificationsInitial extends NotificationsState {
  const NotificationsInitial(): super._();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NotificationsInitial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'NotificationsState.initial()';
}


}




/// @nodoc


class NotificationsLoading extends NotificationsState {
  const NotificationsLoading(): super._();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NotificationsLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'NotificationsState.loading()';
}


}




/// @nodoc


class NotificationsSuccess extends NotificationsState {
  const NotificationsSuccess( List<NotificationItem> items, {this.openingId, this.offerExpired = false, this.offerFailure}): _items = items,super._();
  

 final  List<NotificationItem> _items;
 List<NotificationItem> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

/// The notification whose time is being read for "Quero a vaga".
 final  String? openingId;
/// The time of the last "Quero a vaga" is no longer hers (CLI-51).
@JsonKey() final  bool offerExpired;
/// Why the last "Quero a vaga" did not open.
 final  AppFailure? offerFailure;

/// Create a copy of NotificationsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NotificationsSuccessCopyWith<NotificationsSuccess> get copyWith => _$NotificationsSuccessCopyWithImpl<NotificationsSuccess>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NotificationsSuccess&&const DeepCollectionEquality().equals(other.items, _items)&&(identical(other.openingId, openingId) || other.openingId == openingId)&&(identical(other.offerExpired, offerExpired) || other.offerExpired == offerExpired)&&(identical(other.offerFailure, offerFailure) || other.offerFailure == offerFailure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_items),openingId,offerExpired,offerFailure);
}

@override
String toString() {
    return 'NotificationsState.success(items: $items, openingId: $openingId, offerExpired: $offerExpired, offerFailure: $offerFailure)';
}


}

/// @nodoc
abstract mixin class $NotificationsSuccessCopyWith<$Res> implements $NotificationsStateCopyWith<$Res> {
  factory $NotificationsSuccessCopyWith(NotificationsSuccess value, $Res Function(NotificationsSuccess) _then) = _$NotificationsSuccessCopyWithImpl;
@useResult
$Res call({
 List<NotificationItem> items, String? openingId, bool offerExpired, AppFailure? offerFailure
});




}
/// @nodoc
class _$NotificationsSuccessCopyWithImpl<$Res>
    implements $NotificationsSuccessCopyWith<$Res> {
  _$NotificationsSuccessCopyWithImpl(this._self, this._then);

  final NotificationsSuccess _self;
  final $Res Function(NotificationsSuccess) _then;

/// Create a copy of NotificationsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? items = null,Object? openingId = freezed,Object? offerExpired = null,Object? offerFailure = freezed,}) {
  return _then(NotificationsSuccess(
null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<NotificationItem>,openingId: freezed == openingId ? _self.openingId : openingId // ignore: cast_nullable_to_non_nullable
as String?,offerExpired: null == offerExpired ? _self.offerExpired : offerExpired // ignore: cast_nullable_to_non_nullable
as bool,offerFailure: freezed == offerFailure ? _self.offerFailure : offerFailure // ignore: cast_nullable_to_non_nullable
as AppFailure?,
  ));
}


}

/// @nodoc


class NotificationsEmpty extends NotificationsState {
  const NotificationsEmpty(): super._();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NotificationsEmpty);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'NotificationsState.empty()';
}


}




/// @nodoc


class NotificationsGuest extends NotificationsState {
  const NotificationsGuest(): super._();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NotificationsGuest);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'NotificationsState.guest()';
}


}




/// @nodoc


class NotificationsFailure extends NotificationsState {
  const NotificationsFailure(this.failure): super._();
  

 final  AppFailure failure;

/// Create a copy of NotificationsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NotificationsFailureCopyWith<NotificationsFailure> get copyWith => _$NotificationsFailureCopyWithImpl<NotificationsFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NotificationsFailure&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failure);
}

@override
String toString() {
    return 'NotificationsState.failure(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $NotificationsFailureCopyWith<$Res> implements $NotificationsStateCopyWith<$Res> {
  factory $NotificationsFailureCopyWith(NotificationsFailure value, $Res Function(NotificationsFailure) _then) = _$NotificationsFailureCopyWithImpl;
@useResult
$Res call({
 AppFailure failure
});




}
/// @nodoc
class _$NotificationsFailureCopyWithImpl<$Res>
    implements $NotificationsFailureCopyWith<$Res> {
  _$NotificationsFailureCopyWithImpl(this._self, this._then);

  final NotificationsFailure _self;
  final $Res Function(NotificationsFailure) _then;

/// Create a copy of NotificationsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(NotificationsFailure(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure,
  ));
}


}

// dart format on
