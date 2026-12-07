// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'salon_booking_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$BookingFlow {

 BookingCatalog get catalog; SalonDate get today; int get year; int get month; BookingStep get step; ClientContact? get client;/// The record was made in this "Marcar" ("Cliente nova").
 bool get newClient; List<BookingLine> get lines;/// The professional the link asked for, chosen for each new service.
 String? get presetStaffMemberId; BookingTimeMode get mode; MonthAvailability? get monthDays; bool get monthLoading; AppFailure? get monthFailure; SalonDate? get date; List<DateTime>? get slots; bool get slotsLoading; AppFailure? get slotsFailure; DateTime? get slot;/// The three nearest free starts after `slot_unavailable`.
 List<DateTime> get nearest; FitInTime? get fitInTime; String get staffNote;/// The id of the request being sent; a new one after any change.
 String? get requestId; bool get submitting; AppFailure? get refusal;/// "Marcar mesmo assim?" (`outside_hours`).
 BookingNeedsConfirmation? get confirmation;/// What is in the way of the fit-in (`agenda_conflict`).
 List<AgendaConflictItem> get conflict;
/// Create a copy of BookingFlow
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BookingFlowCopyWith<BookingFlow> get copyWith => _$BookingFlowCopyWithImpl<BookingFlow>(this as BookingFlow, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as BookingFlow;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BookingFlow&&(identical(other.catalog, _this.catalog) || other.catalog == _this.catalog)&&(identical(other.today, _this.today) || other.today == _this.today)&&(identical(other.year, _this.year) || other.year == _this.year)&&(identical(other.month, _this.month) || other.month == _this.month)&&(identical(other.step, _this.step) || other.step == _this.step)&&(identical(other.client, _this.client) || other.client == _this.client)&&(identical(other.newClient, _this.newClient) || other.newClient == _this.newClient)&&const DeepCollectionEquality().equals(other.lines, _this.lines)&&(identical(other.presetStaffMemberId, _this.presetStaffMemberId) || other.presetStaffMemberId == _this.presetStaffMemberId)&&(identical(other.mode, _this.mode) || other.mode == _this.mode)&&(identical(other.monthDays, _this.monthDays) || other.monthDays == _this.monthDays)&&(identical(other.monthLoading, _this.monthLoading) || other.monthLoading == _this.monthLoading)&&(identical(other.monthFailure, _this.monthFailure) || other.monthFailure == _this.monthFailure)&&(identical(other.date, _this.date) || other.date == _this.date)&&const DeepCollectionEquality().equals(other.slots, _this.slots)&&(identical(other.slotsLoading, _this.slotsLoading) || other.slotsLoading == _this.slotsLoading)&&(identical(other.slotsFailure, _this.slotsFailure) || other.slotsFailure == _this.slotsFailure)&&(identical(other.slot, _this.slot) || other.slot == _this.slot)&&const DeepCollectionEquality().equals(other.nearest, _this.nearest)&&(identical(other.fitInTime, _this.fitInTime) || other.fitInTime == _this.fitInTime)&&(identical(other.staffNote, _this.staffNote) || other.staffNote == _this.staffNote)&&(identical(other.requestId, _this.requestId) || other.requestId == _this.requestId)&&(identical(other.submitting, _this.submitting) || other.submitting == _this.submitting)&&(identical(other.refusal, _this.refusal) || other.refusal == _this.refusal)&&(identical(other.confirmation, _this.confirmation) || other.confirmation == _this.confirmation)&&const DeepCollectionEquality().equals(other.conflict, _this.conflict));
}


@override
int get hashCode {
  final _this = this as BookingFlow;
  return Object.hashAll([runtimeType,_this.catalog,_this.today,_this.year,_this.month,_this.step,_this.client,_this.newClient,const DeepCollectionEquality().hash(_this.lines),_this.presetStaffMemberId,_this.mode,_this.monthDays,_this.monthLoading,_this.monthFailure,_this.date,const DeepCollectionEquality().hash(_this.slots),_this.slotsLoading,_this.slotsFailure,_this.slot,const DeepCollectionEquality().hash(_this.nearest),_this.fitInTime,_this.staffNote,_this.requestId,_this.submitting,_this.refusal,_this.confirmation,const DeepCollectionEquality().hash(_this.conflict)]);
}

@override
String toString() {
  final _this = this as BookingFlow;
  return 'BookingFlow(catalog: ${_this.catalog}, today: ${_this.today}, year: ${_this.year}, month: ${_this.month}, step: ${_this.step}, client: ${_this.client}, newClient: ${_this.newClient}, lines: ${_this.lines}, presetStaffMemberId: ${_this.presetStaffMemberId}, mode: ${_this.mode}, monthDays: ${_this.monthDays}, monthLoading: ${_this.monthLoading}, monthFailure: ${_this.monthFailure}, date: ${_this.date}, slots: ${_this.slots}, slotsLoading: ${_this.slotsLoading}, slotsFailure: ${_this.slotsFailure}, slot: ${_this.slot}, nearest: ${_this.nearest}, fitInTime: ${_this.fitInTime}, staffNote: ${_this.staffNote}, requestId: ${_this.requestId}, submitting: ${_this.submitting}, refusal: ${_this.refusal}, confirmation: ${_this.confirmation}, conflict: ${_this.conflict})';
}


}

/// @nodoc
abstract mixin class $BookingFlowCopyWith<$Res>  {
  factory $BookingFlowCopyWith(BookingFlow value, $Res Function(BookingFlow) _then) = _$BookingFlowCopyWithImpl;
@useResult
$Res call({
 BookingCatalog catalog, SalonDate today, int year, int month, BookingStep step, ClientContact? client, bool newClient, List<BookingLine> lines, String? presetStaffMemberId, BookingTimeMode mode, MonthAvailability? monthDays, bool monthLoading, AppFailure? monthFailure, SalonDate? date, List<DateTime>? slots, bool slotsLoading, AppFailure? slotsFailure, DateTime? slot, List<DateTime> nearest, FitInTime? fitInTime, String staffNote, String? requestId, bool submitting, AppFailure? refusal, BookingNeedsConfirmation? confirmation, List<AgendaConflictItem> conflict
});




}
/// @nodoc
class _$BookingFlowCopyWithImpl<$Res>
    implements $BookingFlowCopyWith<$Res> {
  _$BookingFlowCopyWithImpl(this._self, this._then);

  final BookingFlow _self;
  final $Res Function(BookingFlow) _then;

/// Create a copy of BookingFlow
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? catalog = null,Object? today = null,Object? year = null,Object? month = null,Object? step = null,Object? client = freezed,Object? newClient = null,Object? lines = null,Object? presetStaffMemberId = freezed,Object? mode = null,Object? monthDays = freezed,Object? monthLoading = null,Object? monthFailure = freezed,Object? date = freezed,Object? slots = freezed,Object? slotsLoading = null,Object? slotsFailure = freezed,Object? slot = freezed,Object? nearest = null,Object? fitInTime = freezed,Object? staffNote = null,Object? requestId = freezed,Object? submitting = null,Object? refusal = freezed,Object? confirmation = freezed,Object? conflict = null,}) {
  return _then(BookingFlow(
catalog: null == catalog ? _self.catalog : catalog // ignore: cast_nullable_to_non_nullable
as BookingCatalog,today: null == today ? _self.today : today // ignore: cast_nullable_to_non_nullable
as SalonDate,year: null == year ? _self.year : year // ignore: cast_nullable_to_non_nullable
as int,month: null == month ? _self.month : month // ignore: cast_nullable_to_non_nullable
as int,step: null == step ? _self.step : step // ignore: cast_nullable_to_non_nullable
as BookingStep,client: freezed == client ? _self.client : client // ignore: cast_nullable_to_non_nullable
as ClientContact?,newClient: null == newClient ? _self.newClient : newClient // ignore: cast_nullable_to_non_nullable
as bool,lines: null == lines ? _self.lines : lines // ignore: cast_nullable_to_non_nullable
as List<BookingLine>,presetStaffMemberId: freezed == presetStaffMemberId ? _self.presetStaffMemberId : presetStaffMemberId // ignore: cast_nullable_to_non_nullable
as String?,mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as BookingTimeMode,monthDays: freezed == monthDays ? _self.monthDays : monthDays // ignore: cast_nullable_to_non_nullable
as MonthAvailability?,monthLoading: null == monthLoading ? _self.monthLoading : monthLoading // ignore: cast_nullable_to_non_nullable
as bool,monthFailure: freezed == monthFailure ? _self.monthFailure : monthFailure // ignore: cast_nullable_to_non_nullable
as AppFailure?,date: freezed == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as SalonDate?,slots: freezed == slots ? _self.slots : slots // ignore: cast_nullable_to_non_nullable
as List<DateTime>?,slotsLoading: null == slotsLoading ? _self.slotsLoading : slotsLoading // ignore: cast_nullable_to_non_nullable
as bool,slotsFailure: freezed == slotsFailure ? _self.slotsFailure : slotsFailure // ignore: cast_nullable_to_non_nullable
as AppFailure?,slot: freezed == slot ? _self.slot : slot // ignore: cast_nullable_to_non_nullable
as DateTime?,nearest: null == nearest ? _self.nearest : nearest // ignore: cast_nullable_to_non_nullable
as List<DateTime>,fitInTime: freezed == fitInTime ? _self.fitInTime : fitInTime // ignore: cast_nullable_to_non_nullable
as FitInTime?,staffNote: null == staffNote ? _self.staffNote : staffNote // ignore: cast_nullable_to_non_nullable
as String,requestId: freezed == requestId ? _self.requestId : requestId // ignore: cast_nullable_to_non_nullable
as String?,submitting: null == submitting ? _self.submitting : submitting // ignore: cast_nullable_to_non_nullable
as bool,refusal: freezed == refusal ? _self.refusal : refusal // ignore: cast_nullable_to_non_nullable
as AppFailure?,confirmation: freezed == confirmation ? _self.confirmation : confirmation // ignore: cast_nullable_to_non_nullable
as BookingNeedsConfirmation?,conflict: null == conflict ? _self.conflict : conflict // ignore: cast_nullable_to_non_nullable
as List<AgendaConflictItem>,
  ));
}

}


/// Adds pattern-matching-related methods to [BookingFlow].
extension BookingFlowPatterns on BookingFlow {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BookingFlow value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BookingFlow() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BookingFlow value)  $default,){
final _that = this;
switch (_that) {
case _BookingFlow():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BookingFlow value)?  $default,){
final _that = this;
switch (_that) {
case _BookingFlow() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( BookingCatalog catalog,  SalonDate today,  int year,  int month,  BookingStep step,  ClientContact? client,  bool newClient,  List<BookingLine> lines,  String? presetStaffMemberId,  BookingTimeMode mode,  MonthAvailability? monthDays,  bool monthLoading,  AppFailure? monthFailure,  SalonDate? date,  List<DateTime>? slots,  bool slotsLoading,  AppFailure? slotsFailure,  DateTime? slot,  List<DateTime> nearest,  FitInTime? fitInTime,  String staffNote,  String? requestId,  bool submitting,  AppFailure? refusal,  BookingNeedsConfirmation? confirmation,  List<AgendaConflictItem> conflict)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BookingFlow() when $default != null:
return $default(_that.catalog,_that.today,_that.year,_that.month,_that.step,_that.client,_that.newClient,_that.lines,_that.presetStaffMemberId,_that.mode,_that.monthDays,_that.monthLoading,_that.monthFailure,_that.date,_that.slots,_that.slotsLoading,_that.slotsFailure,_that.slot,_that.nearest,_that.fitInTime,_that.staffNote,_that.requestId,_that.submitting,_that.refusal,_that.confirmation,_that.conflict);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( BookingCatalog catalog,  SalonDate today,  int year,  int month,  BookingStep step,  ClientContact? client,  bool newClient,  List<BookingLine> lines,  String? presetStaffMemberId,  BookingTimeMode mode,  MonthAvailability? monthDays,  bool monthLoading,  AppFailure? monthFailure,  SalonDate? date,  List<DateTime>? slots,  bool slotsLoading,  AppFailure? slotsFailure,  DateTime? slot,  List<DateTime> nearest,  FitInTime? fitInTime,  String staffNote,  String? requestId,  bool submitting,  AppFailure? refusal,  BookingNeedsConfirmation? confirmation,  List<AgendaConflictItem> conflict)  $default,) {final _that = this;
switch (_that) {
case _BookingFlow():
return $default(_that.catalog,_that.today,_that.year,_that.month,_that.step,_that.client,_that.newClient,_that.lines,_that.presetStaffMemberId,_that.mode,_that.monthDays,_that.monthLoading,_that.monthFailure,_that.date,_that.slots,_that.slotsLoading,_that.slotsFailure,_that.slot,_that.nearest,_that.fitInTime,_that.staffNote,_that.requestId,_that.submitting,_that.refusal,_that.confirmation,_that.conflict);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( BookingCatalog catalog,  SalonDate today,  int year,  int month,  BookingStep step,  ClientContact? client,  bool newClient,  List<BookingLine> lines,  String? presetStaffMemberId,  BookingTimeMode mode,  MonthAvailability? monthDays,  bool monthLoading,  AppFailure? monthFailure,  SalonDate? date,  List<DateTime>? slots,  bool slotsLoading,  AppFailure? slotsFailure,  DateTime? slot,  List<DateTime> nearest,  FitInTime? fitInTime,  String staffNote,  String? requestId,  bool submitting,  AppFailure? refusal,  BookingNeedsConfirmation? confirmation,  List<AgendaConflictItem> conflict)?  $default,) {final _that = this;
switch (_that) {
case _BookingFlow() when $default != null:
return $default(_that.catalog,_that.today,_that.year,_that.month,_that.step,_that.client,_that.newClient,_that.lines,_that.presetStaffMemberId,_that.mode,_that.monthDays,_that.monthLoading,_that.monthFailure,_that.date,_that.slots,_that.slotsLoading,_that.slotsFailure,_that.slot,_that.nearest,_that.fitInTime,_that.staffNote,_that.requestId,_that.submitting,_that.refusal,_that.confirmation,_that.conflict);case _:
  return null;

}
}

}

/// @nodoc


class _BookingFlow extends BookingFlow {
  const _BookingFlow({required this.catalog, required this.today, required this.year, required this.month, this.step = BookingStep.client, this.client, this.newClient = false,  List<BookingLine> lines = const <BookingLine>[], this.presetStaffMemberId, this.mode = BookingTimeMode.free, this.monthDays, this.monthLoading = false, this.monthFailure, this.date,  List<DateTime>? slots, this.slotsLoading = false, this.slotsFailure, this.slot,  List<DateTime> nearest = const <DateTime>[], this.fitInTime, this.staffNote = '', this.requestId, this.submitting = false, this.refusal, this.confirmation,  List<AgendaConflictItem> conflict = const <AgendaConflictItem>[]}): _lines = lines,_slots = slots,_nearest = nearest,_conflict = conflict,super._();
  

@override final  BookingCatalog catalog;
@override final  SalonDate today;
@override final  int year;
@override final  int month;
@override@JsonKey() final  BookingStep step;
@override final  ClientContact? client;
/// The record was made in this "Marcar" ("Cliente nova").
@override@JsonKey() final  bool newClient;
 final  List<BookingLine> _lines;
@override@JsonKey() List<BookingLine> get lines {
  if (_lines is EqualUnmodifiableListView) return _lines;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_lines);
}

/// The professional the link asked for, chosen for each new service.
@override final  String? presetStaffMemberId;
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
/// The three nearest free starts after `slot_unavailable`.
 final  List<DateTime> _nearest;
/// The three nearest free starts after `slot_unavailable`.
@override@JsonKey() List<DateTime> get nearest {
  if (_nearest is EqualUnmodifiableListView) return _nearest;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_nearest);
}

@override final  FitInTime? fitInTime;
@override@JsonKey() final  String staffNote;
/// The id of the request being sent; a new one after any change.
@override final  String? requestId;
@override@JsonKey() final  bool submitting;
@override final  AppFailure? refusal;
/// "Marcar mesmo assim?" (`outside_hours`).
@override final  BookingNeedsConfirmation? confirmation;
/// What is in the way of the fit-in (`agenda_conflict`).
 final  List<AgendaConflictItem> _conflict;
/// What is in the way of the fit-in (`agenda_conflict`).
@override@JsonKey() List<AgendaConflictItem> get conflict {
  if (_conflict is EqualUnmodifiableListView) return _conflict;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_conflict);
}


/// Create a copy of BookingFlow
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BookingFlowCopyWith<_BookingFlow> get copyWith => __$BookingFlowCopyWithImpl<_BookingFlow>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BookingFlow&&(identical(other.catalog, catalog) || other.catalog == catalog)&&(identical(other.today, today) || other.today == today)&&(identical(other.year, year) || other.year == year)&&(identical(other.month, month) || other.month == month)&&(identical(other.step, step) || other.step == step)&&(identical(other.client, client) || other.client == client)&&(identical(other.newClient, newClient) || other.newClient == newClient)&&const DeepCollectionEquality().equals(other.lines, _lines)&&(identical(other.presetStaffMemberId, presetStaffMemberId) || other.presetStaffMemberId == presetStaffMemberId)&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.monthDays, monthDays) || other.monthDays == monthDays)&&(identical(other.monthLoading, monthLoading) || other.monthLoading == monthLoading)&&(identical(other.monthFailure, monthFailure) || other.monthFailure == monthFailure)&&(identical(other.date, date) || other.date == date)&&const DeepCollectionEquality().equals(other.slots, _slots)&&(identical(other.slotsLoading, slotsLoading) || other.slotsLoading == slotsLoading)&&(identical(other.slotsFailure, slotsFailure) || other.slotsFailure == slotsFailure)&&(identical(other.slot, slot) || other.slot == slot)&&const DeepCollectionEquality().equals(other.nearest, _nearest)&&(identical(other.fitInTime, fitInTime) || other.fitInTime == fitInTime)&&(identical(other.staffNote, staffNote) || other.staffNote == staffNote)&&(identical(other.requestId, requestId) || other.requestId == requestId)&&(identical(other.submitting, submitting) || other.submitting == submitting)&&(identical(other.refusal, refusal) || other.refusal == refusal)&&(identical(other.confirmation, confirmation) || other.confirmation == confirmation)&&const DeepCollectionEquality().equals(other.conflict, _conflict));
}


@override
int get hashCode {
    return Object.hashAll([runtimeType,catalog,today,year,month,step,client,newClient,const DeepCollectionEquality().hash(_lines),presetStaffMemberId,mode,monthDays,monthLoading,monthFailure,date,const DeepCollectionEquality().hash(_slots),slotsLoading,slotsFailure,slot,const DeepCollectionEquality().hash(_nearest),fitInTime,staffNote,requestId,submitting,refusal,confirmation,const DeepCollectionEquality().hash(_conflict)]);
}

@override
String toString() {
    return 'BookingFlow(catalog: $catalog, today: $today, year: $year, month: $month, step: $step, client: $client, newClient: $newClient, lines: $lines, presetStaffMemberId: $presetStaffMemberId, mode: $mode, monthDays: $monthDays, monthLoading: $monthLoading, monthFailure: $monthFailure, date: $date, slots: $slots, slotsLoading: $slotsLoading, slotsFailure: $slotsFailure, slot: $slot, nearest: $nearest, fitInTime: $fitInTime, staffNote: $staffNote, requestId: $requestId, submitting: $submitting, refusal: $refusal, confirmation: $confirmation, conflict: $conflict)';
}


}

/// @nodoc
abstract mixin class _$BookingFlowCopyWith<$Res> implements $BookingFlowCopyWith<$Res> {
  factory _$BookingFlowCopyWith(_BookingFlow value, $Res Function(_BookingFlow) _then) = __$BookingFlowCopyWithImpl;
@override @useResult
$Res call({
 BookingCatalog catalog, SalonDate today, int year, int month, BookingStep step, ClientContact? client, bool newClient, List<BookingLine> lines, String? presetStaffMemberId, BookingTimeMode mode, MonthAvailability? monthDays, bool monthLoading, AppFailure? monthFailure, SalonDate? date, List<DateTime>? slots, bool slotsLoading, AppFailure? slotsFailure, DateTime? slot, List<DateTime> nearest, FitInTime? fitInTime, String staffNote, String? requestId, bool submitting, AppFailure? refusal, BookingNeedsConfirmation? confirmation, List<AgendaConflictItem> conflict
});




}
/// @nodoc
class __$BookingFlowCopyWithImpl<$Res>
    implements _$BookingFlowCopyWith<$Res> {
  __$BookingFlowCopyWithImpl(this._self, this._then);

  final _BookingFlow _self;
  final $Res Function(_BookingFlow) _then;

/// Create a copy of BookingFlow
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? catalog = null,Object? today = null,Object? year = null,Object? month = null,Object? step = null,Object? client = freezed,Object? newClient = null,Object? lines = null,Object? presetStaffMemberId = freezed,Object? mode = null,Object? monthDays = freezed,Object? monthLoading = null,Object? monthFailure = freezed,Object? date = freezed,Object? slots = freezed,Object? slotsLoading = null,Object? slotsFailure = freezed,Object? slot = freezed,Object? nearest = null,Object? fitInTime = freezed,Object? staffNote = null,Object? requestId = freezed,Object? submitting = null,Object? refusal = freezed,Object? confirmation = freezed,Object? conflict = null,}) {
  return _then(_BookingFlow(
catalog: null == catalog ? _self.catalog : catalog // ignore: cast_nullable_to_non_nullable
as BookingCatalog,today: null == today ? _self.today : today // ignore: cast_nullable_to_non_nullable
as SalonDate,year: null == year ? _self.year : year // ignore: cast_nullable_to_non_nullable
as int,month: null == month ? _self.month : month // ignore: cast_nullable_to_non_nullable
as int,step: null == step ? _self.step : step // ignore: cast_nullable_to_non_nullable
as BookingStep,client: freezed == client ? _self.client : client // ignore: cast_nullable_to_non_nullable
as ClientContact?,newClient: null == newClient ? _self.newClient : newClient // ignore: cast_nullable_to_non_nullable
as bool,lines: null == lines ? _self._lines : lines // ignore: cast_nullable_to_non_nullable
as List<BookingLine>,presetStaffMemberId: freezed == presetStaffMemberId ? _self.presetStaffMemberId : presetStaffMemberId // ignore: cast_nullable_to_non_nullable
as String?,mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as BookingTimeMode,monthDays: freezed == monthDays ? _self.monthDays : monthDays // ignore: cast_nullable_to_non_nullable
as MonthAvailability?,monthLoading: null == monthLoading ? _self.monthLoading : monthLoading // ignore: cast_nullable_to_non_nullable
as bool,monthFailure: freezed == monthFailure ? _self.monthFailure : monthFailure // ignore: cast_nullable_to_non_nullable
as AppFailure?,date: freezed == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as SalonDate?,slots: freezed == slots ? _self._slots : slots // ignore: cast_nullable_to_non_nullable
as List<DateTime>?,slotsLoading: null == slotsLoading ? _self.slotsLoading : slotsLoading // ignore: cast_nullable_to_non_nullable
as bool,slotsFailure: freezed == slotsFailure ? _self.slotsFailure : slotsFailure // ignore: cast_nullable_to_non_nullable
as AppFailure?,slot: freezed == slot ? _self.slot : slot // ignore: cast_nullable_to_non_nullable
as DateTime?,nearest: null == nearest ? _self._nearest : nearest // ignore: cast_nullable_to_non_nullable
as List<DateTime>,fitInTime: freezed == fitInTime ? _self.fitInTime : fitInTime // ignore: cast_nullable_to_non_nullable
as FitInTime?,staffNote: null == staffNote ? _self.staffNote : staffNote // ignore: cast_nullable_to_non_nullable
as String,requestId: freezed == requestId ? _self.requestId : requestId // ignore: cast_nullable_to_non_nullable
as String?,submitting: null == submitting ? _self.submitting : submitting // ignore: cast_nullable_to_non_nullable
as bool,refusal: freezed == refusal ? _self.refusal : refusal // ignore: cast_nullable_to_non_nullable
as AppFailure?,confirmation: freezed == confirmation ? _self.confirmation : confirmation // ignore: cast_nullable_to_non_nullable
as BookingNeedsConfirmation?,conflict: null == conflict ? _self._conflict : conflict // ignore: cast_nullable_to_non_nullable
as List<AgendaConflictItem>,
  ));
}


}

/// @nodoc
mixin _$SalonBookingState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SalonBookingState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SalonBookingState()';
}


}

/// @nodoc
class $SalonBookingStateCopyWith<$Res>  {
$SalonBookingStateCopyWith(SalonBookingState _, $Res Function(SalonBookingState) __);
}


/// Adds pattern-matching-related methods to [SalonBookingState].
extension SalonBookingStatePatterns on SalonBookingState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( SalonBookingLoading value)?  loading,TResult Function( SalonBookingFailure value)?  failure,TResult Function( SalonBookingInvalid value)?  invalid,TResult Function( SalonBookingEmpty value)?  empty,TResult Function( SalonBookingReady value)?  ready,TResult Function( SalonBookingDone value)?  done,required TResult orElse(),}){
final _that = this;
switch (_that) {
case SalonBookingLoading() when loading != null:
return loading(_that);case SalonBookingFailure() when failure != null:
return failure(_that);case SalonBookingInvalid() when invalid != null:
return invalid(_that);case SalonBookingEmpty() when empty != null:
return empty(_that);case SalonBookingReady() when ready != null:
return ready(_that);case SalonBookingDone() when done != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( SalonBookingLoading value)  loading,required TResult Function( SalonBookingFailure value)  failure,required TResult Function( SalonBookingInvalid value)  invalid,required TResult Function( SalonBookingEmpty value)  empty,required TResult Function( SalonBookingReady value)  ready,required TResult Function( SalonBookingDone value)  done,}){
final _that = this;
switch (_that) {
case SalonBookingLoading():
return loading(_that);case SalonBookingFailure():
return failure(_that);case SalonBookingInvalid():
return invalid(_that);case SalonBookingEmpty():
return empty(_that);case SalonBookingReady():
return ready(_that);case SalonBookingDone():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( SalonBookingLoading value)?  loading,TResult? Function( SalonBookingFailure value)?  failure,TResult? Function( SalonBookingInvalid value)?  invalid,TResult? Function( SalonBookingEmpty value)?  empty,TResult? Function( SalonBookingReady value)?  ready,TResult? Function( SalonBookingDone value)?  done,}){
final _that = this;
switch (_that) {
case SalonBookingLoading() when loading != null:
return loading(_that);case SalonBookingFailure() when failure != null:
return failure(_that);case SalonBookingInvalid() when invalid != null:
return invalid(_that);case SalonBookingEmpty() when empty != null:
return empty(_that);case SalonBookingReady() when ready != null:
return ready(_that);case SalonBookingDone() when done != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  loading,TResult Function( AppFailure failure)?  failure,TResult Function( BookingInvalidReason reason)?  invalid,TResult Function()?  empty,TResult Function( BookingFlow flow)?  ready,TResult Function( SalonAppointment appointment)?  done,required TResult orElse(),}) {final _that = this;
switch (_that) {
case SalonBookingLoading() when loading != null:
return loading();case SalonBookingFailure() when failure != null:
return failure(_that.failure);case SalonBookingInvalid() when invalid != null:
return invalid(_that.reason);case SalonBookingEmpty() when empty != null:
return empty();case SalonBookingReady() when ready != null:
return ready(_that.flow);case SalonBookingDone() when done != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  loading,required TResult Function( AppFailure failure)  failure,required TResult Function( BookingInvalidReason reason)  invalid,required TResult Function()  empty,required TResult Function( BookingFlow flow)  ready,required TResult Function( SalonAppointment appointment)  done,}) {final _that = this;
switch (_that) {
case SalonBookingLoading():
return loading();case SalonBookingFailure():
return failure(_that.failure);case SalonBookingInvalid():
return invalid(_that.reason);case SalonBookingEmpty():
return empty();case SalonBookingReady():
return ready(_that.flow);case SalonBookingDone():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  loading,TResult? Function( AppFailure failure)?  failure,TResult? Function( BookingInvalidReason reason)?  invalid,TResult? Function()?  empty,TResult? Function( BookingFlow flow)?  ready,TResult? Function( SalonAppointment appointment)?  done,}) {final _that = this;
switch (_that) {
case SalonBookingLoading() when loading != null:
return loading();case SalonBookingFailure() when failure != null:
return failure(_that.failure);case SalonBookingInvalid() when invalid != null:
return invalid(_that.reason);case SalonBookingEmpty() when empty != null:
return empty();case SalonBookingReady() when ready != null:
return ready(_that.flow);case SalonBookingDone() when done != null:
return done(_that.appointment);case _:
  return null;

}
}

}

/// @nodoc


class SalonBookingLoading implements SalonBookingState {
  const SalonBookingLoading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SalonBookingLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SalonBookingState.loading()';
}


}




/// @nodoc


class SalonBookingFailure implements SalonBookingState {
  const SalonBookingFailure(this.failure);
  

 final  AppFailure failure;

/// Create a copy of SalonBookingState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SalonBookingFailureCopyWith<SalonBookingFailure> get copyWith => _$SalonBookingFailureCopyWithImpl<SalonBookingFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SalonBookingFailure&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failure);
}

@override
String toString() {
    return 'SalonBookingState.failure(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $SalonBookingFailureCopyWith<$Res> implements $SalonBookingStateCopyWith<$Res> {
  factory $SalonBookingFailureCopyWith(SalonBookingFailure value, $Res Function(SalonBookingFailure) _then) = _$SalonBookingFailureCopyWithImpl;
@useResult
$Res call({
 AppFailure failure
});




}
/// @nodoc
class _$SalonBookingFailureCopyWithImpl<$Res>
    implements $SalonBookingFailureCopyWith<$Res> {
  _$SalonBookingFailureCopyWithImpl(this._self, this._then);

  final SalonBookingFailure _self;
  final $Res Function(SalonBookingFailure) _then;

/// Create a copy of SalonBookingState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(SalonBookingFailure(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure,
  ));
}


}

/// @nodoc


class SalonBookingInvalid implements SalonBookingState {
  const SalonBookingInvalid(this.reason);
  

 final  BookingInvalidReason reason;

/// Create a copy of SalonBookingState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SalonBookingInvalidCopyWith<SalonBookingInvalid> get copyWith => _$SalonBookingInvalidCopyWithImpl<SalonBookingInvalid>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SalonBookingInvalid&&(identical(other.reason, reason) || other.reason == reason));
}


@override
int get hashCode {
    return Object.hash(runtimeType,reason);
}

@override
String toString() {
    return 'SalonBookingState.invalid(reason: $reason)';
}


}

/// @nodoc
abstract mixin class $SalonBookingInvalidCopyWith<$Res> implements $SalonBookingStateCopyWith<$Res> {
  factory $SalonBookingInvalidCopyWith(SalonBookingInvalid value, $Res Function(SalonBookingInvalid) _then) = _$SalonBookingInvalidCopyWithImpl;
@useResult
$Res call({
 BookingInvalidReason reason
});




}
/// @nodoc
class _$SalonBookingInvalidCopyWithImpl<$Res>
    implements $SalonBookingInvalidCopyWith<$Res> {
  _$SalonBookingInvalidCopyWithImpl(this._self, this._then);

  final SalonBookingInvalid _self;
  final $Res Function(SalonBookingInvalid) _then;

/// Create a copy of SalonBookingState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? reason = null,}) {
  return _then(SalonBookingInvalid(
null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as BookingInvalidReason,
  ));
}


}

/// @nodoc


class SalonBookingEmpty implements SalonBookingState {
  const SalonBookingEmpty();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SalonBookingEmpty);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SalonBookingState.empty()';
}


}




/// @nodoc


class SalonBookingReady implements SalonBookingState {
  const SalonBookingReady(this.flow);
  

 final  BookingFlow flow;

/// Create a copy of SalonBookingState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SalonBookingReadyCopyWith<SalonBookingReady> get copyWith => _$SalonBookingReadyCopyWithImpl<SalonBookingReady>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SalonBookingReady&&(identical(other.flow, flow) || other.flow == flow));
}


@override
int get hashCode {
    return Object.hash(runtimeType,flow);
}

@override
String toString() {
    return 'SalonBookingState.ready(flow: $flow)';
}


}

/// @nodoc
abstract mixin class $SalonBookingReadyCopyWith<$Res> implements $SalonBookingStateCopyWith<$Res> {
  factory $SalonBookingReadyCopyWith(SalonBookingReady value, $Res Function(SalonBookingReady) _then) = _$SalonBookingReadyCopyWithImpl;
@useResult
$Res call({
 BookingFlow flow
});


$BookingFlowCopyWith<$Res> get flow;

}
/// @nodoc
class _$SalonBookingReadyCopyWithImpl<$Res>
    implements $SalonBookingReadyCopyWith<$Res> {
  _$SalonBookingReadyCopyWithImpl(this._self, this._then);

  final SalonBookingReady _self;
  final $Res Function(SalonBookingReady) _then;

/// Create a copy of SalonBookingState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? flow = null,}) {
  return _then(SalonBookingReady(
null == flow ? _self.flow : flow // ignore: cast_nullable_to_non_nullable
as BookingFlow,
  ));
}

/// Create a copy of SalonBookingState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BookingFlowCopyWith<$Res> get flow {
  
  return $BookingFlowCopyWith<$Res>(_self.flow, (value) {
    return _then(_self.copyWith(flow: value));
  });
}
}

/// @nodoc


class SalonBookingDone implements SalonBookingState {
  const SalonBookingDone(this.appointment);
  

 final  SalonAppointment appointment;

/// Create a copy of SalonBookingState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SalonBookingDoneCopyWith<SalonBookingDone> get copyWith => _$SalonBookingDoneCopyWithImpl<SalonBookingDone>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SalonBookingDone&&(identical(other.appointment, appointment) || other.appointment == appointment));
}


@override
int get hashCode {
    return Object.hash(runtimeType,appointment);
}

@override
String toString() {
    return 'SalonBookingState.done(appointment: $appointment)';
}


}

/// @nodoc
abstract mixin class $SalonBookingDoneCopyWith<$Res> implements $SalonBookingStateCopyWith<$Res> {
  factory $SalonBookingDoneCopyWith(SalonBookingDone value, $Res Function(SalonBookingDone) _then) = _$SalonBookingDoneCopyWithImpl;
@useResult
$Res call({
 SalonAppointment appointment
});




}
/// @nodoc
class _$SalonBookingDoneCopyWithImpl<$Res>
    implements $SalonBookingDoneCopyWith<$Res> {
  _$SalonBookingDoneCopyWithImpl(this._self, this._then);

  final SalonBookingDone _self;
  final $Res Function(SalonBookingDone) _then;

/// Create a copy of SalonBookingState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? appointment = null,}) {
  return _then(SalonBookingDone(
null == appointment ? _self.appointment : appointment // ignore: cast_nullable_to_non_nullable
as SalonAppointment,
  ));
}


}

// dart format on
