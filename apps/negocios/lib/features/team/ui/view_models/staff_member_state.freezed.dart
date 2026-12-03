// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'staff_member_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$StaffForm {

 SalonTeam get team; StaffDraft get draft; StaffDraft get initial; StaffMember? get member; Set<String> get serviceIds; Set<String> get initialServiceIds; SalonServices? get services; StaffWeek? get week; List<HourRange> get weekDraft; List<HourRange> get weekInitial;/// The work schedule could not be read; the rest of the form works.
 AppFailure? get weekFailure;
/// Create a copy of StaffForm
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StaffFormCopyWith<StaffForm> get copyWith => _$StaffFormCopyWithImpl<StaffForm>(this as StaffForm, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StaffForm;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StaffForm&&(identical(other.team, _this.team) || other.team == _this.team)&&(identical(other.draft, _this.draft) || other.draft == _this.draft)&&(identical(other.initial, _this.initial) || other.initial == _this.initial)&&(identical(other.member, _this.member) || other.member == _this.member)&&const DeepCollectionEquality().equals(other.serviceIds, _this.serviceIds)&&const DeepCollectionEquality().equals(other.initialServiceIds, _this.initialServiceIds)&&(identical(other.services, _this.services) || other.services == _this.services)&&(identical(other.week, _this.week) || other.week == _this.week)&&const DeepCollectionEquality().equals(other.weekDraft, _this.weekDraft)&&const DeepCollectionEquality().equals(other.weekInitial, _this.weekInitial)&&(identical(other.weekFailure, _this.weekFailure) || other.weekFailure == _this.weekFailure));
}


@override
int get hashCode {
  final _this = this as StaffForm;
  return Object.hash(runtimeType,_this.team,_this.draft,_this.initial,_this.member,const DeepCollectionEquality().hash(_this.serviceIds),const DeepCollectionEquality().hash(_this.initialServiceIds),_this.services,_this.week,const DeepCollectionEquality().hash(_this.weekDraft),const DeepCollectionEquality().hash(_this.weekInitial),_this.weekFailure);
}

@override
String toString() {
  final _this = this as StaffForm;
  return 'StaffForm(team: ${_this.team}, draft: ${_this.draft}, initial: ${_this.initial}, member: ${_this.member}, serviceIds: ${_this.serviceIds}, initialServiceIds: ${_this.initialServiceIds}, services: ${_this.services}, week: ${_this.week}, weekDraft: ${_this.weekDraft}, weekInitial: ${_this.weekInitial}, weekFailure: ${_this.weekFailure})';
}


}

/// @nodoc
abstract mixin class $StaffFormCopyWith<$Res>  {
  factory $StaffFormCopyWith(StaffForm value, $Res Function(StaffForm) _then) = _$StaffFormCopyWithImpl;
@useResult
$Res call({
 SalonTeam team, StaffDraft draft, StaffDraft initial, StaffMember? member, Set<String> serviceIds, Set<String> initialServiceIds, SalonServices? services, StaffWeek? week, List<HourRange> weekDraft, List<HourRange> weekInitial, AppFailure? weekFailure
});




}
/// @nodoc
class _$StaffFormCopyWithImpl<$Res>
    implements $StaffFormCopyWith<$Res> {
  _$StaffFormCopyWithImpl(this._self, this._then);

  final StaffForm _self;
  final $Res Function(StaffForm) _then;

/// Create a copy of StaffForm
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? team = null,Object? draft = null,Object? initial = null,Object? member = freezed,Object? serviceIds = null,Object? initialServiceIds = null,Object? services = freezed,Object? week = freezed,Object? weekDraft = null,Object? weekInitial = null,Object? weekFailure = freezed,}) {
  return _then(StaffForm(
team: null == team ? _self.team : team // ignore: cast_nullable_to_non_nullable
as SalonTeam,draft: null == draft ? _self.draft : draft // ignore: cast_nullable_to_non_nullable
as StaffDraft,initial: null == initial ? _self.initial : initial // ignore: cast_nullable_to_non_nullable
as StaffDraft,member: freezed == member ? _self.member : member // ignore: cast_nullable_to_non_nullable
as StaffMember?,serviceIds: null == serviceIds ? _self.serviceIds : serviceIds // ignore: cast_nullable_to_non_nullable
as Set<String>,initialServiceIds: null == initialServiceIds ? _self.initialServiceIds : initialServiceIds // ignore: cast_nullable_to_non_nullable
as Set<String>,services: freezed == services ? _self.services : services // ignore: cast_nullable_to_non_nullable
as SalonServices?,week: freezed == week ? _self.week : week // ignore: cast_nullable_to_non_nullable
as StaffWeek?,weekDraft: null == weekDraft ? _self.weekDraft : weekDraft // ignore: cast_nullable_to_non_nullable
as List<HourRange>,weekInitial: null == weekInitial ? _self.weekInitial : weekInitial // ignore: cast_nullable_to_non_nullable
as List<HourRange>,weekFailure: freezed == weekFailure ? _self.weekFailure : weekFailure // ignore: cast_nullable_to_non_nullable
as AppFailure?,
  ));
}

}


/// Adds pattern-matching-related methods to [StaffForm].
extension StaffFormPatterns on StaffForm {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StaffForm value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StaffForm() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StaffForm value)  $default,){
final _that = this;
switch (_that) {
case _StaffForm():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StaffForm value)?  $default,){
final _that = this;
switch (_that) {
case _StaffForm() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( SalonTeam team,  StaffDraft draft,  StaffDraft initial,  StaffMember? member,  Set<String> serviceIds,  Set<String> initialServiceIds,  SalonServices? services,  StaffWeek? week,  List<HourRange> weekDraft,  List<HourRange> weekInitial,  AppFailure? weekFailure)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StaffForm() when $default != null:
return $default(_that.team,_that.draft,_that.initial,_that.member,_that.serviceIds,_that.initialServiceIds,_that.services,_that.week,_that.weekDraft,_that.weekInitial,_that.weekFailure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( SalonTeam team,  StaffDraft draft,  StaffDraft initial,  StaffMember? member,  Set<String> serviceIds,  Set<String> initialServiceIds,  SalonServices? services,  StaffWeek? week,  List<HourRange> weekDraft,  List<HourRange> weekInitial,  AppFailure? weekFailure)  $default,) {final _that = this;
switch (_that) {
case _StaffForm():
return $default(_that.team,_that.draft,_that.initial,_that.member,_that.serviceIds,_that.initialServiceIds,_that.services,_that.week,_that.weekDraft,_that.weekInitial,_that.weekFailure);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( SalonTeam team,  StaffDraft draft,  StaffDraft initial,  StaffMember? member,  Set<String> serviceIds,  Set<String> initialServiceIds,  SalonServices? services,  StaffWeek? week,  List<HourRange> weekDraft,  List<HourRange> weekInitial,  AppFailure? weekFailure)?  $default,) {final _that = this;
switch (_that) {
case _StaffForm() when $default != null:
return $default(_that.team,_that.draft,_that.initial,_that.member,_that.serviceIds,_that.initialServiceIds,_that.services,_that.week,_that.weekDraft,_that.weekInitial,_that.weekFailure);case _:
  return null;

}
}

}

/// @nodoc


class _StaffForm extends StaffForm {
  const _StaffForm({required this.team, required this.draft, required this.initial, this.member,  Set<String> serviceIds = const {},  Set<String> initialServiceIds = const {}, this.services, this.week,  List<HourRange> weekDraft = const [],  List<HourRange> weekInitial = const [], this.weekFailure}): _serviceIds = serviceIds,_initialServiceIds = initialServiceIds,_weekDraft = weekDraft,_weekInitial = weekInitial,super._();
  

@override final  SalonTeam team;
@override final  StaffDraft draft;
@override final  StaffDraft initial;
@override final  StaffMember? member;
 final  Set<String> _serviceIds;
@override@JsonKey() Set<String> get serviceIds {
  if (_serviceIds is EqualUnmodifiableSetView) return _serviceIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_serviceIds);
}

 final  Set<String> _initialServiceIds;
@override@JsonKey() Set<String> get initialServiceIds {
  if (_initialServiceIds is EqualUnmodifiableSetView) return _initialServiceIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_initialServiceIds);
}

@override final  SalonServices? services;
@override final  StaffWeek? week;
 final  List<HourRange> _weekDraft;
@override@JsonKey() List<HourRange> get weekDraft {
  if (_weekDraft is EqualUnmodifiableListView) return _weekDraft;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_weekDraft);
}

 final  List<HourRange> _weekInitial;
@override@JsonKey() List<HourRange> get weekInitial {
  if (_weekInitial is EqualUnmodifiableListView) return _weekInitial;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_weekInitial);
}

/// The work schedule could not be read; the rest of the form works.
@override final  AppFailure? weekFailure;

/// Create a copy of StaffForm
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StaffFormCopyWith<_StaffForm> get copyWith => __$StaffFormCopyWithImpl<_StaffForm>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StaffForm&&(identical(other.team, team) || other.team == team)&&(identical(other.draft, draft) || other.draft == draft)&&(identical(other.initial, initial) || other.initial == initial)&&(identical(other.member, member) || other.member == member)&&const DeepCollectionEquality().equals(other.serviceIds, _serviceIds)&&const DeepCollectionEquality().equals(other.initialServiceIds, _initialServiceIds)&&(identical(other.services, services) || other.services == services)&&(identical(other.week, week) || other.week == week)&&const DeepCollectionEquality().equals(other.weekDraft, _weekDraft)&&const DeepCollectionEquality().equals(other.weekInitial, _weekInitial)&&(identical(other.weekFailure, weekFailure) || other.weekFailure == weekFailure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,team,draft,initial,member,const DeepCollectionEquality().hash(_serviceIds),const DeepCollectionEquality().hash(_initialServiceIds),services,week,const DeepCollectionEquality().hash(_weekDraft),const DeepCollectionEquality().hash(_weekInitial),weekFailure);
}

@override
String toString() {
    return 'StaffForm(team: $team, draft: $draft, initial: $initial, member: $member, serviceIds: $serviceIds, initialServiceIds: $initialServiceIds, services: $services, week: $week, weekDraft: $weekDraft, weekInitial: $weekInitial, weekFailure: $weekFailure)';
}


}

/// @nodoc
abstract mixin class _$StaffFormCopyWith<$Res> implements $StaffFormCopyWith<$Res> {
  factory _$StaffFormCopyWith(_StaffForm value, $Res Function(_StaffForm) _then) = __$StaffFormCopyWithImpl;
@override @useResult
$Res call({
 SalonTeam team, StaffDraft draft, StaffDraft initial, StaffMember? member, Set<String> serviceIds, Set<String> initialServiceIds, SalonServices? services, StaffWeek? week, List<HourRange> weekDraft, List<HourRange> weekInitial, AppFailure? weekFailure
});




}
/// @nodoc
class __$StaffFormCopyWithImpl<$Res>
    implements _$StaffFormCopyWith<$Res> {
  __$StaffFormCopyWithImpl(this._self, this._then);

  final _StaffForm _self;
  final $Res Function(_StaffForm) _then;

/// Create a copy of StaffForm
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? team = null,Object? draft = null,Object? initial = null,Object? member = freezed,Object? serviceIds = null,Object? initialServiceIds = null,Object? services = freezed,Object? week = freezed,Object? weekDraft = null,Object? weekInitial = null,Object? weekFailure = freezed,}) {
  return _then(_StaffForm(
team: null == team ? _self.team : team // ignore: cast_nullable_to_non_nullable
as SalonTeam,draft: null == draft ? _self.draft : draft // ignore: cast_nullable_to_non_nullable
as StaffDraft,initial: null == initial ? _self.initial : initial // ignore: cast_nullable_to_non_nullable
as StaffDraft,member: freezed == member ? _self.member : member // ignore: cast_nullable_to_non_nullable
as StaffMember?,serviceIds: null == serviceIds ? _self._serviceIds : serviceIds // ignore: cast_nullable_to_non_nullable
as Set<String>,initialServiceIds: null == initialServiceIds ? _self._initialServiceIds : initialServiceIds // ignore: cast_nullable_to_non_nullable
as Set<String>,services: freezed == services ? _self.services : services // ignore: cast_nullable_to_non_nullable
as SalonServices?,week: freezed == week ? _self.week : week // ignore: cast_nullable_to_non_nullable
as StaffWeek?,weekDraft: null == weekDraft ? _self._weekDraft : weekDraft // ignore: cast_nullable_to_non_nullable
as List<HourRange>,weekInitial: null == weekInitial ? _self._weekInitial : weekInitial // ignore: cast_nullable_to_non_nullable
as List<HourRange>,weekFailure: freezed == weekFailure ? _self.weekFailure : weekFailure // ignore: cast_nullable_to_non_nullable
as AppFailure?,
  ));
}


}

/// @nodoc
mixin _$StaffMemberState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is StaffMemberState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'StaffMemberState()';
}


}

/// @nodoc
class $StaffMemberStateCopyWith<$Res>  {
$StaffMemberStateCopyWith(StaffMemberState _, $Res Function(StaffMemberState) __);
}


/// Adds pattern-matching-related methods to [StaffMemberState].
extension StaffMemberStatePatterns on StaffMemberState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( StaffMemberLoading value)?  loading,TResult Function( StaffMemberFailure value)?  failure,TResult Function( StaffMemberNotAllowed value)?  notAllowed,TResult Function( StaffMemberEditing value)?  editing,TResult Function( StaffMemberSaving value)?  saving,TResult Function( StaffMemberCreated value)?  created,required TResult orElse(),}){
final _that = this;
switch (_that) {
case StaffMemberLoading() when loading != null:
return loading(_that);case StaffMemberFailure() when failure != null:
return failure(_that);case StaffMemberNotAllowed() when notAllowed != null:
return notAllowed(_that);case StaffMemberEditing() when editing != null:
return editing(_that);case StaffMemberSaving() when saving != null:
return saving(_that);case StaffMemberCreated() when created != null:
return created(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( StaffMemberLoading value)  loading,required TResult Function( StaffMemberFailure value)  failure,required TResult Function( StaffMemberNotAllowed value)  notAllowed,required TResult Function( StaffMemberEditing value)  editing,required TResult Function( StaffMemberSaving value)  saving,required TResult Function( StaffMemberCreated value)  created,}){
final _that = this;
switch (_that) {
case StaffMemberLoading():
return loading(_that);case StaffMemberFailure():
return failure(_that);case StaffMemberNotAllowed():
return notAllowed(_that);case StaffMemberEditing():
return editing(_that);case StaffMemberSaving():
return saving(_that);case StaffMemberCreated():
return created(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( StaffMemberLoading value)?  loading,TResult? Function( StaffMemberFailure value)?  failure,TResult? Function( StaffMemberNotAllowed value)?  notAllowed,TResult? Function( StaffMemberEditing value)?  editing,TResult? Function( StaffMemberSaving value)?  saving,TResult? Function( StaffMemberCreated value)?  created,}){
final _that = this;
switch (_that) {
case StaffMemberLoading() when loading != null:
return loading(_that);case StaffMemberFailure() when failure != null:
return failure(_that);case StaffMemberNotAllowed() when notAllowed != null:
return notAllowed(_that);case StaffMemberEditing() when editing != null:
return editing(_that);case StaffMemberSaving() when saving != null:
return saving(_that);case StaffMemberCreated() when created != null:
return created(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  loading,TResult Function( AppFailure failure)?  failure,TResult Function()?  notAllowed,TResult Function( StaffForm form,  Map<StaffField, String> errors,  AppFailure? failure,  bool limit,  StaffNotice? notice)?  editing,TResult Function( StaffForm form)?  saving,TResult Function( String staffMemberId)?  created,required TResult orElse(),}) {final _that = this;
switch (_that) {
case StaffMemberLoading() when loading != null:
return loading();case StaffMemberFailure() when failure != null:
return failure(_that.failure);case StaffMemberNotAllowed() when notAllowed != null:
return notAllowed();case StaffMemberEditing() when editing != null:
return editing(_that.form,_that.errors,_that.failure,_that.limit,_that.notice);case StaffMemberSaving() when saving != null:
return saving(_that.form);case StaffMemberCreated() when created != null:
return created(_that.staffMemberId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  loading,required TResult Function( AppFailure failure)  failure,required TResult Function()  notAllowed,required TResult Function( StaffForm form,  Map<StaffField, String> errors,  AppFailure? failure,  bool limit,  StaffNotice? notice)  editing,required TResult Function( StaffForm form)  saving,required TResult Function( String staffMemberId)  created,}) {final _that = this;
switch (_that) {
case StaffMemberLoading():
return loading();case StaffMemberFailure():
return failure(_that.failure);case StaffMemberNotAllowed():
return notAllowed();case StaffMemberEditing():
return editing(_that.form,_that.errors,_that.failure,_that.limit,_that.notice);case StaffMemberSaving():
return saving(_that.form);case StaffMemberCreated():
return created(_that.staffMemberId);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  loading,TResult? Function( AppFailure failure)?  failure,TResult? Function()?  notAllowed,TResult? Function( StaffForm form,  Map<StaffField, String> errors,  AppFailure? failure,  bool limit,  StaffNotice? notice)?  editing,TResult? Function( StaffForm form)?  saving,TResult? Function( String staffMemberId)?  created,}) {final _that = this;
switch (_that) {
case StaffMemberLoading() when loading != null:
return loading();case StaffMemberFailure() when failure != null:
return failure(_that.failure);case StaffMemberNotAllowed() when notAllowed != null:
return notAllowed();case StaffMemberEditing() when editing != null:
return editing(_that.form,_that.errors,_that.failure,_that.limit,_that.notice);case StaffMemberSaving() when saving != null:
return saving(_that.form);case StaffMemberCreated() when created != null:
return created(_that.staffMemberId);case _:
  return null;

}
}

}

/// @nodoc


class StaffMemberLoading implements StaffMemberState {
  const StaffMemberLoading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is StaffMemberLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'StaffMemberState.loading()';
}


}




/// @nodoc


class StaffMemberFailure implements StaffMemberState {
  const StaffMemberFailure(this.failure);
  

 final  AppFailure failure;

/// Create a copy of StaffMemberState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StaffMemberFailureCopyWith<StaffMemberFailure> get copyWith => _$StaffMemberFailureCopyWithImpl<StaffMemberFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is StaffMemberFailure&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failure);
}

@override
String toString() {
    return 'StaffMemberState.failure(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $StaffMemberFailureCopyWith<$Res> implements $StaffMemberStateCopyWith<$Res> {
  factory $StaffMemberFailureCopyWith(StaffMemberFailure value, $Res Function(StaffMemberFailure) _then) = _$StaffMemberFailureCopyWithImpl;
@useResult
$Res call({
 AppFailure failure
});




}
/// @nodoc
class _$StaffMemberFailureCopyWithImpl<$Res>
    implements $StaffMemberFailureCopyWith<$Res> {
  _$StaffMemberFailureCopyWithImpl(this._self, this._then);

  final StaffMemberFailure _self;
  final $Res Function(StaffMemberFailure) _then;

/// Create a copy of StaffMemberState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(StaffMemberFailure(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure,
  ));
}


}

/// @nodoc


class StaffMemberNotAllowed implements StaffMemberState {
  const StaffMemberNotAllowed();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is StaffMemberNotAllowed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'StaffMemberState.notAllowed()';
}


}




/// @nodoc


class StaffMemberEditing implements StaffMemberState {
  const StaffMemberEditing(this.form, { Map<StaffField, String> errors = const {}, this.failure, this.limit = false, this.notice}): _errors = errors;
  

 final  StaffForm form;
 final  Map<StaffField, String> _errors;
@JsonKey() Map<StaffField, String> get errors {
  if (_errors is EqualUnmodifiableMapView) return _errors;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_errors);
}

 final  AppFailure? failure;
@JsonKey() final  bool limit;
 final  StaffNotice? notice;

/// Create a copy of StaffMemberState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StaffMemberEditingCopyWith<StaffMemberEditing> get copyWith => _$StaffMemberEditingCopyWithImpl<StaffMemberEditing>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is StaffMemberEditing&&(identical(other.form, form) || other.form == form)&&const DeepCollectionEquality().equals(other.errors, _errors)&&(identical(other.failure, failure) || other.failure == failure)&&(identical(other.limit, limit) || other.limit == limit)&&(identical(other.notice, notice) || other.notice == notice));
}


@override
int get hashCode {
    return Object.hash(runtimeType,form,const DeepCollectionEquality().hash(_errors),failure,limit,notice);
}

@override
String toString() {
    return 'StaffMemberState.editing(form: $form, errors: $errors, failure: $failure, limit: $limit, notice: $notice)';
}


}

/// @nodoc
abstract mixin class $StaffMemberEditingCopyWith<$Res> implements $StaffMemberStateCopyWith<$Res> {
  factory $StaffMemberEditingCopyWith(StaffMemberEditing value, $Res Function(StaffMemberEditing) _then) = _$StaffMemberEditingCopyWithImpl;
@useResult
$Res call({
 StaffForm form, Map<StaffField, String> errors, AppFailure? failure, bool limit, StaffNotice? notice
});


$StaffFormCopyWith<$Res> get form;

}
/// @nodoc
class _$StaffMemberEditingCopyWithImpl<$Res>
    implements $StaffMemberEditingCopyWith<$Res> {
  _$StaffMemberEditingCopyWithImpl(this._self, this._then);

  final StaffMemberEditing _self;
  final $Res Function(StaffMemberEditing) _then;

/// Create a copy of StaffMemberState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? form = null,Object? errors = null,Object? failure = freezed,Object? limit = null,Object? notice = freezed,}) {
  return _then(StaffMemberEditing(
null == form ? _self.form : form // ignore: cast_nullable_to_non_nullable
as StaffForm,errors: null == errors ? _self._errors : errors // ignore: cast_nullable_to_non_nullable
as Map<StaffField, String>,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure?,limit: null == limit ? _self.limit : limit // ignore: cast_nullable_to_non_nullable
as bool,notice: freezed == notice ? _self.notice : notice // ignore: cast_nullable_to_non_nullable
as StaffNotice?,
  ));
}

/// Create a copy of StaffMemberState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StaffFormCopyWith<$Res> get form {
  
  return $StaffFormCopyWith<$Res>(_self.form, (value) {
    return _then(_self.copyWith(form: value));
  });
}
}

/// @nodoc


class StaffMemberSaving implements StaffMemberState {
  const StaffMemberSaving(this.form);
  

 final  StaffForm form;

/// Create a copy of StaffMemberState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StaffMemberSavingCopyWith<StaffMemberSaving> get copyWith => _$StaffMemberSavingCopyWithImpl<StaffMemberSaving>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is StaffMemberSaving&&(identical(other.form, form) || other.form == form));
}


@override
int get hashCode {
    return Object.hash(runtimeType,form);
}

@override
String toString() {
    return 'StaffMemberState.saving(form: $form)';
}


}

/// @nodoc
abstract mixin class $StaffMemberSavingCopyWith<$Res> implements $StaffMemberStateCopyWith<$Res> {
  factory $StaffMemberSavingCopyWith(StaffMemberSaving value, $Res Function(StaffMemberSaving) _then) = _$StaffMemberSavingCopyWithImpl;
@useResult
$Res call({
 StaffForm form
});


$StaffFormCopyWith<$Res> get form;

}
/// @nodoc
class _$StaffMemberSavingCopyWithImpl<$Res>
    implements $StaffMemberSavingCopyWith<$Res> {
  _$StaffMemberSavingCopyWithImpl(this._self, this._then);

  final StaffMemberSaving _self;
  final $Res Function(StaffMemberSaving) _then;

/// Create a copy of StaffMemberState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? form = null,}) {
  return _then(StaffMemberSaving(
null == form ? _self.form : form // ignore: cast_nullable_to_non_nullable
as StaffForm,
  ));
}

/// Create a copy of StaffMemberState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StaffFormCopyWith<$Res> get form {
  
  return $StaffFormCopyWith<$Res>(_self.form, (value) {
    return _then(_self.copyWith(form: value));
  });
}
}

/// @nodoc


class StaffMemberCreated implements StaffMemberState {
  const StaffMemberCreated(this.staffMemberId);
  

 final  String staffMemberId;

/// Create a copy of StaffMemberState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StaffMemberCreatedCopyWith<StaffMemberCreated> get copyWith => _$StaffMemberCreatedCopyWithImpl<StaffMemberCreated>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is StaffMemberCreated&&(identical(other.staffMemberId, staffMemberId) || other.staffMemberId == staffMemberId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,staffMemberId);
}

@override
String toString() {
    return 'StaffMemberState.created(staffMemberId: $staffMemberId)';
}


}

/// @nodoc
abstract mixin class $StaffMemberCreatedCopyWith<$Res> implements $StaffMemberStateCopyWith<$Res> {
  factory $StaffMemberCreatedCopyWith(StaffMemberCreated value, $Res Function(StaffMemberCreated) _then) = _$StaffMemberCreatedCopyWithImpl;
@useResult
$Res call({
 String staffMemberId
});




}
/// @nodoc
class _$StaffMemberCreatedCopyWithImpl<$Res>
    implements $StaffMemberCreatedCopyWith<$Res> {
  _$StaffMemberCreatedCopyWithImpl(this._self, this._then);

  final StaffMemberCreated _self;
  final $Res Function(StaffMemberCreated) _then;

/// Create a copy of StaffMemberState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? staffMemberId = null,}) {
  return _then(StaffMemberCreated(
null == staffMemberId ? _self.staffMemberId : staffMemberId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
