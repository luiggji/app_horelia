// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'booking_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$BookingState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is BookingState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'BookingState()';
}


}

/// @nodoc
class $BookingStateCopyWith<$Res>  {
$BookingStateCopyWith(BookingState _, $Res Function(BookingState) __);
}


/// Adds pattern-matching-related methods to [BookingState].
extension BookingStatePatterns on BookingState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( BookingInitial value)?  initial,TResult Function( BookingLoading value)?  loading,TResult Function( BookingFailure value)?  failure,TResult Function( BookingNoServices value)?  noServices,TResult Function( BookingPickService value)?  pickService,TResult Function( BookingReady value)?  ready,TResult Function( BookingDone value)?  done,required TResult orElse(),}){
final _that = this;
switch (_that) {
case BookingInitial() when initial != null:
return initial(_that);case BookingLoading() when loading != null:
return loading(_that);case BookingFailure() when failure != null:
return failure(_that);case BookingNoServices() when noServices != null:
return noServices(_that);case BookingPickService() when pickService != null:
return pickService(_that);case BookingReady() when ready != null:
return ready(_that);case BookingDone() when done != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( BookingInitial value)  initial,required TResult Function( BookingLoading value)  loading,required TResult Function( BookingFailure value)  failure,required TResult Function( BookingNoServices value)  noServices,required TResult Function( BookingPickService value)  pickService,required TResult Function( BookingReady value)  ready,required TResult Function( BookingDone value)  done,}){
final _that = this;
switch (_that) {
case BookingInitial():
return initial(_that);case BookingLoading():
return loading(_that);case BookingFailure():
return failure(_that);case BookingNoServices():
return noServices(_that);case BookingPickService():
return pickService(_that);case BookingReady():
return ready(_that);case BookingDone():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( BookingInitial value)?  initial,TResult? Function( BookingLoading value)?  loading,TResult? Function( BookingFailure value)?  failure,TResult? Function( BookingNoServices value)?  noServices,TResult? Function( BookingPickService value)?  pickService,TResult? Function( BookingReady value)?  ready,TResult? Function( BookingDone value)?  done,}){
final _that = this;
switch (_that) {
case BookingInitial() when initial != null:
return initial(_that);case BookingLoading() when loading != null:
return loading(_that);case BookingFailure() when failure != null:
return failure(_that);case BookingNoServices() when noServices != null:
return noServices(_that);case BookingPickService() when pickService != null:
return pickService(_that);case BookingReady() when ready != null:
return ready(_that);case BookingDone() when done != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function()?  loading,TResult Function( AppFailure failure)?  failure,TResult Function( String slug,  bool serviceLeft)?  noServices,TResult Function( Place place,  Professional professional,  List<Service> services)?  pickService,TResult Function( BookingDraft draft,  BookingStep step,  List<List<Professional>> candidates,  DateTime nowUtc,  int lineIndex,  MonthAvailability? month,  bool monthLoading,  ZonedDateTime? day,  List<ZonedDateTime>? slots,  AppFailure? slotsFailure,  List<ZonedDateTime> alternatives,  ZonedDateTime? taken,  bool servicePickedHere,  bool submitting,  bool noPreferenceAllowed,  BookingNotice? notice,  AppFailure? failure)?  ready,TResult Function( BookingOutcome outcome)?  done,required TResult orElse(),}) {final _that = this;
switch (_that) {
case BookingInitial() when initial != null:
return initial();case BookingLoading() when loading != null:
return loading();case BookingFailure() when failure != null:
return failure(_that.failure);case BookingNoServices() when noServices != null:
return noServices(_that.slug,_that.serviceLeft);case BookingPickService() when pickService != null:
return pickService(_that.place,_that.professional,_that.services);case BookingReady() when ready != null:
return ready(_that.draft,_that.step,_that.candidates,_that.nowUtc,_that.lineIndex,_that.month,_that.monthLoading,_that.day,_that.slots,_that.slotsFailure,_that.alternatives,_that.taken,_that.servicePickedHere,_that.submitting,_that.noPreferenceAllowed,_that.notice,_that.failure);case BookingDone() when done != null:
return done(_that.outcome);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function()  loading,required TResult Function( AppFailure failure)  failure,required TResult Function( String slug,  bool serviceLeft)  noServices,required TResult Function( Place place,  Professional professional,  List<Service> services)  pickService,required TResult Function( BookingDraft draft,  BookingStep step,  List<List<Professional>> candidates,  DateTime nowUtc,  int lineIndex,  MonthAvailability? month,  bool monthLoading,  ZonedDateTime? day,  List<ZonedDateTime>? slots,  AppFailure? slotsFailure,  List<ZonedDateTime> alternatives,  ZonedDateTime? taken,  bool servicePickedHere,  bool submitting,  bool noPreferenceAllowed,  BookingNotice? notice,  AppFailure? failure)  ready,required TResult Function( BookingOutcome outcome)  done,}) {final _that = this;
switch (_that) {
case BookingInitial():
return initial();case BookingLoading():
return loading();case BookingFailure():
return failure(_that.failure);case BookingNoServices():
return noServices(_that.slug,_that.serviceLeft);case BookingPickService():
return pickService(_that.place,_that.professional,_that.services);case BookingReady():
return ready(_that.draft,_that.step,_that.candidates,_that.nowUtc,_that.lineIndex,_that.month,_that.monthLoading,_that.day,_that.slots,_that.slotsFailure,_that.alternatives,_that.taken,_that.servicePickedHere,_that.submitting,_that.noPreferenceAllowed,_that.notice,_that.failure);case BookingDone():
return done(_that.outcome);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function()?  loading,TResult? Function( AppFailure failure)?  failure,TResult? Function( String slug,  bool serviceLeft)?  noServices,TResult? Function( Place place,  Professional professional,  List<Service> services)?  pickService,TResult? Function( BookingDraft draft,  BookingStep step,  List<List<Professional>> candidates,  DateTime nowUtc,  int lineIndex,  MonthAvailability? month,  bool monthLoading,  ZonedDateTime? day,  List<ZonedDateTime>? slots,  AppFailure? slotsFailure,  List<ZonedDateTime> alternatives,  ZonedDateTime? taken,  bool servicePickedHere,  bool submitting,  bool noPreferenceAllowed,  BookingNotice? notice,  AppFailure? failure)?  ready,TResult? Function( BookingOutcome outcome)?  done,}) {final _that = this;
switch (_that) {
case BookingInitial() when initial != null:
return initial();case BookingLoading() when loading != null:
return loading();case BookingFailure() when failure != null:
return failure(_that.failure);case BookingNoServices() when noServices != null:
return noServices(_that.slug,_that.serviceLeft);case BookingPickService() when pickService != null:
return pickService(_that.place,_that.professional,_that.services);case BookingReady() when ready != null:
return ready(_that.draft,_that.step,_that.candidates,_that.nowUtc,_that.lineIndex,_that.month,_that.monthLoading,_that.day,_that.slots,_that.slotsFailure,_that.alternatives,_that.taken,_that.servicePickedHere,_that.submitting,_that.noPreferenceAllowed,_that.notice,_that.failure);case BookingDone() when done != null:
return done(_that.outcome);case _:
  return null;

}
}

}

/// @nodoc


class BookingInitial implements BookingState {
  const BookingInitial();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is BookingInitial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'BookingState.initial()';
}


}




/// @nodoc


class BookingLoading implements BookingState {
  const BookingLoading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is BookingLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'BookingState.loading()';
}


}




/// @nodoc


class BookingFailure implements BookingState {
  const BookingFailure(this.failure);
  

 final  AppFailure failure;

/// Create a copy of BookingState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BookingFailureCopyWith<BookingFailure> get copyWith => _$BookingFailureCopyWithImpl<BookingFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is BookingFailure&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failure);
}

@override
String toString() {
    return 'BookingState.failure(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $BookingFailureCopyWith<$Res> implements $BookingStateCopyWith<$Res> {
  factory $BookingFailureCopyWith(BookingFailure value, $Res Function(BookingFailure) _then) = _$BookingFailureCopyWithImpl;
@useResult
$Res call({
 AppFailure failure
});




}
/// @nodoc
class _$BookingFailureCopyWithImpl<$Res>
    implements $BookingFailureCopyWith<$Res> {
  _$BookingFailureCopyWithImpl(this._self, this._then);

  final BookingFailure _self;
  final $Res Function(BookingFailure) _then;

/// Create a copy of BookingState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(BookingFailure(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure,
  ));
}


}

/// @nodoc


class BookingNoServices implements BookingState {
  const BookingNoServices({required this.slug, this.serviceLeft = false});
  

 final  String slug;
/// The service she was booking left the place while she chose (spec
/// 005, `service_unavailable`).
@JsonKey() final  bool serviceLeft;

/// Create a copy of BookingState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BookingNoServicesCopyWith<BookingNoServices> get copyWith => _$BookingNoServicesCopyWithImpl<BookingNoServices>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is BookingNoServices&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.serviceLeft, serviceLeft) || other.serviceLeft == serviceLeft));
}


@override
int get hashCode {
    return Object.hash(runtimeType,slug,serviceLeft);
}

@override
String toString() {
    return 'BookingState.noServices(slug: $slug, serviceLeft: $serviceLeft)';
}


}

/// @nodoc
abstract mixin class $BookingNoServicesCopyWith<$Res> implements $BookingStateCopyWith<$Res> {
  factory $BookingNoServicesCopyWith(BookingNoServices value, $Res Function(BookingNoServices) _then) = _$BookingNoServicesCopyWithImpl;
@useResult
$Res call({
 String slug, bool serviceLeft
});




}
/// @nodoc
class _$BookingNoServicesCopyWithImpl<$Res>
    implements $BookingNoServicesCopyWith<$Res> {
  _$BookingNoServicesCopyWithImpl(this._self, this._then);

  final BookingNoServices _self;
  final $Res Function(BookingNoServices) _then;

/// Create a copy of BookingState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? slug = null,Object? serviceLeft = null,}) {
  return _then(BookingNoServices(
slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,serviceLeft: null == serviceLeft ? _self.serviceLeft : serviceLeft // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc


class BookingPickService implements BookingState {
  const BookingPickService({required this.place, required this.professional, required  List<Service> services}): _services = services;
  

 final  Place place;
 final  Professional professional;
/// What she does at the place, in the order of the place.
 final  List<Service> _services;
/// What she does at the place, in the order of the place.
 List<Service> get services {
  if (_services is EqualUnmodifiableListView) return _services;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_services);
}


/// Create a copy of BookingState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BookingPickServiceCopyWith<BookingPickService> get copyWith => _$BookingPickServiceCopyWithImpl<BookingPickService>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is BookingPickService&&(identical(other.place, place) || other.place == place)&&(identical(other.professional, professional) || other.professional == professional)&&const DeepCollectionEquality().equals(other.services, _services));
}


@override
int get hashCode {
    return Object.hash(runtimeType,place,professional,const DeepCollectionEquality().hash(_services));
}

@override
String toString() {
    return 'BookingState.pickService(place: $place, professional: $professional, services: $services)';
}


}

/// @nodoc
abstract mixin class $BookingPickServiceCopyWith<$Res> implements $BookingStateCopyWith<$Res> {
  factory $BookingPickServiceCopyWith(BookingPickService value, $Res Function(BookingPickService) _then) = _$BookingPickServiceCopyWithImpl;
@useResult
$Res call({
 Place place, Professional professional, List<Service> services
});


$PlaceCopyWith<$Res> get place;$ProfessionalCopyWith<$Res> get professional;

}
/// @nodoc
class _$BookingPickServiceCopyWithImpl<$Res>
    implements $BookingPickServiceCopyWith<$Res> {
  _$BookingPickServiceCopyWithImpl(this._self, this._then);

  final BookingPickService _self;
  final $Res Function(BookingPickService) _then;

/// Create a copy of BookingState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? place = null,Object? professional = null,Object? services = null,}) {
  return _then(BookingPickService(
place: null == place ? _self.place : place // ignore: cast_nullable_to_non_nullable
as Place,professional: null == professional ? _self.professional : professional // ignore: cast_nullable_to_non_nullable
as Professional,services: null == services ? _self._services : services // ignore: cast_nullable_to_non_nullable
as List<Service>,
  ));
}

/// Create a copy of BookingState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PlaceCopyWith<$Res> get place {
  
  return $PlaceCopyWith<$Res>(_self.place, (value) {
    return _then(_self.copyWith(place: value));
  });
}/// Create a copy of BookingState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProfessionalCopyWith<$Res> get professional {
  
  return $ProfessionalCopyWith<$Res>(_self.professional, (value) {
    return _then(_self.copyWith(professional: value));
  });
}
}

/// @nodoc


class BookingReady implements BookingState {
  const BookingReady({required this.draft, required this.step, required  List<List<Professional>> candidates, required this.nowUtc, this.lineIndex = 0, this.month, this.monthLoading = false, this.day,  List<ZonedDateTime>? slots, this.slotsFailure,  List<ZonedDateTime> alternatives = const <ZonedDateTime>[], this.taken, this.servicePickedHere = false, this.submitting = false, this.noPreferenceAllowed = true, this.notice, this.failure}): _candidates = candidates,_slots = slots,_alternatives = alternatives;
  

 final  BookingDraft draft;
 final  BookingStep step;
/// Who does each service of the draft, in the same order.
 final  List<List<Professional>> _candidates;
/// Who does each service of the draft, in the same order.
 List<List<Professional>> get candidates {
  if (_candidates is EqualUnmodifiableListView) return _candidates;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_candidates);
}

/// When the booking opened: what "Hoje" and "Amanhã" are counted from.
 final  DateTime nowUtc;
/// The service "Com quem?" is asking about.
@JsonKey() final  int lineIndex;
/// The month on the calendar; null until the schedule opens.
 final  MonthAvailability? month;
/// Loading or changing the month.
@JsonKey() final  bool monthLoading;
/// The chosen day.
 final  ZonedDateTime? day;
/// The free times of the chosen day; null while they load. Empty on a
/// full day.
 final  List<ZonedDateTime>? _slots;
/// The free times of the chosen day; null while they load. Empty on a
/// full day.
 List<ZonedDateTime>? get slots {
  final value = _slots;
  if (value == null) return null;
  if (_slots is EqualUnmodifiableListView) return _slots;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

/// Why the free times of the chosen day did not load.
 final  AppFailure? slotsFailure;
/// The free times closest to a full day or to a time that was taken.
 final  List<ZonedDateTime> _alternatives;
/// The free times closest to a full day or to a time that was taken.
@JsonKey() List<ZonedDateTime> get alternatives {
  if (_alternatives is EqualUnmodifiableListView) return _alternatives;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_alternatives);
}

/// The time someone else took first (CLI-37).
 final  ZonedDateTime? taken;
/// The service was picked on this screen ([BookingPickService]): back
/// from the first "Com quem?" returns to that choice.
@JsonKey() final  bool servicePickedHere;
/// Booking.
@JsonKey() final  bool submitting;
/// Whether "Sem preferência" is offered; the place may turn it off.
@JsonKey() final  bool noPreferenceAllowed;
/// Why "Com quem?" opened again, until she chooses.
 final  BookingNotice? notice;
/// Why the calendar or the booking did not work.
 final  AppFailure? failure;

/// Create a copy of BookingState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BookingReadyCopyWith<BookingReady> get copyWith => _$BookingReadyCopyWithImpl<BookingReady>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is BookingReady&&(identical(other.draft, draft) || other.draft == draft)&&(identical(other.step, step) || other.step == step)&&const DeepCollectionEquality().equals(other.candidates, _candidates)&&(identical(other.nowUtc, nowUtc) || other.nowUtc == nowUtc)&&(identical(other.lineIndex, lineIndex) || other.lineIndex == lineIndex)&&(identical(other.month, month) || other.month == month)&&(identical(other.monthLoading, monthLoading) || other.monthLoading == monthLoading)&&(identical(other.day, day) || other.day == day)&&const DeepCollectionEquality().equals(other.slots, _slots)&&(identical(other.slotsFailure, slotsFailure) || other.slotsFailure == slotsFailure)&&const DeepCollectionEquality().equals(other.alternatives, _alternatives)&&(identical(other.taken, taken) || other.taken == taken)&&(identical(other.servicePickedHere, servicePickedHere) || other.servicePickedHere == servicePickedHere)&&(identical(other.submitting, submitting) || other.submitting == submitting)&&(identical(other.noPreferenceAllowed, noPreferenceAllowed) || other.noPreferenceAllowed == noPreferenceAllowed)&&(identical(other.notice, notice) || other.notice == notice)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,draft,step,const DeepCollectionEquality().hash(_candidates),nowUtc,lineIndex,month,monthLoading,day,const DeepCollectionEquality().hash(_slots),slotsFailure,const DeepCollectionEquality().hash(_alternatives),taken,servicePickedHere,submitting,noPreferenceAllowed,notice,failure);
}

@override
String toString() {
    return 'BookingState.ready(draft: $draft, step: $step, candidates: $candidates, nowUtc: $nowUtc, lineIndex: $lineIndex, month: $month, monthLoading: $monthLoading, day: $day, slots: $slots, slotsFailure: $slotsFailure, alternatives: $alternatives, taken: $taken, servicePickedHere: $servicePickedHere, submitting: $submitting, noPreferenceAllowed: $noPreferenceAllowed, notice: $notice, failure: $failure)';
}


}

/// @nodoc
abstract mixin class $BookingReadyCopyWith<$Res> implements $BookingStateCopyWith<$Res> {
  factory $BookingReadyCopyWith(BookingReady value, $Res Function(BookingReady) _then) = _$BookingReadyCopyWithImpl;
@useResult
$Res call({
 BookingDraft draft, BookingStep step, List<List<Professional>> candidates, DateTime nowUtc, int lineIndex, MonthAvailability? month, bool monthLoading, ZonedDateTime? day, List<ZonedDateTime>? slots, AppFailure? slotsFailure, List<ZonedDateTime> alternatives, ZonedDateTime? taken, bool servicePickedHere, bool submitting, bool noPreferenceAllowed, BookingNotice? notice, AppFailure? failure
});


$BookingDraftCopyWith<$Res> get draft;$MonthAvailabilityCopyWith<$Res>? get month;

}
/// @nodoc
class _$BookingReadyCopyWithImpl<$Res>
    implements $BookingReadyCopyWith<$Res> {
  _$BookingReadyCopyWithImpl(this._self, this._then);

  final BookingReady _self;
  final $Res Function(BookingReady) _then;

/// Create a copy of BookingState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? draft = null,Object? step = null,Object? candidates = null,Object? nowUtc = null,Object? lineIndex = null,Object? month = freezed,Object? monthLoading = null,Object? day = freezed,Object? slots = freezed,Object? slotsFailure = freezed,Object? alternatives = null,Object? taken = freezed,Object? servicePickedHere = null,Object? submitting = null,Object? noPreferenceAllowed = null,Object? notice = freezed,Object? failure = freezed,}) {
  return _then(BookingReady(
draft: null == draft ? _self.draft : draft // ignore: cast_nullable_to_non_nullable
as BookingDraft,step: null == step ? _self.step : step // ignore: cast_nullable_to_non_nullable
as BookingStep,candidates: null == candidates ? _self._candidates : candidates // ignore: cast_nullable_to_non_nullable
as List<List<Professional>>,nowUtc: null == nowUtc ? _self.nowUtc : nowUtc // ignore: cast_nullable_to_non_nullable
as DateTime,lineIndex: null == lineIndex ? _self.lineIndex : lineIndex // ignore: cast_nullable_to_non_nullable
as int,month: freezed == month ? _self.month : month // ignore: cast_nullable_to_non_nullable
as MonthAvailability?,monthLoading: null == monthLoading ? _self.monthLoading : monthLoading // ignore: cast_nullable_to_non_nullable
as bool,day: freezed == day ? _self.day : day // ignore: cast_nullable_to_non_nullable
as ZonedDateTime?,slots: freezed == slots ? _self._slots : slots // ignore: cast_nullable_to_non_nullable
as List<ZonedDateTime>?,slotsFailure: freezed == slotsFailure ? _self.slotsFailure : slotsFailure // ignore: cast_nullable_to_non_nullable
as AppFailure?,alternatives: null == alternatives ? _self._alternatives : alternatives // ignore: cast_nullable_to_non_nullable
as List<ZonedDateTime>,taken: freezed == taken ? _self.taken : taken // ignore: cast_nullable_to_non_nullable
as ZonedDateTime?,servicePickedHere: null == servicePickedHere ? _self.servicePickedHere : servicePickedHere // ignore: cast_nullable_to_non_nullable
as bool,submitting: null == submitting ? _self.submitting : submitting // ignore: cast_nullable_to_non_nullable
as bool,noPreferenceAllowed: null == noPreferenceAllowed ? _self.noPreferenceAllowed : noPreferenceAllowed // ignore: cast_nullable_to_non_nullable
as bool,notice: freezed == notice ? _self.notice : notice // ignore: cast_nullable_to_non_nullable
as BookingNotice?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure?,
  ));
}

/// Create a copy of BookingState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BookingDraftCopyWith<$Res> get draft {
  
  return $BookingDraftCopyWith<$Res>(_self.draft, (value) {
    return _then(_self.copyWith(draft: value));
  });
}/// Create a copy of BookingState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MonthAvailabilityCopyWith<$Res>? get month {
    if (_self.month == null) {
    return null;
  }

  return $MonthAvailabilityCopyWith<$Res>(_self.month!, (value) {
    return _then(_self.copyWith(month: value));
  });
}
}

/// @nodoc


class BookingDone implements BookingState {
  const BookingDone({required this.outcome});
  

 final  BookingOutcome outcome;

/// Create a copy of BookingState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BookingDoneCopyWith<BookingDone> get copyWith => _$BookingDoneCopyWithImpl<BookingDone>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is BookingDone&&(identical(other.outcome, outcome) || other.outcome == outcome));
}


@override
int get hashCode {
    return Object.hash(runtimeType,outcome);
}

@override
String toString() {
    return 'BookingState.done(outcome: $outcome)';
}


}

/// @nodoc
abstract mixin class $BookingDoneCopyWith<$Res> implements $BookingStateCopyWith<$Res> {
  factory $BookingDoneCopyWith(BookingDone value, $Res Function(BookingDone) _then) = _$BookingDoneCopyWithImpl;
@useResult
$Res call({
 BookingOutcome outcome
});


$BookingOutcomeCopyWith<$Res> get outcome;

}
/// @nodoc
class _$BookingDoneCopyWithImpl<$Res>
    implements $BookingDoneCopyWith<$Res> {
  _$BookingDoneCopyWithImpl(this._self, this._then);

  final BookingDone _self;
  final $Res Function(BookingDone) _then;

/// Create a copy of BookingState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? outcome = null,}) {
  return _then(BookingDone(
outcome: null == outcome ? _self.outcome : outcome // ignore: cast_nullable_to_non_nullable
as BookingOutcome,
  ));
}

/// Create a copy of BookingState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BookingOutcomeCopyWith<$Res> get outcome {
  
  return $BookingOutcomeCopyWith<$Res>(_self.outcome, (value) {
    return _then(_self.copyWith(outcome: value));
  });
}
}

// dart format on
