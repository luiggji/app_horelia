// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'notification_item.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$NotificationItem {

 String get id; NotificationKind get kind; String get title; String get body;/// When it was sent, in the time zone of the place it is about.
 ZonedDateTime get sentAt; bool get read;/// The place it is about, to open its profile.
 String? get placeSlug;/// The appointment it is about, to open its details.
 String? get appointmentId;/// The request of a salon to join her history (`merge_request_id` of
/// the payload), to open CLI-47.
 String? get mergeRequestId;/// A time that opened on the waitlist, still to answer: "Quero a vaga"
/// reads it with `NotificationsRepository.waitlistOffer` (spec 005).
 bool get hasOffer;
/// Create a copy of NotificationItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NotificationItemCopyWith<NotificationItem> get copyWith => _$NotificationItemCopyWithImpl<NotificationItem>(this as NotificationItem, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as NotificationItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NotificationItem&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.body, _this.body) || other.body == _this.body)&&(identical(other.sentAt, _this.sentAt) || other.sentAt == _this.sentAt)&&(identical(other.read, _this.read) || other.read == _this.read)&&(identical(other.placeSlug, _this.placeSlug) || other.placeSlug == _this.placeSlug)&&(identical(other.appointmentId, _this.appointmentId) || other.appointmentId == _this.appointmentId)&&(identical(other.mergeRequestId, _this.mergeRequestId) || other.mergeRequestId == _this.mergeRequestId)&&(identical(other.hasOffer, _this.hasOffer) || other.hasOffer == _this.hasOffer));
}


@override
int get hashCode {
  final _this = this as NotificationItem;
  return Object.hash(runtimeType,_this.id,_this.kind,_this.title,_this.body,_this.sentAt,_this.read,_this.placeSlug,_this.appointmentId,_this.mergeRequestId,_this.hasOffer);
}

@override
String toString() {
  final _this = this as NotificationItem;
  return 'NotificationItem(id: ${_this.id}, kind: ${_this.kind}, title: ${_this.title}, body: ${_this.body}, sentAt: ${_this.sentAt}, read: ${_this.read}, placeSlug: ${_this.placeSlug}, appointmentId: ${_this.appointmentId}, mergeRequestId: ${_this.mergeRequestId}, hasOffer: ${_this.hasOffer})';
}


}

/// @nodoc
abstract mixin class $NotificationItemCopyWith<$Res>  {
  factory $NotificationItemCopyWith(NotificationItem value, $Res Function(NotificationItem) _then) = _$NotificationItemCopyWithImpl;
@useResult
$Res call({
 String id, NotificationKind kind, String title, String body, ZonedDateTime sentAt, bool read, String? placeSlug, String? appointmentId, String? mergeRequestId, bool hasOffer
});




}
/// @nodoc
class _$NotificationItemCopyWithImpl<$Res>
    implements $NotificationItemCopyWith<$Res> {
  _$NotificationItemCopyWithImpl(this._self, this._then);

  final NotificationItem _self;
  final $Res Function(NotificationItem) _then;

/// Create a copy of NotificationItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? kind = null,Object? title = null,Object? body = null,Object? sentAt = null,Object? read = null,Object? placeSlug = freezed,Object? appointmentId = freezed,Object? mergeRequestId = freezed,Object? hasOffer = null,}) {
  return _then(NotificationItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as NotificationKind,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String,sentAt: null == sentAt ? _self.sentAt : sentAt // ignore: cast_nullable_to_non_nullable
as ZonedDateTime,read: null == read ? _self.read : read // ignore: cast_nullable_to_non_nullable
as bool,placeSlug: freezed == placeSlug ? _self.placeSlug : placeSlug // ignore: cast_nullable_to_non_nullable
as String?,appointmentId: freezed == appointmentId ? _self.appointmentId : appointmentId // ignore: cast_nullable_to_non_nullable
as String?,mergeRequestId: freezed == mergeRequestId ? _self.mergeRequestId : mergeRequestId // ignore: cast_nullable_to_non_nullable
as String?,hasOffer: null == hasOffer ? _self.hasOffer : hasOffer // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [NotificationItem].
extension NotificationItemPatterns on NotificationItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NotificationItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NotificationItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NotificationItem value)  $default,){
final _that = this;
switch (_that) {
case _NotificationItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NotificationItem value)?  $default,){
final _that = this;
switch (_that) {
case _NotificationItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  NotificationKind kind,  String title,  String body,  ZonedDateTime sentAt,  bool read,  String? placeSlug,  String? appointmentId,  String? mergeRequestId,  bool hasOffer)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NotificationItem() when $default != null:
return $default(_that.id,_that.kind,_that.title,_that.body,_that.sentAt,_that.read,_that.placeSlug,_that.appointmentId,_that.mergeRequestId,_that.hasOffer);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  NotificationKind kind,  String title,  String body,  ZonedDateTime sentAt,  bool read,  String? placeSlug,  String? appointmentId,  String? mergeRequestId,  bool hasOffer)  $default,) {final _that = this;
switch (_that) {
case _NotificationItem():
return $default(_that.id,_that.kind,_that.title,_that.body,_that.sentAt,_that.read,_that.placeSlug,_that.appointmentId,_that.mergeRequestId,_that.hasOffer);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  NotificationKind kind,  String title,  String body,  ZonedDateTime sentAt,  bool read,  String? placeSlug,  String? appointmentId,  String? mergeRequestId,  bool hasOffer)?  $default,) {final _that = this;
switch (_that) {
case _NotificationItem() when $default != null:
return $default(_that.id,_that.kind,_that.title,_that.body,_that.sentAt,_that.read,_that.placeSlug,_that.appointmentId,_that.mergeRequestId,_that.hasOffer);case _:
  return null;

}
}

}

/// @nodoc


class _NotificationItem implements NotificationItem {
  const _NotificationItem({required this.id, required this.kind, required this.title, required this.body, required this.sentAt, this.read = false, this.placeSlug, this.appointmentId, this.mergeRequestId, this.hasOffer = false});
  

@override final  String id;
@override final  NotificationKind kind;
@override final  String title;
@override final  String body;
/// When it was sent, in the time zone of the place it is about.
@override final  ZonedDateTime sentAt;
@override@JsonKey() final  bool read;
/// The place it is about, to open its profile.
@override final  String? placeSlug;
/// The appointment it is about, to open its details.
@override final  String? appointmentId;
/// The request of a salon to join her history (`merge_request_id` of
/// the payload), to open CLI-47.
@override final  String? mergeRequestId;
/// A time that opened on the waitlist, still to answer: "Quero a vaga"
/// reads it with `NotificationsRepository.waitlistOffer` (spec 005).
@override@JsonKey() final  bool hasOffer;

/// Create a copy of NotificationItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NotificationItemCopyWith<_NotificationItem> get copyWith => __$NotificationItemCopyWithImpl<_NotificationItem>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NotificationItem&&(identical(other.id, id) || other.id == id)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.title, title) || other.title == title)&&(identical(other.body, body) || other.body == body)&&(identical(other.sentAt, sentAt) || other.sentAt == sentAt)&&(identical(other.read, read) || other.read == read)&&(identical(other.placeSlug, placeSlug) || other.placeSlug == placeSlug)&&(identical(other.appointmentId, appointmentId) || other.appointmentId == appointmentId)&&(identical(other.mergeRequestId, mergeRequestId) || other.mergeRequestId == mergeRequestId)&&(identical(other.hasOffer, hasOffer) || other.hasOffer == hasOffer));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,kind,title,body,sentAt,read,placeSlug,appointmentId,mergeRequestId,hasOffer);
}

@override
String toString() {
    return 'NotificationItem(id: $id, kind: $kind, title: $title, body: $body, sentAt: $sentAt, read: $read, placeSlug: $placeSlug, appointmentId: $appointmentId, mergeRequestId: $mergeRequestId, hasOffer: $hasOffer)';
}


}

/// @nodoc
abstract mixin class _$NotificationItemCopyWith<$Res> implements $NotificationItemCopyWith<$Res> {
  factory _$NotificationItemCopyWith(_NotificationItem value, $Res Function(_NotificationItem) _then) = __$NotificationItemCopyWithImpl;
@override @useResult
$Res call({
 String id, NotificationKind kind, String title, String body, ZonedDateTime sentAt, bool read, String? placeSlug, String? appointmentId, String? mergeRequestId, bool hasOffer
});




}
/// @nodoc
class __$NotificationItemCopyWithImpl<$Res>
    implements _$NotificationItemCopyWith<$Res> {
  __$NotificationItemCopyWithImpl(this._self, this._then);

  final _NotificationItem _self;
  final $Res Function(_NotificationItem) _then;

/// Create a copy of NotificationItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? kind = null,Object? title = null,Object? body = null,Object? sentAt = null,Object? read = null,Object? placeSlug = freezed,Object? appointmentId = freezed,Object? mergeRequestId = freezed,Object? hasOffer = null,}) {
  return _then(_NotificationItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as NotificationKind,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String,sentAt: null == sentAt ? _self.sentAt : sentAt // ignore: cast_nullable_to_non_nullable
as ZonedDateTime,read: null == read ? _self.read : read // ignore: cast_nullable_to_non_nullable
as bool,placeSlug: freezed == placeSlug ? _self.placeSlug : placeSlug // ignore: cast_nullable_to_non_nullable
as String?,appointmentId: freezed == appointmentId ? _self.appointmentId : appointmentId // ignore: cast_nullable_to_non_nullable
as String?,mergeRequestId: freezed == mergeRequestId ? _self.mergeRequestId : mergeRequestId // ignore: cast_nullable_to_non_nullable
as String?,hasOffer: null == hasOffer ? _self.hasOffer : hasOffer // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
