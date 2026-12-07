// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'salon_reschedule_view_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RescheduleFlow {

 SalonAppointment get appointment; BookingCatalog get catalog; SalonDate get today; int get year; int get month;/// The professional of each service, by item.
 Map<String, String> get staffByItem; BookingTimeMode get mode; MonthAvailability? get monthDays; bool get monthLoading; AppFailure? get monthFailure; SalonDate? get date; List<DateTime>? get slots; bool get slotsLoading; AppFailure? get slotsFailure; DateTime? get slot; FitInTime? get fitInTime; bool get submitting; AppFailure? get refusal; BookingNeedsConfirmation? get confirmation; List<AgendaConflictItem> get conflict;
/// Create a copy of RescheduleFlow
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RescheduleFlowCopyWith<RescheduleFlow> get copyWith => _$RescheduleFlowCopyWithImpl<RescheduleFlow>(this as RescheduleFlow, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RescheduleFlow;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RescheduleFlow&&(identical(other.appointment, _this.appointment) || other.appointment == _this.appointment)&&(identical(other.catalog, _this.catalog) || other.catalog == _this.catalog)&&(identical(other.today, _this.today) || other.today == _this.today)&&(identical(other.year, _this.year) || other.year == _this.year)&&(identical(other.month, _this.month) || other.month == _this.month)&&const DeepCollectionEquality().equals(other.staffByItem, _this.staffByItem)&&(identical(other.mode, _this.mode) || other.mode == _this.mode)&&(identical(other.monthDays, _this.monthDays) || other.monthDays == _this.monthDays)&&(identical(other.monthLoading, _this.monthLoading) || other.monthLoading == _this.monthLoading)&&(identical(other.monthFailure, _this.monthFailure) || other.monthFailure == _this.monthFailure)&&(identical(other.date, _this.date) || other.date == _this.date)&&const DeepCollectionEquality().equals(other.slots, _this.slots)&&(identical(other.slotsLoading, _this.slotsLoading) || other.slotsLoading == _this.slotsLoading)&&(identical(other.slotsFailure, _this.slotsFailure) || other.slotsFailure == _this.slotsFailure)&&(identical(other.slot, _this.slot) || other.slot == _this.slot)&&(identical(other.fitInTime, _this.fitInTime) || other.fitInTime == _this.fitInTime)&&(identical(other.submitting, _this.submitting) || other.submitting == _this.submitting)&&(identical(other.refusal, _this.refusal) || other.refusal == _this.refusal)&&(identical(other.confirmation, _this.confirmation) || other.confirmation == _this.confirmation)&&const DeepCollectionEquality().equals(other.conflict, _this.conflict));
}


@override
int get hashCode {
  final _this = this as RescheduleFlow;
  return Object.hashAll([runtimeType,_this.appointment,_this.catalog,_this.today,_this.year,_this.month,const DeepCollectionEquality().hash(_this.staffByItem),_this.mode,_this.monthDays,_this.monthLoading,_this.monthFailure,_this.date,const DeepCollectionEquality().hash(_this.slots),_this.slotsLoading,_this.slotsFailure,_this.slot,_this.fitInTime,_this.submitting,_this.refusal,_this.confirmation,const DeepCollectionEquality().hash(_this.conflict)]);
}

@override
String toString() {
  final _this = this as RescheduleFlow;
  return 'RescheduleFlow(appointment: ${_this.appointment}, catalog: ${_this.catalog}, today: ${_this.today}, year: ${_this.year}, month: ${_this.month}, staffByItem: ${_this.staffByItem}, mode: ${_this.mode}, monthDays: ${_this.monthDays}, monthLoading: ${_this.monthLoading}, monthFailure: ${_this.monthFailure}, date: ${_this.date}, slots: ${_this.slots}, slotsLoading: ${_this.slotsLoading}, slotsFailure: ${_this.slotsFailure}, slot: ${_this.slot}, fitInTime: ${_this.fitInTime}, submitting: ${_this.submitting}, refusal: ${_this.refusal}, confirmation: ${_this.confirmation}, conflict: ${_this.conflict})';
}


}

/// @nodoc
abstract mixin class $RescheduleFlowCopyWith<$Res>  {
  factory $RescheduleFlowCopyWith(RescheduleFlow value, $Res Function(RescheduleFlow) _then) = _$RescheduleFlowCopyWithImpl;
@useResult
$Res call({
 SalonAppointment appointment, BookingCatalog catalog, SalonDate today, int year, int month, Map<String, String> staffByItem, BookingTimeMode mode, MonthAvailability? monthDays, bool monthLoading, AppFailure? monthFailure, SalonDate? date, List<DateTime>? slots, bool slotsLoading, AppFailure? slotsFailure, DateTime? slot, FitInTime? fitInTime, bool submitting, AppFailure? refusal, BookingNeedsConfirmation? confirmation, List<AgendaConflictItem> conflict
});




}
/// @nodoc
class _$RescheduleFlowCopyWithImpl<$Res>
    implements $RescheduleFlowCopyWith<$Res> {
  _$RescheduleFlowCopyWithImpl(this._self, this._then);

  final RescheduleFlow _self;
  final $Res Function(RescheduleFlow) _then;

/// Create a copy of RescheduleFlow
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? appointment = null,Object? catalog = null,Object? today = null,Object? year = null,Object? month = null,Object? staffByItem = null,Object? mode = null,Object? monthDays = freezed,Object? monthLoading = null,Object? monthFailure = freezed,Object? date = freezed,Object? slots = freezed,Object? slotsLoading = null,Object? slotsFailure = freezed,Object? slot = freezed,Object? fitInTime = freezed,Object? submitting = null,Object? refusal = freezed,Object? confirmation = freezed,Object? conflict = null,}) {
  return _then(RescheduleFlow(
appointment: null == appointment ? _self.appointment : appointment // ignore: cast_nullable_to_non_nullable
as SalonAppointment,catalog: null == catalog ? _self.catalog : catalog // ignore: cast_nullable_to_non_nullable
as BookingCatalog,today: null == today ? _self.today : today // ignore: cast_nullable_to_non_nullable
as SalonDate,year: null == year ? _self.year : year // ignore: cast_nullable_to_non_nullable
as int,month: null == month ? _self.month : month // ignore: cast_nullable_to_non_nullable
as int,staffByItem: null == staffByItem ? _self.staffByItem : staffByItem // ignore: cast_nullable_to_non_nullable
as Map<String, String>,mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as BookingTimeMode,monthDays: freezed == monthDays ? _self.monthDays : monthDays // ignore: cast_nullable_to_non_nullable
as MonthAvailability?,monthLoading: null == monthLoading ? _self.monthLoading : monthLoading // ignore: cast_nullable_to_non_nullable
as bool,monthFailure: freezed == monthFailure ? _self.monthFailure : monthFailure // ignore: cast_nullable_to_non_nullable
as AppFailure?,date: freezed == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as SalonDate?,slots: freezed == slots ? _self.slots : slots // ignore: cast_nullable_to_non_nullable
as List<DateTime>?,slotsLoading: null == slotsLoading ? _self.slotsLoading : slotsLoading // ignore: cast_nullable_to_non_nullable
as bool,slotsFailure: freezed == slotsFailure ? _self.slotsFailure : slotsFailure // ignore: cast_nullable_to_non_nullable
as AppFailure?,slot: freezed == slot ? _self.slot : slot // ignore: cast_nullable_to_non_nullable
as DateTime?,fitInTime: freezed == fitInTime ? _self.fitInTime : fitInTime // ignore: cast_nullable_to_non_nullable
as FitInTime?,submitting: null == submitting ? _self.submitting : submitting // ignore: cast_nullable_to_non_nullable
as bool,refusal: freezed == refusal ? _self.refusal : refusal // ignore: cast_nullable_to_non_nullable
as AppFailure?,confirmation: freezed == confirmation ? _self.confirmation : confirmation // ignore: cast_nullable_to_non_nullable
as BookingNeedsConfirmation?,conflict: null == conflict ? _self.conflict : conflict // ignore: cast_nullable_to_non_nullable
as List<AgendaConflictItem>,
  ));
}

}


/// Adds pattern-matching-related methods to [RescheduleFlow].
extension RescheduleFlowPatterns on RescheduleFlow {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RescheduleFlow value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RescheduleFlow() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RescheduleFlow value)  $default,){
final _that = this;
switch (_that) {
case _RescheduleFlow():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RescheduleFlow value)?  $default,){
final _that = this;
switch (_that) {
case _RescheduleFlow() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( SalonAppointment appointment,  BookingCatalog catalog,  SalonDate today,  int year,  int month,  Map<String, String> staffByItem,  BookingTimeMode mode,  MonthAvailability? monthDays,  bool monthLoading,  AppFailure? monthFailure,  SalonDate? date,  List<DateTime>? slots,  bool slotsLoading,  AppFailure? slotsFailure,  DateTime? slot,  FitInTime? fitInTime,  bool submitting,  AppFailure? refusal,  BookingNeedsConfirmation? confirmation,  List<AgendaConflictItem> conflict)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RescheduleFlow() when $default != null:
return $default(_that.appointment,_that.catalog,_that.today,_that.year,_that.month,_that.staffByItem,_that.mode,_that.monthDays,_that.monthLoading,_that.monthFailure,_that.date,_that.slots,_that.slotsLoading,_that.slotsFailure,_that.slot,_that.fitInTime,_that.submitting,_that.refusal,_that.confirmation,_that.conflict);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( SalonAppointment appointment,  BookingCatalog catalog,  SalonDate today,  int year,  int month,  Map<String, String> staffByItem,  BookingTimeMode mode,  MonthAvailability? monthDays,  bool monthLoading,  AppFailure? monthFailure,  SalonDate? date,  List<DateTime>? slots,  bool slotsLoading,  AppFailure? slotsFailure,  DateTime? slot,  FitInTime? fitInTime,  bool submitting,  AppFailure? refusal,  BookingNeedsConfirmation? confirmation,  List<AgendaConflictItem> conflict)  $default,) {final _that = this;
switch (_that) {
case _RescheduleFlow():
return $default(_that.appointment,_that.catalog,_that.today,_that.year,_that.month,_that.staffByItem,_that.mode,_that.monthDays,_that.monthLoading,_that.monthFailure,_that.date,_that.slots,_that.slotsLoading,_that.slotsFailure,_that.slot,_that.fitInTime,_that.submitting,_that.refusal,_that.confirmation,_that.conflict);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( SalonAppointment appointment,  BookingCatalog catalog,  SalonDate today,  int year,  int month,  Map<String, String> staffByItem,  BookingTimeMode mode,  MonthAvailability? monthDays,  bool monthLoading,  AppFailure? monthFailure,  SalonDate? date,  List<DateTime>? slots,  bool slotsLoading,  AppFailure? slotsFailure,  DateTime? slot,  FitInTime? fitInTime,  bool submitting,  AppFailure? refusal,  BookingNeedsConfirmation? confirmation,  List<AgendaConflictItem> conflict)?  $default,) {final _that = this;
switch (_that) {
case _RescheduleFlow() when $default != null:
return $default(_that.appointment,_that.catalog,_that.today,_that.year,_that.month,_that.staffByItem,_that.mode,_that.monthDays,_that.monthLoading,_that.monthFailure,_that.date,_that.slots,_that.slotsLoading,_that.slotsFailure,_that.slot,_that.fitInTime,_that.submitting,_that.refusal,_that.confirmation,_that.conflict);case _:
  return null;

}
}

}

/// @nodoc


class _RescheduleFlow extends RescheduleFlow {
  const _RescheduleFlow({required this.appointment, required this.catalog, required this.today, required this.year, required this.month, required  Map<String, String> staffByItem, this.mode = BookingTimeMode.free, this.monthDays, this.monthLoading = false, this.monthFailure, this.date,  List<DateTime>? slots, this.slotsLoading = false, this.slotsFailure, this.slot, this.fitInTime, this.submitting = false, this.refusal, this.confirmation,  List<AgendaConflictItem> conflict = const <AgendaConflictItem>[]}): _staffByItem = staffByItem,_slots = slots,_conflict = conflict,super._();
  

@override final  SalonAppointment appointment;
@override final  BookingCatalog catalog;
@override final  SalonDate today;
@override final  int year;
@override final  int month;
/// The professional of each service, by item.
 final  Map<String, String> _staffByItem;
/// The professional of each service, by item.
@override Map<String, String> get staffByItem {
  if (_staffByItem is EqualUnmodifiableMapView) return _staffByItem;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_staffByItem);
}

@override@JsonKey() final  BookingTimeMode mode;
@override final  MonthAvailability? monthDays;
@override@JsonKey() final  bool monthLoading;
@override final  AppFailure? monthFailure;
@override final  SalonDate? date;
 final  List<DateTime>? _slots;
@override List<DateTime>? get slots {
  final value = _slots;
  if (value == null) return null;
  if (_slots is EqualUnmodifiableListView) return _slots;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override@JsonKey() final  bool slotsLoading;
@override final  AppFailure? slotsFailure;
@override final  DateTime? slot;
@override final  FitInTime? fitInTime;
@override@JsonKey() final  bool submitting;
@override final  AppFailure? refusal;
@override final  BookingNeedsConfirmation? confirmation;
 final  List<AgendaConflictItem> _conflict;
@override@JsonKey() List<AgendaConflictItem> get conflict {
  if (_conflict is EqualUnmodifiableListView) return _conflict;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_conflict);
}


/// Create a copy of RescheduleFlow
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RescheduleFlowCopyWith<_RescheduleFlow> get copyWith => __$RescheduleFlowCopyWithImpl<_RescheduleFlow>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RescheduleFlow&&(identical(other.appointment, appointment) || other.appointment == appointment)&&(identical(other.catalog, catalog) || other.catalog == catalog)&&(identical(other.today, today) || other.today == today)&&(identical(other.year, year) || other.year == year)&&(identical(other.month, month) || other.month == month)&&const DeepCollectionEquality().equals(other.staffByItem, _staffByItem)&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.monthDays, monthDays) || other.monthDays == monthDays)&&(identical(other.monthLoading, monthLoading) || other.monthLoading == monthLoading)&&(identical(other.monthFailure, monthFailure) || other.monthFailure == monthFailure)&&(identical(other.date, date) || other.date == date)&&const DeepCollectionEquality().equals(other.slots, _slots)&&(identical(other.slotsLoading, slotsLoading) || other.slotsLoading == slotsLoading)&&(identical(other.slotsFailure, slotsFailure) || other.slotsFailure == slotsFailure)&&(identical(other.slot, slot) || other.slot == slot)&&(identical(other.fitInTime, fitInTime) || other.fitInTime == fitInTime)&&(identical(other.submitting, submitting) || other.submitting == submitting)&&(identical(other.refusal, refusal) || other.refusal == refusal)&&(identical(other.confirmation, confirmation) || other.confirmation == confirmation)&&const DeepCollectionEquality().equals(other.conflict, _conflict));
}


@override
int get hashCode {
    return Object.hashAll([runtimeType,appointment,catalog,today,year,month,const DeepCollectionEquality().hash(_staffByItem),mode,monthDays,monthLoading,monthFailure,date,const DeepCollectionEquality().hash(_slots),slotsLoading,slotsFailure,slot,fitInTime,submitting,refusal,confirmation,const DeepCollectionEquality().hash(_conflict)]);
}

@override
String toString() {
    return 'RescheduleFlow(appointment: $appointment, catalog: $catalog, today: $today, year: $year, month: $month, staffByItem: $staffByItem, mode: $mode, monthDays: $monthDays, monthLoading: $monthLoading, monthFailure: $monthFailure, date: $date, slots: $slots, slotsLoading: $slotsLoading, slotsFailure: $slotsFailure, slot: $slot, fitInTime: $fitInTime, submitting: $submitting, refusal: $refusal, confirmation: $confirmation, conflict: $conflict)';
}


}

/// @nodoc
abstract mixin class _$RescheduleFlowCopyWith<$Res> implements $RescheduleFlowCopyWith<$Res> {
  factory _$RescheduleFlowCopyWith(_RescheduleFlow value, $Res Function(_RescheduleFlow) _then) = __$RescheduleFlowCopyWithImpl;
@override @useResult
$Res call({
 SalonAppointment appointment, BookingCatalog catalog, SalonDate today, int year, int month, Map<String, String> staffByItem, BookingTimeMode mode, MonthAvailability? monthDays, bool monthLoading, AppFailure? monthFailure, SalonDate? date, List<DateTime>? slots, bool slotsLoading, AppFailure? slotsFailure, DateTime? slot, FitInTime? fitInTime, bool submitting, AppFailure? refusal, BookingNeedsConfirmation? confirmation, List<AgendaConflictItem> conflict
});




}
/// @nodoc
class __$RescheduleFlowCopyWithImpl<$Res>
    implements _$RescheduleFlowCopyWith<$Res> {
  __$RescheduleFlowCopyWithImpl(this._self, this._then);

  final _RescheduleFlow _self;
  final $Res Function(_RescheduleFlow) _then;

/// Create a copy of RescheduleFlow
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? appointment = null,Object? catalog = null,Object? today = null,Object? year = null,Object? month = null,Object? staffByItem = null,Object? mode = null,Object? monthDays = freezed,Object? monthLoading = null,Object? monthFailure = freezed,Object? date = freezed,Object? slots = freezed,Object? slotsLoading = null,Object? slotsFailure = freezed,Object? slot = freezed,Object? fitInTime = freezed,Object? submitting = null,Object? refusal = freezed,Object? confirmation = freezed,Object? conflict = null,}) {
  return _then(_RescheduleFlow(
appointment: null == appointment ? _self.appointment : appointment // ignore: cast_nullable_to_non_nullable
as SalonAppointment,catalog: null == catalog ? _self.catalog : catalog // ignore: cast_nullable_to_non_nullable
as BookingCatalog,today: null == today ? _self.today : today // ignore: cast_nullable_to_non_nullable
as SalonDate,year: null == year ? _self.year : year // ignore: cast_nullable_to_non_nullable
as int,month: null == month ? _self.month : month // ignore: cast_nullable_to_non_nullable
as int,staffByItem: null == staffByItem ? _self._staffByItem : staffByItem // ignore: cast_nullable_to_non_nullable
as Map<String, String>,mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as BookingTimeMode,monthDays: freezed == monthDays ? _self.monthDays : monthDays // ignore: cast_nullable_to_non_nullable
as MonthAvailability?,monthLoading: null == monthLoading ? _self.monthLoading : monthLoading // ignore: cast_nullable_to_non_nullable
as bool,monthFailure: freezed == monthFailure ? _self.monthFailure : monthFailure // ignore: cast_nullable_to_non_nullable
as AppFailure?,date: freezed == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as SalonDate?,slots: freezed == slots ? _self._slots : slots // ignore: cast_nullable_to_non_nullable
as List<DateTime>?,slotsLoading: null == slotsLoading ? _self.slotsLoading : slotsLoading // ignore: cast_nullable_to_non_nullable
as bool,slotsFailure: freezed == slotsFailure ? _self.slotsFailure : slotsFailure // ignore: cast_nullable_to_non_nullable
as AppFailure?,slot: freezed == slot ? _self.slot : slot // ignore: cast_nullable_to_non_nullable
as DateTime?,fitInTime: freezed == fitInTime ? _self.fitInTime : fitInTime // ignore: cast_nullable_to_non_nullable
as FitInTime?,submitting: null == submitting ? _self.submitting : submitting // ignore: cast_nullable_to_non_nullable
as bool,refusal: freezed == refusal ? _self.refusal : refusal // ignore: cast_nullable_to_non_nullable
as AppFailure?,confirmation: freezed == confirmation ? _self.confirmation : confirmation // ignore: cast_nullable_to_non_nullable
as BookingNeedsConfirmation?,conflict: null == conflict ? _self._conflict : conflict // ignore: cast_nullable_to_non_nullable
as List<AgendaConflictItem>,
  ));
}


}

/// @nodoc
mixin _$SalonRescheduleState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SalonRescheduleState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SalonRescheduleState()';
}


}

/// @nodoc
class $SalonRescheduleStateCopyWith<$Res>  {
$SalonRescheduleStateCopyWith(SalonRescheduleState _, $Res Function(SalonRescheduleState) __);
}


/// Adds pattern-matching-related methods to [SalonRescheduleState].
extension SalonRescheduleStatePatterns on SalonRescheduleState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( RescheduleLoading value)?  loading,TResult Function( RescheduleFailureState value)?  failure,TResult Function( RescheduleUnavailable value)?  unavailable,TResult Function( RescheduleReady value)?  ready,TResult Function( RescheduleDone value)?  done,required TResult orElse(),}){
final _that = this;
switch (_that) {
case RescheduleLoading() when loading != null:
return loading(_that);case RescheduleFailureState() when failure != null:
return failure(_that);case RescheduleUnavailable() when unavailable != null:
return unavailable(_that);case RescheduleReady() when ready != null:
return ready(_that);case RescheduleDone() when done != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( RescheduleLoading value)  loading,required TResult Function( RescheduleFailureState value)  failure,required TResult Function( RescheduleUnavailable value)  unavailable,required TResult Function( RescheduleReady value)  ready,required TResult Function( RescheduleDone value)  done,}){
final _that = this;
switch (_that) {
case RescheduleLoading():
return loading(_that);case RescheduleFailureState():
return failure(_that);case RescheduleUnavailable():
return unavailable(_that);case RescheduleReady():
return ready(_that);case RescheduleDone():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( RescheduleLoading value)?  loading,TResult? Function( RescheduleFailureState value)?  failure,TResult? Function( RescheduleUnavailable value)?  unavailable,TResult? Function( RescheduleReady value)?  ready,TResult? Function( RescheduleDone value)?  done,}){
final _that = this;
switch (_that) {
case RescheduleLoading() when loading != null:
return loading(_that);case RescheduleFailureState() when failure != null:
return failure(_that);case RescheduleUnavailable() when unavailable != null:
return unavailable(_that);case RescheduleReady() when ready != null:
return ready(_that);case RescheduleDone() when done != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  loading,TResult Function( AppFailure failure)?  failure,TResult Function( RescheduleBlock block)?  unavailable,TResult Function( RescheduleFlow flow)?  ready,TResult Function( SalonAppointment appointment)?  done,required TResult orElse(),}) {final _that = this;
switch (_that) {
case RescheduleLoading() when loading != null:
return loading();case RescheduleFailureState() when failure != null:
return failure(_that.failure);case RescheduleUnavailable() when unavailable != null:
return unavailable(_that.block);case RescheduleReady() when ready != null:
return ready(_that.flow);case RescheduleDone() when done != null:
return done(_that.appointment);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  loading,required TResult Function( AppFailure failure)  failure,required TResult Function( RescheduleBlock block)  unavailable,required TResult Function( RescheduleFlow flow)  ready,required TResult Function( SalonAppointment appointment)  done,}) {final _that = this;
switch (_that) {
case RescheduleLoading():
return loading();case RescheduleFailureState():
return failure(_that.failure);case RescheduleUnavailable():
return unavailable(_that.block);case RescheduleReady():
return ready(_that.flow);case RescheduleDone():
return done(_that.appointment);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  loading,TResult? Function( AppFailure failure)?  failure,TResult? Function( RescheduleBlock block)?  unavailable,TResult? Function( RescheduleFlow flow)?  ready,TResult? Function( SalonAppointment appointment)?  done,}) {final _that = this;
switch (_that) {
case RescheduleLoading() when loading != null:
return loading();case RescheduleFailureState() when failure != null:
return failure(_that.failure);case RescheduleUnavailable() when unavailable != null:
return unavailable(_that.block);case RescheduleReady() when ready != null:
return ready(_that.flow);case RescheduleDone() when done != null:
return done(_that.appointment);case _:
  return null;

}
}

}

/// @nodoc


class RescheduleLoading implements SalonRescheduleState {
  const RescheduleLoading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RescheduleLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SalonRescheduleState.loading()';
}


}




/// @nodoc


class RescheduleFailureState implements SalonRescheduleState {
  const RescheduleFailureState(this.failure);
  

 final  AppFailure failure;

/// Create a copy of SalonRescheduleState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RescheduleFailureStateCopyWith<RescheduleFailureState> get copyWith => _$RescheduleFailureStateCopyWithImpl<RescheduleFailureState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RescheduleFailureState&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failure);
}

@override
String toString() {
    return 'SalonRescheduleState.failure(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $RescheduleFailureStateCopyWith<$Res> implements $SalonRescheduleStateCopyWith<$Res> {
  factory $RescheduleFailureStateCopyWith(RescheduleFailureState value, $Res Function(RescheduleFailureState) _then) = _$RescheduleFailureStateCopyWithImpl;
@useResult
$Res call({
 AppFailure failure
});




}
/// @nodoc
class _$RescheduleFailureStateCopyWithImpl<$Res>
    implements $RescheduleFailureStateCopyWith<$Res> {
  _$RescheduleFailureStateCopyWithImpl(this._self, this._then);

  final RescheduleFailureState _self;
  final $Res Function(RescheduleFailureState) _then;

/// Create a copy of SalonRescheduleState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(RescheduleFailureState(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure,
  ));
}


}

/// @nodoc


class RescheduleUnavailable implements SalonRescheduleState {
  const RescheduleUnavailable(this.block);
  

 final  RescheduleBlock block;

/// Create a copy of SalonRescheduleState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RescheduleUnavailableCopyWith<RescheduleUnavailable> get copyWith => _$RescheduleUnavailableCopyWithImpl<RescheduleUnavailable>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RescheduleUnavailable&&(identical(other.block, block) || other.block == block));
}


@override
int get hashCode {
    return Object.hash(runtimeType,block);
}

@override
String toString() {
    return 'SalonRescheduleState.unavailable(block: $block)';
}


}

/// @nodoc
abstract mixin class $RescheduleUnavailableCopyWith<$Res> implements $SalonRescheduleStateCopyWith<$Res> {
  factory $RescheduleUnavailableCopyWith(RescheduleUnavailable value, $Res Function(RescheduleUnavailable) _then) = _$RescheduleUnavailableCopyWithImpl;
@useResult
$Res call({
 RescheduleBlock block
});




}
/// @nodoc
class _$RescheduleUnavailableCopyWithImpl<$Res>
    implements $RescheduleUnavailableCopyWith<$Res> {
  _$RescheduleUnavailableCopyWithImpl(this._self, this._then);

  final RescheduleUnavailable _self;
  final $Res Function(RescheduleUnavailable) _then;

/// Create a copy of SalonRescheduleState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? block = null,}) {
  return _then(RescheduleUnavailable(
null == block ? _self.block : block // ignore: cast_nullable_to_non_nullable
as RescheduleBlock,
  ));
}


}

/// @nodoc


class RescheduleReady implements SalonRescheduleState {
  const RescheduleReady(this.flow);
  

 final  RescheduleFlow flow;

/// Create a copy of SalonRescheduleState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RescheduleReadyCopyWith<RescheduleReady> get copyWith => _$RescheduleReadyCopyWithImpl<RescheduleReady>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RescheduleReady&&(identical(other.flow, flow) || other.flow == flow));
}


@override
int get hashCode {
    return Object.hash(runtimeType,flow);
}

@override
String toString() {
    return 'SalonRescheduleState.ready(flow: $flow)';
}


}

/// @nodoc
abstract mixin class $RescheduleReadyCopyWith<$Res> implements $SalonRescheduleStateCopyWith<$Res> {
  factory $RescheduleReadyCopyWith(RescheduleReady value, $Res Function(RescheduleReady) _then) = _$RescheduleReadyCopyWithImpl;
@useResult
$Res call({
 RescheduleFlow flow
});


$RescheduleFlowCopyWith<$Res> get flow;

}
/// @nodoc
class _$RescheduleReadyCopyWithImpl<$Res>
    implements $RescheduleReadyCopyWith<$Res> {
  _$RescheduleReadyCopyWithImpl(this._self, this._then);

  final RescheduleReady _self;
  final $Res Function(RescheduleReady) _then;

/// Create a copy of SalonRescheduleState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? flow = null,}) {
  return _then(RescheduleReady(
null == flow ? _self.flow : flow // ignore: cast_nullable_to_non_nullable
as RescheduleFlow,
  ));
}

/// Create a copy of SalonRescheduleState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RescheduleFlowCopyWith<$Res> get flow {
  
  return $RescheduleFlowCopyWith<$Res>(_self.flow, (value) {
    return _then(_self.copyWith(flow: value));
  });
}
}

/// @nodoc


class RescheduleDone implements SalonRescheduleState {
  const RescheduleDone(this.appointment);
  

 final  SalonAppointment appointment;

/// Create a copy of SalonRescheduleState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RescheduleDoneCopyWith<RescheduleDone> get copyWith => _$RescheduleDoneCopyWithImpl<RescheduleDone>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RescheduleDone&&(identical(other.appointment, appointment) || other.appointment == appointment));
}


@override
int get hashCode {
    return Object.hash(runtimeType,appointment);
}

@override
String toString() {
    return 'SalonRescheduleState.done(appointment: $appointment)';
}


}

/// @nodoc
abstract mixin class $RescheduleDoneCopyWith<$Res> implements $SalonRescheduleStateCopyWith<$Res> {
  factory $RescheduleDoneCopyWith(RescheduleDone value, $Res Function(RescheduleDone) _then) = _$RescheduleDoneCopyWithImpl;
@useResult
$Res call({
 SalonAppointment appointment
});




}
/// @nodoc
class _$RescheduleDoneCopyWithImpl<$Res>
    implements $RescheduleDoneCopyWith<$Res> {
  _$RescheduleDoneCopyWithImpl(this._self, this._then);

  final RescheduleDone _self;
  final $Res Function(RescheduleDone) _then;

/// Create a copy of SalonRescheduleState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? appointment = null,}) {
  return _then(RescheduleDone(
null == appointment ? _self.appointment : appointment // ignore: cast_nullable_to_non_nullable
as SalonAppointment,
  ));
}


}

// dart format on
