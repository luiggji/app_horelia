// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'appointments_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AppointmentsState {

 AppointmentsTab get tab;
/// Create a copy of AppointmentsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppointmentsStateCopyWith<AppointmentsState> get copyWith => _$AppointmentsStateCopyWithImpl<AppointmentsState>(this as AppointmentsState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AppointmentsState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AppointmentsState&&(identical(other.tab, _this.tab) || other.tab == _this.tab));
}


@override
int get hashCode {
  final _this = this as AppointmentsState;
  return Object.hash(runtimeType,_this.tab);
}

@override
String toString() {
  final _this = this as AppointmentsState;
  return 'AppointmentsState(tab: ${_this.tab})';
}


}

/// @nodoc
abstract mixin class $AppointmentsStateCopyWith<$Res>  {
  factory $AppointmentsStateCopyWith(AppointmentsState value, $Res Function(AppointmentsState) _then) = _$AppointmentsStateCopyWithImpl;
@useResult
$Res call({
 AppointmentsTab tab
});




}
/// @nodoc
class _$AppointmentsStateCopyWithImpl<$Res>
    implements $AppointmentsStateCopyWith<$Res> {
  _$AppointmentsStateCopyWithImpl(this._self, this._then);

  final AppointmentsState _self;
  final $Res Function(AppointmentsState) _then;

/// Create a copy of AppointmentsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? tab = null,}) {
  return _then(_self.copyWith(
tab: null == tab ? _self.tab : tab // ignore: cast_nullable_to_non_nullable
as AppointmentsTab,
  ));
}

}


/// Adds pattern-matching-related methods to [AppointmentsState].
extension AppointmentsStatePatterns on AppointmentsState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( AppointmentsInitial value)?  initial,TResult Function( AppointmentsLoading value)?  loading,TResult Function( AppointmentsSuccess value)?  success,TResult Function( AppointmentsEmpty value)?  empty,TResult Function( AppointmentsGuest value)?  guest,TResult Function( AppointmentsFailure value)?  failure,required TResult orElse(),}){
final _that = this;
switch (_that) {
case AppointmentsInitial() when initial != null:
return initial(_that);case AppointmentsLoading() when loading != null:
return loading(_that);case AppointmentsSuccess() when success != null:
return success(_that);case AppointmentsEmpty() when empty != null:
return empty(_that);case AppointmentsGuest() when guest != null:
return guest(_that);case AppointmentsFailure() when failure != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( AppointmentsInitial value)  initial,required TResult Function( AppointmentsLoading value)  loading,required TResult Function( AppointmentsSuccess value)  success,required TResult Function( AppointmentsEmpty value)  empty,required TResult Function( AppointmentsGuest value)  guest,required TResult Function( AppointmentsFailure value)  failure,}){
final _that = this;
switch (_that) {
case AppointmentsInitial():
return initial(_that);case AppointmentsLoading():
return loading(_that);case AppointmentsSuccess():
return success(_that);case AppointmentsEmpty():
return empty(_that);case AppointmentsGuest():
return guest(_that);case AppointmentsFailure():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( AppointmentsInitial value)?  initial,TResult? Function( AppointmentsLoading value)?  loading,TResult? Function( AppointmentsSuccess value)?  success,TResult? Function( AppointmentsEmpty value)?  empty,TResult? Function( AppointmentsGuest value)?  guest,TResult? Function( AppointmentsFailure value)?  failure,}){
final _that = this;
switch (_that) {
case AppointmentsInitial() when initial != null:
return initial(_that);case AppointmentsLoading() when loading != null:
return loading(_that);case AppointmentsSuccess() when success != null:
return success(_that);case AppointmentsEmpty() when empty != null:
return empty(_that);case AppointmentsGuest() when guest != null:
return guest(_that);case AppointmentsFailure() when failure != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( AppointmentsTab tab)?  initial,TResult Function( AppointmentsTab tab)?  loading,TResult Function( AppointmentsTab tab,  UpcomingAppointments upcoming,  List<Appointment> past,  String? confirmingId,  String? leavingId,  AppFailure? actionFailure)?  success,TResult Function( AppointmentsTab tab)?  empty,TResult Function( AppointmentsTab tab)?  guest,TResult Function( AppointmentsTab tab,  AppFailure failure)?  failure,required TResult orElse(),}) {final _that = this;
switch (_that) {
case AppointmentsInitial() when initial != null:
return initial(_that.tab);case AppointmentsLoading() when loading != null:
return loading(_that.tab);case AppointmentsSuccess() when success != null:
return success(_that.tab,_that.upcoming,_that.past,_that.confirmingId,_that.leavingId,_that.actionFailure);case AppointmentsEmpty() when empty != null:
return empty(_that.tab);case AppointmentsGuest() when guest != null:
return guest(_that.tab);case AppointmentsFailure() when failure != null:
return failure(_that.tab,_that.failure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( AppointmentsTab tab)  initial,required TResult Function( AppointmentsTab tab)  loading,required TResult Function( AppointmentsTab tab,  UpcomingAppointments upcoming,  List<Appointment> past,  String? confirmingId,  String? leavingId,  AppFailure? actionFailure)  success,required TResult Function( AppointmentsTab tab)  empty,required TResult Function( AppointmentsTab tab)  guest,required TResult Function( AppointmentsTab tab,  AppFailure failure)  failure,}) {final _that = this;
switch (_that) {
case AppointmentsInitial():
return initial(_that.tab);case AppointmentsLoading():
return loading(_that.tab);case AppointmentsSuccess():
return success(_that.tab,_that.upcoming,_that.past,_that.confirmingId,_that.leavingId,_that.actionFailure);case AppointmentsEmpty():
return empty(_that.tab);case AppointmentsGuest():
return guest(_that.tab);case AppointmentsFailure():
return failure(_that.tab,_that.failure);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( AppointmentsTab tab)?  initial,TResult? Function( AppointmentsTab tab)?  loading,TResult? Function( AppointmentsTab tab,  UpcomingAppointments upcoming,  List<Appointment> past,  String? confirmingId,  String? leavingId,  AppFailure? actionFailure)?  success,TResult? Function( AppointmentsTab tab)?  empty,TResult? Function( AppointmentsTab tab)?  guest,TResult? Function( AppointmentsTab tab,  AppFailure failure)?  failure,}) {final _that = this;
switch (_that) {
case AppointmentsInitial() when initial != null:
return initial(_that.tab);case AppointmentsLoading() when loading != null:
return loading(_that.tab);case AppointmentsSuccess() when success != null:
return success(_that.tab,_that.upcoming,_that.past,_that.confirmingId,_that.leavingId,_that.actionFailure);case AppointmentsEmpty() when empty != null:
return empty(_that.tab);case AppointmentsGuest() when guest != null:
return guest(_that.tab);case AppointmentsFailure() when failure != null:
return failure(_that.tab,_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class AppointmentsInitial implements AppointmentsState {
  const AppointmentsInitial({this.tab = AppointmentsTab.upcoming});
  

@override@JsonKey() final  AppointmentsTab tab;

/// Create a copy of AppointmentsState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppointmentsInitialCopyWith<AppointmentsInitial> get copyWith => _$AppointmentsInitialCopyWithImpl<AppointmentsInitial>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AppointmentsInitial&&(identical(other.tab, tab) || other.tab == tab));
}


@override
int get hashCode {
    return Object.hash(runtimeType,tab);
}

@override
String toString() {
    return 'AppointmentsState.initial(tab: $tab)';
}


}

/// @nodoc
abstract mixin class $AppointmentsInitialCopyWith<$Res> implements $AppointmentsStateCopyWith<$Res> {
  factory $AppointmentsInitialCopyWith(AppointmentsInitial value, $Res Function(AppointmentsInitial) _then) = _$AppointmentsInitialCopyWithImpl;
@override @useResult
$Res call({
 AppointmentsTab tab
});




}
/// @nodoc
class _$AppointmentsInitialCopyWithImpl<$Res>
    implements $AppointmentsInitialCopyWith<$Res> {
  _$AppointmentsInitialCopyWithImpl(this._self, this._then);

  final AppointmentsInitial _self;
  final $Res Function(AppointmentsInitial) _then;

/// Create a copy of AppointmentsState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? tab = null,}) {
  return _then(AppointmentsInitial(
tab: null == tab ? _self.tab : tab // ignore: cast_nullable_to_non_nullable
as AppointmentsTab,
  ));
}


}

/// @nodoc


class AppointmentsLoading implements AppointmentsState {
  const AppointmentsLoading({required this.tab});
  

@override final  AppointmentsTab tab;

/// Create a copy of AppointmentsState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppointmentsLoadingCopyWith<AppointmentsLoading> get copyWith => _$AppointmentsLoadingCopyWithImpl<AppointmentsLoading>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AppointmentsLoading&&(identical(other.tab, tab) || other.tab == tab));
}


@override
int get hashCode {
    return Object.hash(runtimeType,tab);
}

@override
String toString() {
    return 'AppointmentsState.loading(tab: $tab)';
}


}

/// @nodoc
abstract mixin class $AppointmentsLoadingCopyWith<$Res> implements $AppointmentsStateCopyWith<$Res> {
  factory $AppointmentsLoadingCopyWith(AppointmentsLoading value, $Res Function(AppointmentsLoading) _then) = _$AppointmentsLoadingCopyWithImpl;
@override @useResult
$Res call({
 AppointmentsTab tab
});




}
/// @nodoc
class _$AppointmentsLoadingCopyWithImpl<$Res>
    implements $AppointmentsLoadingCopyWith<$Res> {
  _$AppointmentsLoadingCopyWithImpl(this._self, this._then);

  final AppointmentsLoading _self;
  final $Res Function(AppointmentsLoading) _then;

/// Create a copy of AppointmentsState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? tab = null,}) {
  return _then(AppointmentsLoading(
tab: null == tab ? _self.tab : tab // ignore: cast_nullable_to_non_nullable
as AppointmentsTab,
  ));
}


}

/// @nodoc


class AppointmentsSuccess implements AppointmentsState {
  const AppointmentsSuccess({required this.tab, this.upcoming = const UpcomingAppointments(),  List<Appointment> past = const <Appointment>[], this.confirmingId, this.leavingId, this.actionFailure}): _past = past;
  

@override final  AppointmentsTab tab;
@JsonKey() final  UpcomingAppointments upcoming;
 final  List<Appointment> _past;
@JsonKey() List<Appointment> get past {
  if (_past is EqualUnmodifiableListView) return _past;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_past);
}

/// The appointment whose presence is being confirmed.
 final  String? confirmingId;
/// The waitlist entry she is leaving; the list holds until it answers.
 final  String? leavingId;
/// Why the last action on the list did not work.
 final  AppFailure? actionFailure;

/// Create a copy of AppointmentsState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppointmentsSuccessCopyWith<AppointmentsSuccess> get copyWith => _$AppointmentsSuccessCopyWithImpl<AppointmentsSuccess>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AppointmentsSuccess&&(identical(other.tab, tab) || other.tab == tab)&&(identical(other.upcoming, upcoming) || other.upcoming == upcoming)&&const DeepCollectionEquality().equals(other.past, _past)&&(identical(other.confirmingId, confirmingId) || other.confirmingId == confirmingId)&&(identical(other.leavingId, leavingId) || other.leavingId == leavingId)&&(identical(other.actionFailure, actionFailure) || other.actionFailure == actionFailure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,tab,upcoming,const DeepCollectionEquality().hash(_past),confirmingId,leavingId,actionFailure);
}

@override
String toString() {
    return 'AppointmentsState.success(tab: $tab, upcoming: $upcoming, past: $past, confirmingId: $confirmingId, leavingId: $leavingId, actionFailure: $actionFailure)';
}


}

/// @nodoc
abstract mixin class $AppointmentsSuccessCopyWith<$Res> implements $AppointmentsStateCopyWith<$Res> {
  factory $AppointmentsSuccessCopyWith(AppointmentsSuccess value, $Res Function(AppointmentsSuccess) _then) = _$AppointmentsSuccessCopyWithImpl;
@override @useResult
$Res call({
 AppointmentsTab tab, UpcomingAppointments upcoming, List<Appointment> past, String? confirmingId, String? leavingId, AppFailure? actionFailure
});


$UpcomingAppointmentsCopyWith<$Res> get upcoming;

}
/// @nodoc
class _$AppointmentsSuccessCopyWithImpl<$Res>
    implements $AppointmentsSuccessCopyWith<$Res> {
  _$AppointmentsSuccessCopyWithImpl(this._self, this._then);

  final AppointmentsSuccess _self;
  final $Res Function(AppointmentsSuccess) _then;

/// Create a copy of AppointmentsState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? tab = null,Object? upcoming = null,Object? past = null,Object? confirmingId = freezed,Object? leavingId = freezed,Object? actionFailure = freezed,}) {
  return _then(AppointmentsSuccess(
tab: null == tab ? _self.tab : tab // ignore: cast_nullable_to_non_nullable
as AppointmentsTab,upcoming: null == upcoming ? _self.upcoming : upcoming // ignore: cast_nullable_to_non_nullable
as UpcomingAppointments,past: null == past ? _self._past : past // ignore: cast_nullable_to_non_nullable
as List<Appointment>,confirmingId: freezed == confirmingId ? _self.confirmingId : confirmingId // ignore: cast_nullable_to_non_nullable
as String?,leavingId: freezed == leavingId ? _self.leavingId : leavingId // ignore: cast_nullable_to_non_nullable
as String?,actionFailure: freezed == actionFailure ? _self.actionFailure : actionFailure // ignore: cast_nullable_to_non_nullable
as AppFailure?,
  ));
}

/// Create a copy of AppointmentsState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$UpcomingAppointmentsCopyWith<$Res> get upcoming {
  
  return $UpcomingAppointmentsCopyWith<$Res>(_self.upcoming, (value) {
    return _then(_self.copyWith(upcoming: value));
  });
}
}

/// @nodoc


class AppointmentsEmpty implements AppointmentsState {
  const AppointmentsEmpty({required this.tab});
  

@override final  AppointmentsTab tab;

/// Create a copy of AppointmentsState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppointmentsEmptyCopyWith<AppointmentsEmpty> get copyWith => _$AppointmentsEmptyCopyWithImpl<AppointmentsEmpty>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AppointmentsEmpty&&(identical(other.tab, tab) || other.tab == tab));
}


@override
int get hashCode {
    return Object.hash(runtimeType,tab);
}

@override
String toString() {
    return 'AppointmentsState.empty(tab: $tab)';
}


}

/// @nodoc
abstract mixin class $AppointmentsEmptyCopyWith<$Res> implements $AppointmentsStateCopyWith<$Res> {
  factory $AppointmentsEmptyCopyWith(AppointmentsEmpty value, $Res Function(AppointmentsEmpty) _then) = _$AppointmentsEmptyCopyWithImpl;
@override @useResult
$Res call({
 AppointmentsTab tab
});




}
/// @nodoc
class _$AppointmentsEmptyCopyWithImpl<$Res>
    implements $AppointmentsEmptyCopyWith<$Res> {
  _$AppointmentsEmptyCopyWithImpl(this._self, this._then);

  final AppointmentsEmpty _self;
  final $Res Function(AppointmentsEmpty) _then;

/// Create a copy of AppointmentsState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? tab = null,}) {
  return _then(AppointmentsEmpty(
tab: null == tab ? _self.tab : tab // ignore: cast_nullable_to_non_nullable
as AppointmentsTab,
  ));
}


}

/// @nodoc


class AppointmentsGuest implements AppointmentsState {
  const AppointmentsGuest({required this.tab});
  

@override final  AppointmentsTab tab;

/// Create a copy of AppointmentsState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppointmentsGuestCopyWith<AppointmentsGuest> get copyWith => _$AppointmentsGuestCopyWithImpl<AppointmentsGuest>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AppointmentsGuest&&(identical(other.tab, tab) || other.tab == tab));
}


@override
int get hashCode {
    return Object.hash(runtimeType,tab);
}

@override
String toString() {
    return 'AppointmentsState.guest(tab: $tab)';
}


}

/// @nodoc
abstract mixin class $AppointmentsGuestCopyWith<$Res> implements $AppointmentsStateCopyWith<$Res> {
  factory $AppointmentsGuestCopyWith(AppointmentsGuest value, $Res Function(AppointmentsGuest) _then) = _$AppointmentsGuestCopyWithImpl;
@override @useResult
$Res call({
 AppointmentsTab tab
});




}
/// @nodoc
class _$AppointmentsGuestCopyWithImpl<$Res>
    implements $AppointmentsGuestCopyWith<$Res> {
  _$AppointmentsGuestCopyWithImpl(this._self, this._then);

  final AppointmentsGuest _self;
  final $Res Function(AppointmentsGuest) _then;

/// Create a copy of AppointmentsState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? tab = null,}) {
  return _then(AppointmentsGuest(
tab: null == tab ? _self.tab : tab // ignore: cast_nullable_to_non_nullable
as AppointmentsTab,
  ));
}


}

/// @nodoc


class AppointmentsFailure implements AppointmentsState {
  const AppointmentsFailure({required this.tab, required this.failure});
  

@override final  AppointmentsTab tab;
 final  AppFailure failure;

/// Create a copy of AppointmentsState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppointmentsFailureCopyWith<AppointmentsFailure> get copyWith => _$AppointmentsFailureCopyWithImpl<AppointmentsFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AppointmentsFailure&&(identical(other.tab, tab) || other.tab == tab)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,tab,failure);
}

@override
String toString() {
    return 'AppointmentsState.failure(tab: $tab, failure: $failure)';
}


}

/// @nodoc
abstract mixin class $AppointmentsFailureCopyWith<$Res> implements $AppointmentsStateCopyWith<$Res> {
  factory $AppointmentsFailureCopyWith(AppointmentsFailure value, $Res Function(AppointmentsFailure) _then) = _$AppointmentsFailureCopyWithImpl;
@override @useResult
$Res call({
 AppointmentsTab tab, AppFailure failure
});




}
/// @nodoc
class _$AppointmentsFailureCopyWithImpl<$Res>
    implements $AppointmentsFailureCopyWith<$Res> {
  _$AppointmentsFailureCopyWithImpl(this._self, this._then);

  final AppointmentsFailure _self;
  final $Res Function(AppointmentsFailure) _then;

/// Create a copy of AppointmentsState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? tab = null,Object? failure = null,}) {
  return _then(AppointmentsFailure(
tab: null == tab ? _self.tab : tab // ignore: cast_nullable_to_non_nullable
as AppointmentsTab,failure: null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure,
  ));
}


}

// dart format on
