// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'waitlist_item.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$WaitlistItem {

 String get id; String get placeName; String get serviceName;/// The day she wants, in the time zone of the place.
 ZonedDateTime get day;/// The parts of the day that work for her.
 List<DayPart> get periods;/// Who she is waiting for; null when anyone of the place will do.
 String? get professionalName;
/// Create a copy of WaitlistItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WaitlistItemCopyWith<WaitlistItem> get copyWith => _$WaitlistItemCopyWithImpl<WaitlistItem>(this as WaitlistItem, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as WaitlistItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WaitlistItem&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.placeName, _this.placeName) || other.placeName == _this.placeName)&&(identical(other.serviceName, _this.serviceName) || other.serviceName == _this.serviceName)&&(identical(other.day, _this.day) || other.day == _this.day)&&const DeepCollectionEquality().equals(other.periods, _this.periods)&&(identical(other.professionalName, _this.professionalName) || other.professionalName == _this.professionalName));
}


@override
int get hashCode {
  final _this = this as WaitlistItem;
  return Object.hash(runtimeType,_this.id,_this.placeName,_this.serviceName,_this.day,const DeepCollectionEquality().hash(_this.periods),_this.professionalName);
}

@override
String toString() {
  final _this = this as WaitlistItem;
  return 'WaitlistItem(id: ${_this.id}, placeName: ${_this.placeName}, serviceName: ${_this.serviceName}, day: ${_this.day}, periods: ${_this.periods}, professionalName: ${_this.professionalName})';
}


}

/// @nodoc
abstract mixin class $WaitlistItemCopyWith<$Res>  {
  factory $WaitlistItemCopyWith(WaitlistItem value, $Res Function(WaitlistItem) _then) = _$WaitlistItemCopyWithImpl;
@useResult
$Res call({
 String id, String placeName, String serviceName, ZonedDateTime day, List<DayPart> periods, String? professionalName
});




}
/// @nodoc
class _$WaitlistItemCopyWithImpl<$Res>
    implements $WaitlistItemCopyWith<$Res> {
  _$WaitlistItemCopyWithImpl(this._self, this._then);

  final WaitlistItem _self;
  final $Res Function(WaitlistItem) _then;

/// Create a copy of WaitlistItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? placeName = null,Object? serviceName = null,Object? day = null,Object? periods = null,Object? professionalName = freezed,}) {
  return _then(WaitlistItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,placeName: null == placeName ? _self.placeName : placeName // ignore: cast_nullable_to_non_nullable
as String,serviceName: null == serviceName ? _self.serviceName : serviceName // ignore: cast_nullable_to_non_nullable
as String,day: null == day ? _self.day : day // ignore: cast_nullable_to_non_nullable
as ZonedDateTime,periods: null == periods ? _self.periods : periods // ignore: cast_nullable_to_non_nullable
as List<DayPart>,professionalName: freezed == professionalName ? _self.professionalName : professionalName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [WaitlistItem].
extension WaitlistItemPatterns on WaitlistItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WaitlistItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WaitlistItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WaitlistItem value)  $default,){
final _that = this;
switch (_that) {
case _WaitlistItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WaitlistItem value)?  $default,){
final _that = this;
switch (_that) {
case _WaitlistItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String placeName,  String serviceName,  ZonedDateTime day,  List<DayPart> periods,  String? professionalName)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WaitlistItem() when $default != null:
return $default(_that.id,_that.placeName,_that.serviceName,_that.day,_that.periods,_that.professionalName);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String placeName,  String serviceName,  ZonedDateTime day,  List<DayPart> periods,  String? professionalName)  $default,) {final _that = this;
switch (_that) {
case _WaitlistItem():
return $default(_that.id,_that.placeName,_that.serviceName,_that.day,_that.periods,_that.professionalName);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String placeName,  String serviceName,  ZonedDateTime day,  List<DayPart> periods,  String? professionalName)?  $default,) {final _that = this;
switch (_that) {
case _WaitlistItem() when $default != null:
return $default(_that.id,_that.placeName,_that.serviceName,_that.day,_that.periods,_that.professionalName);case _:
  return null;

}
}

}

/// @nodoc


class _WaitlistItem implements WaitlistItem {
  const _WaitlistItem({required this.id, required this.placeName, required this.serviceName, required this.day, required  List<DayPart> periods, this.professionalName}): _periods = periods;
  

@override final  String id;
@override final  String placeName;
@override final  String serviceName;
/// The day she wants, in the time zone of the place.
@override final  ZonedDateTime day;
/// The parts of the day that work for her.
 final  List<DayPart> _periods;
/// The parts of the day that work for her.
@override List<DayPart> get periods {
  if (_periods is EqualUnmodifiableListView) return _periods;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_periods);
}

/// Who she is waiting for; null when anyone of the place will do.
@override final  String? professionalName;

/// Create a copy of WaitlistItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WaitlistItemCopyWith<_WaitlistItem> get copyWith => __$WaitlistItemCopyWithImpl<_WaitlistItem>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WaitlistItem&&(identical(other.id, id) || other.id == id)&&(identical(other.placeName, placeName) || other.placeName == placeName)&&(identical(other.serviceName, serviceName) || other.serviceName == serviceName)&&(identical(other.day, day) || other.day == day)&&const DeepCollectionEquality().equals(other.periods, _periods)&&(identical(other.professionalName, professionalName) || other.professionalName == professionalName));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,placeName,serviceName,day,const DeepCollectionEquality().hash(_periods),professionalName);
}

@override
String toString() {
    return 'WaitlistItem(id: $id, placeName: $placeName, serviceName: $serviceName, day: $day, periods: $periods, professionalName: $professionalName)';
}


}

/// @nodoc
abstract mixin class _$WaitlistItemCopyWith<$Res> implements $WaitlistItemCopyWith<$Res> {
  factory _$WaitlistItemCopyWith(_WaitlistItem value, $Res Function(_WaitlistItem) _then) = __$WaitlistItemCopyWithImpl;
@override @useResult
$Res call({
 String id, String placeName, String serviceName, ZonedDateTime day, List<DayPart> periods, String? professionalName
});




}
/// @nodoc
class __$WaitlistItemCopyWithImpl<$Res>
    implements _$WaitlistItemCopyWith<$Res> {
  __$WaitlistItemCopyWithImpl(this._self, this._then);

  final _WaitlistItem _self;
  final $Res Function(_WaitlistItem) _then;

/// Create a copy of WaitlistItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? placeName = null,Object? serviceName = null,Object? day = null,Object? periods = null,Object? professionalName = freezed,}) {
  return _then(_WaitlistItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,placeName: null == placeName ? _self.placeName : placeName // ignore: cast_nullable_to_non_nullable
as String,serviceName: null == serviceName ? _self.serviceName : serviceName // ignore: cast_nullable_to_non_nullable
as String,day: null == day ? _self.day : day // ignore: cast_nullable_to_non_nullable
as ZonedDateTime,periods: null == periods ? _self._periods : periods // ignore: cast_nullable_to_non_nullable
as List<DayPart>,professionalName: freezed == professionalName ? _self.professionalName : professionalName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
