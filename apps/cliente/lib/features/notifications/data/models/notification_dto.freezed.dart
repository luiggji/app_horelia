// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'notification_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$NotificationDto {

 String get id;/// A value of `public.notification_kind`.
 String get kind; String get title; String get body; DateTime get deliveredAt;/// The IANA zone of the place it is about.
 String get timezone; bool get read; bool get hasOffer; String? get placeSlug; String? get appointmentId;/// Spec 008: the request of `client_merge_request`.
 String? get mergeRequestId;
/// Create a copy of NotificationDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NotificationDtoCopyWith<NotificationDto> get copyWith => _$NotificationDtoCopyWithImpl<NotificationDto>(this as NotificationDto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as NotificationDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NotificationDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.body, _this.body) || other.body == _this.body)&&(identical(other.deliveredAt, _this.deliveredAt) || other.deliveredAt == _this.deliveredAt)&&(identical(other.timezone, _this.timezone) || other.timezone == _this.timezone)&&(identical(other.read, _this.read) || other.read == _this.read)&&(identical(other.hasOffer, _this.hasOffer) || other.hasOffer == _this.hasOffer)&&(identical(other.placeSlug, _this.placeSlug) || other.placeSlug == _this.placeSlug)&&(identical(other.appointmentId, _this.appointmentId) || other.appointmentId == _this.appointmentId)&&(identical(other.mergeRequestId, _this.mergeRequestId) || other.mergeRequestId == _this.mergeRequestId));
}


@override
int get hashCode {
  final _this = this as NotificationDto;
  return Object.hash(runtimeType,_this.id,_this.kind,_this.title,_this.body,_this.deliveredAt,_this.timezone,_this.read,_this.hasOffer,_this.placeSlug,_this.appointmentId,_this.mergeRequestId);
}

@override
String toString() {
  final _this = this as NotificationDto;
  return 'NotificationDto(id: ${_this.id}, kind: ${_this.kind}, title: ${_this.title}, body: ${_this.body}, deliveredAt: ${_this.deliveredAt}, timezone: ${_this.timezone}, read: ${_this.read}, hasOffer: ${_this.hasOffer}, placeSlug: ${_this.placeSlug}, appointmentId: ${_this.appointmentId}, mergeRequestId: ${_this.mergeRequestId})';
}


}

/// @nodoc
abstract mixin class $NotificationDtoCopyWith<$Res>  {
  factory $NotificationDtoCopyWith(NotificationDto value, $Res Function(NotificationDto) _then) = _$NotificationDtoCopyWithImpl;
@useResult
$Res call({
 String id, String kind, String title, String body, DateTime deliveredAt, String timezone, bool read, bool hasOffer, String? placeSlug, String? appointmentId, String? mergeRequestId
});




}
/// @nodoc
class _$NotificationDtoCopyWithImpl<$Res>
    implements $NotificationDtoCopyWith<$Res> {
  _$NotificationDtoCopyWithImpl(this._self, this._then);

  final NotificationDto _self;
  final $Res Function(NotificationDto) _then;

/// Create a copy of NotificationDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? kind = null,Object? title = null,Object? body = null,Object? deliveredAt = null,Object? timezone = null,Object? read = null,Object? hasOffer = null,Object? placeSlug = freezed,Object? appointmentId = freezed,Object? mergeRequestId = freezed,}) {
  return _then(NotificationDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String,deliveredAt: null == deliveredAt ? _self.deliveredAt : deliveredAt // ignore: cast_nullable_to_non_nullable
as DateTime,timezone: null == timezone ? _self.timezone : timezone // ignore: cast_nullable_to_non_nullable
as String,read: null == read ? _self.read : read // ignore: cast_nullable_to_non_nullable
as bool,hasOffer: null == hasOffer ? _self.hasOffer : hasOffer // ignore: cast_nullable_to_non_nullable
as bool,placeSlug: freezed == placeSlug ? _self.placeSlug : placeSlug // ignore: cast_nullable_to_non_nullable
as String?,appointmentId: freezed == appointmentId ? _self.appointmentId : appointmentId // ignore: cast_nullable_to_non_nullable
as String?,mergeRequestId: freezed == mergeRequestId ? _self.mergeRequestId : mergeRequestId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [NotificationDto].
extension NotificationDtoPatterns on NotificationDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NotificationDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NotificationDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NotificationDto value)  $default,){
final _that = this;
switch (_that) {
case _NotificationDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NotificationDto value)?  $default,){
final _that = this;
switch (_that) {
case _NotificationDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String kind,  String title,  String body,  DateTime deliveredAt,  String timezone,  bool read,  bool hasOffer,  String? placeSlug,  String? appointmentId,  String? mergeRequestId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NotificationDto() when $default != null:
return $default(_that.id,_that.kind,_that.title,_that.body,_that.deliveredAt,_that.timezone,_that.read,_that.hasOffer,_that.placeSlug,_that.appointmentId,_that.mergeRequestId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String kind,  String title,  String body,  DateTime deliveredAt,  String timezone,  bool read,  bool hasOffer,  String? placeSlug,  String? appointmentId,  String? mergeRequestId)  $default,) {final _that = this;
switch (_that) {
case _NotificationDto():
return $default(_that.id,_that.kind,_that.title,_that.body,_that.deliveredAt,_that.timezone,_that.read,_that.hasOffer,_that.placeSlug,_that.appointmentId,_that.mergeRequestId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String kind,  String title,  String body,  DateTime deliveredAt,  String timezone,  bool read,  bool hasOffer,  String? placeSlug,  String? appointmentId,  String? mergeRequestId)?  $default,) {final _that = this;
switch (_that) {
case _NotificationDto() when $default != null:
return $default(_that.id,_that.kind,_that.title,_that.body,_that.deliveredAt,_that.timezone,_that.read,_that.hasOffer,_that.placeSlug,_that.appointmentId,_that.mergeRequestId);case _:
  return null;

}
}

}

/// @nodoc


class _NotificationDto implements NotificationDto {
  const _NotificationDto({required this.id, required this.kind, required this.title, required this.body, required this.deliveredAt, required this.timezone, required this.read, required this.hasOffer, this.placeSlug, this.appointmentId, this.mergeRequestId});
  

@override final  String id;
/// A value of `public.notification_kind`.
@override final  String kind;
@override final  String title;
@override final  String body;
@override final  DateTime deliveredAt;
/// The IANA zone of the place it is about.
@override final  String timezone;
@override final  bool read;
@override final  bool hasOffer;
@override final  String? placeSlug;
@override final  String? appointmentId;
/// Spec 008: the request of `client_merge_request`.
@override final  String? mergeRequestId;

/// Create a copy of NotificationDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NotificationDtoCopyWith<_NotificationDto> get copyWith => __$NotificationDtoCopyWithImpl<_NotificationDto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NotificationDto&&(identical(other.id, id) || other.id == id)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.title, title) || other.title == title)&&(identical(other.body, body) || other.body == body)&&(identical(other.deliveredAt, deliveredAt) || other.deliveredAt == deliveredAt)&&(identical(other.timezone, timezone) || other.timezone == timezone)&&(identical(other.read, read) || other.read == read)&&(identical(other.hasOffer, hasOffer) || other.hasOffer == hasOffer)&&(identical(other.placeSlug, placeSlug) || other.placeSlug == placeSlug)&&(identical(other.appointmentId, appointmentId) || other.appointmentId == appointmentId)&&(identical(other.mergeRequestId, mergeRequestId) || other.mergeRequestId == mergeRequestId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,kind,title,body,deliveredAt,timezone,read,hasOffer,placeSlug,appointmentId,mergeRequestId);
}

@override
String toString() {
    return 'NotificationDto(id: $id, kind: $kind, title: $title, body: $body, deliveredAt: $deliveredAt, timezone: $timezone, read: $read, hasOffer: $hasOffer, placeSlug: $placeSlug, appointmentId: $appointmentId, mergeRequestId: $mergeRequestId)';
}


}

/// @nodoc
abstract mixin class _$NotificationDtoCopyWith<$Res> implements $NotificationDtoCopyWith<$Res> {
  factory _$NotificationDtoCopyWith(_NotificationDto value, $Res Function(_NotificationDto) _then) = __$NotificationDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String kind, String title, String body, DateTime deliveredAt, String timezone, bool read, bool hasOffer, String? placeSlug, String? appointmentId, String? mergeRequestId
});




}
/// @nodoc
class __$NotificationDtoCopyWithImpl<$Res>
    implements _$NotificationDtoCopyWith<$Res> {
  __$NotificationDtoCopyWithImpl(this._self, this._then);

  final _NotificationDto _self;
  final $Res Function(_NotificationDto) _then;

/// Create a copy of NotificationDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? kind = null,Object? title = null,Object? body = null,Object? deliveredAt = null,Object? timezone = null,Object? read = null,Object? hasOffer = null,Object? placeSlug = freezed,Object? appointmentId = freezed,Object? mergeRequestId = freezed,}) {
  return _then(_NotificationDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String,deliveredAt: null == deliveredAt ? _self.deliveredAt : deliveredAt // ignore: cast_nullable_to_non_nullable
as DateTime,timezone: null == timezone ? _self.timezone : timezone // ignore: cast_nullable_to_non_nullable
as String,read: null == read ? _self.read : read // ignore: cast_nullable_to_non_nullable
as bool,hasOffer: null == hasOffer ? _self.hasOffer : hasOffer // ignore: cast_nullable_to_non_nullable
as bool,placeSlug: freezed == placeSlug ? _self.placeSlug : placeSlug // ignore: cast_nullable_to_non_nullable
as String?,appointmentId: freezed == appointmentId ? _self.appointmentId : appointmentId // ignore: cast_nullable_to_non_nullable
as String?,mergeRequestId: freezed == mergeRequestId ? _self.mergeRequestId : mergeRequestId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$WaitlistOfferDto {

 bool get expired; String? get slug;/// The lines of the request, as `p_lines` (`service_id`, `variant_id`,
/// `addon_ids`, `staff_member_id`).
 List<Map<String, Object?>> get lines;/// The day of the calendar of the place, as midnight UTC of that date.
 DateTime? get date; String? get timezone;
/// Create a copy of WaitlistOfferDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WaitlistOfferDtoCopyWith<WaitlistOfferDto> get copyWith => _$WaitlistOfferDtoCopyWithImpl<WaitlistOfferDto>(this as WaitlistOfferDto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as WaitlistOfferDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WaitlistOfferDto&&(identical(other.expired, _this.expired) || other.expired == _this.expired)&&(identical(other.slug, _this.slug) || other.slug == _this.slug)&&const DeepCollectionEquality().equals(other.lines, _this.lines)&&(identical(other.date, _this.date) || other.date == _this.date)&&(identical(other.timezone, _this.timezone) || other.timezone == _this.timezone));
}


@override
int get hashCode {
  final _this = this as WaitlistOfferDto;
  return Object.hash(runtimeType,_this.expired,_this.slug,const DeepCollectionEquality().hash(_this.lines),_this.date,_this.timezone);
}

@override
String toString() {
  final _this = this as WaitlistOfferDto;
  return 'WaitlistOfferDto(expired: ${_this.expired}, slug: ${_this.slug}, lines: ${_this.lines}, date: ${_this.date}, timezone: ${_this.timezone})';
}


}

/// @nodoc
abstract mixin class $WaitlistOfferDtoCopyWith<$Res>  {
  factory $WaitlistOfferDtoCopyWith(WaitlistOfferDto value, $Res Function(WaitlistOfferDto) _then) = _$WaitlistOfferDtoCopyWithImpl;
@useResult
$Res call({
 bool expired, String? slug, List<Map<String, Object?>> lines, DateTime? date, String? timezone
});




}
/// @nodoc
class _$WaitlistOfferDtoCopyWithImpl<$Res>
    implements $WaitlistOfferDtoCopyWith<$Res> {
  _$WaitlistOfferDtoCopyWithImpl(this._self, this._then);

  final WaitlistOfferDto _self;
  final $Res Function(WaitlistOfferDto) _then;

/// Create a copy of WaitlistOfferDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? expired = null,Object? slug = freezed,Object? lines = null,Object? date = freezed,Object? timezone = freezed,}) {
  return _then(WaitlistOfferDto(
expired: null == expired ? _self.expired : expired // ignore: cast_nullable_to_non_nullable
as bool,slug: freezed == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String?,lines: null == lines ? _self.lines : lines // ignore: cast_nullable_to_non_nullable
as List<Map<String, Object?>>,date: freezed == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime?,timezone: freezed == timezone ? _self.timezone : timezone // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [WaitlistOfferDto].
extension WaitlistOfferDtoPatterns on WaitlistOfferDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WaitlistOfferDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WaitlistOfferDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WaitlistOfferDto value)  $default,){
final _that = this;
switch (_that) {
case _WaitlistOfferDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WaitlistOfferDto value)?  $default,){
final _that = this;
switch (_that) {
case _WaitlistOfferDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool expired,  String? slug,  List<Map<String, Object?>> lines,  DateTime? date,  String? timezone)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WaitlistOfferDto() when $default != null:
return $default(_that.expired,_that.slug,_that.lines,_that.date,_that.timezone);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool expired,  String? slug,  List<Map<String, Object?>> lines,  DateTime? date,  String? timezone)  $default,) {final _that = this;
switch (_that) {
case _WaitlistOfferDto():
return $default(_that.expired,_that.slug,_that.lines,_that.date,_that.timezone);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool expired,  String? slug,  List<Map<String, Object?>> lines,  DateTime? date,  String? timezone)?  $default,) {final _that = this;
switch (_that) {
case _WaitlistOfferDto() when $default != null:
return $default(_that.expired,_that.slug,_that.lines,_that.date,_that.timezone);case _:
  return null;

}
}

}

/// @nodoc


class _WaitlistOfferDto implements WaitlistOfferDto {
  const _WaitlistOfferDto({required this.expired, this.slug,  List<Map<String, Object?>> lines = const <Map<String, Object?>>[], this.date, this.timezone}): _lines = lines;
  

@override final  bool expired;
@override final  String? slug;
/// The lines of the request, as `p_lines` (`service_id`, `variant_id`,
/// `addon_ids`, `staff_member_id`).
 final  List<Map<String, Object?>> _lines;
/// The lines of the request, as `p_lines` (`service_id`, `variant_id`,
/// `addon_ids`, `staff_member_id`).
@override@JsonKey() List<Map<String, Object?>> get lines {
  if (_lines is EqualUnmodifiableListView) return _lines;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_lines);
}

/// The day of the calendar of the place, as midnight UTC of that date.
@override final  DateTime? date;
@override final  String? timezone;

/// Create a copy of WaitlistOfferDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WaitlistOfferDtoCopyWith<_WaitlistOfferDto> get copyWith => __$WaitlistOfferDtoCopyWithImpl<_WaitlistOfferDto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WaitlistOfferDto&&(identical(other.expired, expired) || other.expired == expired)&&(identical(other.slug, slug) || other.slug == slug)&&const DeepCollectionEquality().equals(other.lines, _lines)&&(identical(other.date, date) || other.date == date)&&(identical(other.timezone, timezone) || other.timezone == timezone));
}


@override
int get hashCode {
    return Object.hash(runtimeType,expired,slug,const DeepCollectionEquality().hash(_lines),date,timezone);
}

@override
String toString() {
    return 'WaitlistOfferDto(expired: $expired, slug: $slug, lines: $lines, date: $date, timezone: $timezone)';
}


}

/// @nodoc
abstract mixin class _$WaitlistOfferDtoCopyWith<$Res> implements $WaitlistOfferDtoCopyWith<$Res> {
  factory _$WaitlistOfferDtoCopyWith(_WaitlistOfferDto value, $Res Function(_WaitlistOfferDto) _then) = __$WaitlistOfferDtoCopyWithImpl;
@override @useResult
$Res call({
 bool expired, String? slug, List<Map<String, Object?>> lines, DateTime? date, String? timezone
});




}
/// @nodoc
class __$WaitlistOfferDtoCopyWithImpl<$Res>
    implements _$WaitlistOfferDtoCopyWith<$Res> {
  __$WaitlistOfferDtoCopyWithImpl(this._self, this._then);

  final _WaitlistOfferDto _self;
  final $Res Function(_WaitlistOfferDto) _then;

/// Create a copy of WaitlistOfferDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? expired = null,Object? slug = freezed,Object? lines = null,Object? date = freezed,Object? timezone = freezed,}) {
  return _then(_WaitlistOfferDto(
expired: null == expired ? _self.expired : expired // ignore: cast_nullable_to_non_nullable
as bool,slug: freezed == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String?,lines: null == lines ? _self._lines : lines // ignore: cast_nullable_to_non_nullable
as List<Map<String, Object?>>,date: freezed == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime?,timezone: freezed == timezone ? _self.timezone : timezone // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
