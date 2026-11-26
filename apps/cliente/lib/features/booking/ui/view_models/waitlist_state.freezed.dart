// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'waitlist_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$WaitlistState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is WaitlistState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'WaitlistState()';
}


}

/// @nodoc
class $WaitlistStateCopyWith<$Res>  {
$WaitlistStateCopyWith(WaitlistState _, $Res Function(WaitlistState) __);
}


/// Adds pattern-matching-related methods to [WaitlistState].
extension WaitlistStatePatterns on WaitlistState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( WaitlistInitial value)?  initial,TResult Function( WaitlistLoading value)?  loading,TResult Function( WaitlistFailure value)?  failure,TResult Function( WaitlistNoServices value)?  noServices,TResult Function( WaitlistDayUnavailable value)?  dayUnavailable,TResult Function( WaitlistReady value)?  ready,TResult Function( WaitlistDone value)?  done,required TResult orElse(),}){
final _that = this;
switch (_that) {
case WaitlistInitial() when initial != null:
return initial(_that);case WaitlistLoading() when loading != null:
return loading(_that);case WaitlistFailure() when failure != null:
return failure(_that);case WaitlistNoServices() when noServices != null:
return noServices(_that);case WaitlistDayUnavailable() when dayUnavailable != null:
return dayUnavailable(_that);case WaitlistReady() when ready != null:
return ready(_that);case WaitlistDone() when done != null:
return done(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( WaitlistInitial value)  initial,required TResult Function( WaitlistLoading value)  loading,required TResult Function( WaitlistFailure value)  failure,required TResult Function( WaitlistNoServices value)  noServices,required TResult Function( WaitlistDayUnavailable value)  dayUnavailable,required TResult Function( WaitlistReady value)  ready,required TResult Function( WaitlistDone value)  done,}){
final _that = this;
switch (_that) {
case WaitlistInitial():
return initial(_that);case WaitlistLoading():
return loading(_that);case WaitlistFailure():
return failure(_that);case WaitlistNoServices():
return noServices(_that);case WaitlistDayUnavailable():
return dayUnavailable(_that);case WaitlistReady():
return ready(_that);case WaitlistDone():
return done(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( WaitlistInitial value)?  initial,TResult? Function( WaitlistLoading value)?  loading,TResult? Function( WaitlistFailure value)?  failure,TResult? Function( WaitlistNoServices value)?  noServices,TResult? Function( WaitlistDayUnavailable value)?  dayUnavailable,TResult? Function( WaitlistReady value)?  ready,TResult? Function( WaitlistDone value)?  done,}){
final _that = this;
switch (_that) {
case WaitlistInitial() when initial != null:
return initial(_that);case WaitlistLoading() when loading != null:
return loading(_that);case WaitlistFailure() when failure != null:
return failure(_that);case WaitlistNoServices() when noServices != null:
return noServices(_that);case WaitlistDayUnavailable() when dayUnavailable != null:
return dayUnavailable(_that);case WaitlistReady() when ready != null:
return ready(_that);case WaitlistDone() when done != null:
return done(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function()?  loading,TResult Function( AppFailure failure)?  failure,TResult Function( String slug)?  noServices,TResult Function( String slug,  List<String> services,  String? professionalId)?  dayUnavailable,TResult Function( BookingDraft draft,  List<ZonedDateTime> dayOptions,  List<ZonedDateTime> days,  List<DayPart> periods,  bool submitting,  AppFailure? failure,  NotificationChannels? channels)?  ready,TResult Function()?  done,required TResult orElse(),}) {final _that = this;
switch (_that) {
case WaitlistInitial() when initial != null:
return initial();case WaitlistLoading() when loading != null:
return loading();case WaitlistFailure() when failure != null:
return failure(_that.failure);case WaitlistNoServices() when noServices != null:
return noServices(_that.slug);case WaitlistDayUnavailable() when dayUnavailable != null:
return dayUnavailable(_that.slug,_that.services,_that.professionalId);case WaitlistReady() when ready != null:
return ready(_that.draft,_that.dayOptions,_that.days,_that.periods,_that.submitting,_that.failure,_that.channels);case WaitlistDone() when done != null:
return done();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function()  loading,required TResult Function( AppFailure failure)  failure,required TResult Function( String slug)  noServices,required TResult Function( String slug,  List<String> services,  String? professionalId)  dayUnavailable,required TResult Function( BookingDraft draft,  List<ZonedDateTime> dayOptions,  List<ZonedDateTime> days,  List<DayPart> periods,  bool submitting,  AppFailure? failure,  NotificationChannels? channels)  ready,required TResult Function()  done,}) {final _that = this;
switch (_that) {
case WaitlistInitial():
return initial();case WaitlistLoading():
return loading();case WaitlistFailure():
return failure(_that.failure);case WaitlistNoServices():
return noServices(_that.slug);case WaitlistDayUnavailable():
return dayUnavailable(_that.slug,_that.services,_that.professionalId);case WaitlistReady():
return ready(_that.draft,_that.dayOptions,_that.days,_that.periods,_that.submitting,_that.failure,_that.channels);case WaitlistDone():
return done();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function()?  loading,TResult? Function( AppFailure failure)?  failure,TResult? Function( String slug)?  noServices,TResult? Function( String slug,  List<String> services,  String? professionalId)?  dayUnavailable,TResult? Function( BookingDraft draft,  List<ZonedDateTime> dayOptions,  List<ZonedDateTime> days,  List<DayPart> periods,  bool submitting,  AppFailure? failure,  NotificationChannels? channels)?  ready,TResult? Function()?  done,}) {final _that = this;
switch (_that) {
case WaitlistInitial() when initial != null:
return initial();case WaitlistLoading() when loading != null:
return loading();case WaitlistFailure() when failure != null:
return failure(_that.failure);case WaitlistNoServices() when noServices != null:
return noServices(_that.slug);case WaitlistDayUnavailable() when dayUnavailable != null:
return dayUnavailable(_that.slug,_that.services,_that.professionalId);case WaitlistReady() when ready != null:
return ready(_that.draft,_that.dayOptions,_that.days,_that.periods,_that.submitting,_that.failure,_that.channels);case WaitlistDone() when done != null:
return done();case _:
  return null;

}
}

}

/// @nodoc


class WaitlistInitial implements WaitlistState {
  const WaitlistInitial();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is WaitlistInitial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'WaitlistState.initial()';
}


}




/// @nodoc


class WaitlistLoading implements WaitlistState {
  const WaitlistLoading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is WaitlistLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'WaitlistState.loading()';
}


}




/// @nodoc


class WaitlistFailure implements WaitlistState {
  const WaitlistFailure(this.failure);
  

 final  AppFailure failure;

/// Create a copy of WaitlistState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WaitlistFailureCopyWith<WaitlistFailure> get copyWith => _$WaitlistFailureCopyWithImpl<WaitlistFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is WaitlistFailure&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failure);
}

@override
String toString() {
    return 'WaitlistState.failure(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $WaitlistFailureCopyWith<$Res> implements $WaitlistStateCopyWith<$Res> {
  factory $WaitlistFailureCopyWith(WaitlistFailure value, $Res Function(WaitlistFailure) _then) = _$WaitlistFailureCopyWithImpl;
@useResult
$Res call({
 AppFailure failure
});




}
/// @nodoc
class _$WaitlistFailureCopyWithImpl<$Res>
    implements $WaitlistFailureCopyWith<$Res> {
  _$WaitlistFailureCopyWithImpl(this._self, this._then);

  final WaitlistFailure _self;
  final $Res Function(WaitlistFailure) _then;

/// Create a copy of WaitlistState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(WaitlistFailure(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure,
  ));
}


}

/// @nodoc


class WaitlistNoServices implements WaitlistState {
  const WaitlistNoServices({required this.slug});
  

 final  String slug;

/// Create a copy of WaitlistState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WaitlistNoServicesCopyWith<WaitlistNoServices> get copyWith => _$WaitlistNoServicesCopyWithImpl<WaitlistNoServices>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is WaitlistNoServices&&(identical(other.slug, slug) || other.slug == slug));
}


@override
int get hashCode {
    return Object.hash(runtimeType,slug);
}

@override
String toString() {
    return 'WaitlistState.noServices(slug: $slug)';
}


}

/// @nodoc
abstract mixin class $WaitlistNoServicesCopyWith<$Res> implements $WaitlistStateCopyWith<$Res> {
  factory $WaitlistNoServicesCopyWith(WaitlistNoServices value, $Res Function(WaitlistNoServices) _then) = _$WaitlistNoServicesCopyWithImpl;
@useResult
$Res call({
 String slug
});




}
/// @nodoc
class _$WaitlistNoServicesCopyWithImpl<$Res>
    implements $WaitlistNoServicesCopyWith<$Res> {
  _$WaitlistNoServicesCopyWithImpl(this._self, this._then);

  final WaitlistNoServices _self;
  final $Res Function(WaitlistNoServices) _then;

/// Create a copy of WaitlistState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? slug = null,}) {
  return _then(WaitlistNoServices(
slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class WaitlistDayUnavailable implements WaitlistState {
  const WaitlistDayUnavailable({required this.slug, required  List<String> services, this.professionalId}): _services = services;
  

 final  String slug;
/// The services of the link, as `ServiceChoice.code`.
 final  List<String> _services;
/// The services of the link, as `ServiceChoice.code`.
 List<String> get services {
  if (_services is EqualUnmodifiableListView) return _services;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_services);
}

 final  String? professionalId;

/// Create a copy of WaitlistState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WaitlistDayUnavailableCopyWith<WaitlistDayUnavailable> get copyWith => _$WaitlistDayUnavailableCopyWithImpl<WaitlistDayUnavailable>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is WaitlistDayUnavailable&&(identical(other.slug, slug) || other.slug == slug)&&const DeepCollectionEquality().equals(other.services, _services)&&(identical(other.professionalId, professionalId) || other.professionalId == professionalId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,slug,const DeepCollectionEquality().hash(_services),professionalId);
}

@override
String toString() {
    return 'WaitlistState.dayUnavailable(slug: $slug, services: $services, professionalId: $professionalId)';
}


}

/// @nodoc
abstract mixin class $WaitlistDayUnavailableCopyWith<$Res> implements $WaitlistStateCopyWith<$Res> {
  factory $WaitlistDayUnavailableCopyWith(WaitlistDayUnavailable value, $Res Function(WaitlistDayUnavailable) _then) = _$WaitlistDayUnavailableCopyWithImpl;
@useResult
$Res call({
 String slug, List<String> services, String? professionalId
});




}
/// @nodoc
class _$WaitlistDayUnavailableCopyWithImpl<$Res>
    implements $WaitlistDayUnavailableCopyWith<$Res> {
  _$WaitlistDayUnavailableCopyWithImpl(this._self, this._then);

  final WaitlistDayUnavailable _self;
  final $Res Function(WaitlistDayUnavailable) _then;

/// Create a copy of WaitlistState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? slug = null,Object? services = null,Object? professionalId = freezed,}) {
  return _then(WaitlistDayUnavailable(
slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,services: null == services ? _self._services : services // ignore: cast_nullable_to_non_nullable
as List<String>,professionalId: freezed == professionalId ? _self.professionalId : professionalId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class WaitlistReady implements WaitlistState {
  const WaitlistReady({required this.draft, required  List<ZonedDateTime> dayOptions, required  List<ZonedDateTime> days, required  List<DayPart> periods, this.submitting = false, this.failure, this.channels}): _dayOptions = dayOptions,_days = days,_periods = periods;
  

 final  BookingDraft draft;
/// The days she can mark: the one she wanted and the open days around
/// it.
 final  List<ZonedDateTime> _dayOptions;
/// The days she can mark: the one she wanted and the open days around
/// it.
 List<ZonedDateTime> get dayOptions {
  if (_dayOptions is EqualUnmodifiableListView) return _dayOptions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_dayOptions);
}

 final  List<ZonedDateTime> _days;
 List<ZonedDateTime> get days {
  if (_days is EqualUnmodifiableListView) return _days;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_days);
}

 final  List<DayPart> _periods;
 List<DayPart> get periods {
  if (_periods is EqualUnmodifiableListView) return _periods;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_periods);
}

/// Joining the list.
@JsonKey() final  bool submitting;
/// Why joining the list did not work.
 final  AppFailure? failure;
/// The channels the notice of the time goes by (spec 005, R18); null
/// when nobody asked, and the screen keeps the words of spec 002.
 final  NotificationChannels? channels;

/// Create a copy of WaitlistState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WaitlistReadyCopyWith<WaitlistReady> get copyWith => _$WaitlistReadyCopyWithImpl<WaitlistReady>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is WaitlistReady&&(identical(other.draft, draft) || other.draft == draft)&&const DeepCollectionEquality().equals(other.dayOptions, _dayOptions)&&const DeepCollectionEquality().equals(other.days, _days)&&const DeepCollectionEquality().equals(other.periods, _periods)&&(identical(other.submitting, submitting) || other.submitting == submitting)&&(identical(other.failure, failure) || other.failure == failure)&&(identical(other.channels, channels) || other.channels == channels));
}


@override
int get hashCode {
    return Object.hash(runtimeType,draft,const DeepCollectionEquality().hash(_dayOptions),const DeepCollectionEquality().hash(_days),const DeepCollectionEquality().hash(_periods),submitting,failure,channels);
}

@override
String toString() {
    return 'WaitlistState.ready(draft: $draft, dayOptions: $dayOptions, days: $days, periods: $periods, submitting: $submitting, failure: $failure, channels: $channels)';
}


}

/// @nodoc
abstract mixin class $WaitlistReadyCopyWith<$Res> implements $WaitlistStateCopyWith<$Res> {
  factory $WaitlistReadyCopyWith(WaitlistReady value, $Res Function(WaitlistReady) _then) = _$WaitlistReadyCopyWithImpl;
@useResult
$Res call({
 BookingDraft draft, List<ZonedDateTime> dayOptions, List<ZonedDateTime> days, List<DayPart> periods, bool submitting, AppFailure? failure, NotificationChannels? channels
});


$BookingDraftCopyWith<$Res> get draft;$NotificationChannelsCopyWith<$Res>? get channels;

}
/// @nodoc
class _$WaitlistReadyCopyWithImpl<$Res>
    implements $WaitlistReadyCopyWith<$Res> {
  _$WaitlistReadyCopyWithImpl(this._self, this._then);

  final WaitlistReady _self;
  final $Res Function(WaitlistReady) _then;

/// Create a copy of WaitlistState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? draft = null,Object? dayOptions = null,Object? days = null,Object? periods = null,Object? submitting = null,Object? failure = freezed,Object? channels = freezed,}) {
  return _then(WaitlistReady(
draft: null == draft ? _self.draft : draft // ignore: cast_nullable_to_non_nullable
as BookingDraft,dayOptions: null == dayOptions ? _self._dayOptions : dayOptions // ignore: cast_nullable_to_non_nullable
as List<ZonedDateTime>,days: null == days ? _self._days : days // ignore: cast_nullable_to_non_nullable
as List<ZonedDateTime>,periods: null == periods ? _self._periods : periods // ignore: cast_nullable_to_non_nullable
as List<DayPart>,submitting: null == submitting ? _self.submitting : submitting // ignore: cast_nullable_to_non_nullable
as bool,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure?,channels: freezed == channels ? _self.channels : channels // ignore: cast_nullable_to_non_nullable
as NotificationChannels?,
  ));
}

/// Create a copy of WaitlistState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BookingDraftCopyWith<$Res> get draft {
  
  return $BookingDraftCopyWith<$Res>(_self.draft, (value) {
    return _then(_self.copyWith(draft: value));
  });
}/// Create a copy of WaitlistState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NotificationChannelsCopyWith<$Res>? get channels {
    if (_self.channels == null) {
    return null;
  }

  return $NotificationChannelsCopyWith<$Res>(_self.channels!, (value) {
    return _then(_self.copyWith(channels: value));
  });
}
}

/// @nodoc


class WaitlistDone implements WaitlistState {
  const WaitlistDone();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is WaitlistDone);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'WaitlistState.done()';
}


}




// dart format on
