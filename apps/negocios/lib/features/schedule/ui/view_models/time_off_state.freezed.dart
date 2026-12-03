// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'time_off_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$TimeOffForm {

 TimeOffDraft get draft; Set<TimeOffIssue> get issues; bool get saving;
/// Create a copy of TimeOffForm
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TimeOffFormCopyWith<TimeOffForm> get copyWith => _$TimeOffFormCopyWithImpl<TimeOffForm>(this as TimeOffForm, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as TimeOffForm;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TimeOffForm&&(identical(other.draft, _this.draft) || other.draft == _this.draft)&&const DeepCollectionEquality().equals(other.issues, _this.issues)&&(identical(other.saving, _this.saving) || other.saving == _this.saving));
}


@override
int get hashCode {
  final _this = this as TimeOffForm;
  return Object.hash(runtimeType,_this.draft,const DeepCollectionEquality().hash(_this.issues),_this.saving);
}

@override
String toString() {
  final _this = this as TimeOffForm;
  return 'TimeOffForm(draft: ${_this.draft}, issues: ${_this.issues}, saving: ${_this.saving})';
}


}

/// @nodoc
abstract mixin class $TimeOffFormCopyWith<$Res>  {
  factory $TimeOffFormCopyWith(TimeOffForm value, $Res Function(TimeOffForm) _then) = _$TimeOffFormCopyWithImpl;
@useResult
$Res call({
 TimeOffDraft draft, Set<TimeOffIssue> issues, bool saving
});




}
/// @nodoc
class _$TimeOffFormCopyWithImpl<$Res>
    implements $TimeOffFormCopyWith<$Res> {
  _$TimeOffFormCopyWithImpl(this._self, this._then);

  final TimeOffForm _self;
  final $Res Function(TimeOffForm) _then;

/// Create a copy of TimeOffForm
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? draft = null,Object? issues = null,Object? saving = null,}) {
  return _then(TimeOffForm(
draft: null == draft ? _self.draft : draft // ignore: cast_nullable_to_non_nullable
as TimeOffDraft,issues: null == issues ? _self.issues : issues // ignore: cast_nullable_to_non_nullable
as Set<TimeOffIssue>,saving: null == saving ? _self.saving : saving // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [TimeOffForm].
extension TimeOffFormPatterns on TimeOffForm {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TimeOffForm value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TimeOffForm() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TimeOffForm value)  $default,){
final _that = this;
switch (_that) {
case _TimeOffForm():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TimeOffForm value)?  $default,){
final _that = this;
switch (_that) {
case _TimeOffForm() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( TimeOffDraft draft,  Set<TimeOffIssue> issues,  bool saving)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TimeOffForm() when $default != null:
return $default(_that.draft,_that.issues,_that.saving);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( TimeOffDraft draft,  Set<TimeOffIssue> issues,  bool saving)  $default,) {final _that = this;
switch (_that) {
case _TimeOffForm():
return $default(_that.draft,_that.issues,_that.saving);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( TimeOffDraft draft,  Set<TimeOffIssue> issues,  bool saving)?  $default,) {final _that = this;
switch (_that) {
case _TimeOffForm() when $default != null:
return $default(_that.draft,_that.issues,_that.saving);case _:
  return null;

}
}

}

/// @nodoc


class _TimeOffForm implements TimeOffForm {
  const _TimeOffForm({required this.draft,  Set<TimeOffIssue> issues = const {}, this.saving = false}): _issues = issues;
  

@override final  TimeOffDraft draft;
 final  Set<TimeOffIssue> _issues;
@override@JsonKey() Set<TimeOffIssue> get issues {
  if (_issues is EqualUnmodifiableSetView) return _issues;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_issues);
}

@override@JsonKey() final  bool saving;

/// Create a copy of TimeOffForm
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TimeOffFormCopyWith<_TimeOffForm> get copyWith => __$TimeOffFormCopyWithImpl<_TimeOffForm>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TimeOffForm&&(identical(other.draft, draft) || other.draft == draft)&&const DeepCollectionEquality().equals(other.issues, _issues)&&(identical(other.saving, saving) || other.saving == saving));
}


@override
int get hashCode {
    return Object.hash(runtimeType,draft,const DeepCollectionEquality().hash(_issues),saving);
}

@override
String toString() {
    return 'TimeOffForm(draft: $draft, issues: $issues, saving: $saving)';
}


}

/// @nodoc
abstract mixin class _$TimeOffFormCopyWith<$Res> implements $TimeOffFormCopyWith<$Res> {
  factory _$TimeOffFormCopyWith(_TimeOffForm value, $Res Function(_TimeOffForm) _then) = __$TimeOffFormCopyWithImpl;
@override @useResult
$Res call({
 TimeOffDraft draft, Set<TimeOffIssue> issues, bool saving
});




}
/// @nodoc
class __$TimeOffFormCopyWithImpl<$Res>
    implements _$TimeOffFormCopyWith<$Res> {
  __$TimeOffFormCopyWithImpl(this._self, this._then);

  final _TimeOffForm _self;
  final $Res Function(_TimeOffForm) _then;

/// Create a copy of TimeOffForm
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? draft = null,Object? issues = null,Object? saving = null,}) {
  return _then(_TimeOffForm(
draft: null == draft ? _self.draft : draft // ignore: cast_nullable_to_non_nullable
as TimeOffDraft,issues: null == issues ? _self._issues : issues // ignore: cast_nullable_to_non_nullable
as Set<TimeOffIssue>,saving: null == saving ? _self.saving : saving // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
mixin _$TimeOffState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TimeOffState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'TimeOffState()';
}


}

/// @nodoc
class $TimeOffStateCopyWith<$Res>  {
$TimeOffStateCopyWith(TimeOffState _, $Res Function(TimeOffState) __);
}


/// Adds pattern-matching-related methods to [TimeOffState].
extension TimeOffStatePatterns on TimeOffState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( TimeOffLoading value)?  loading,TResult Function( TimeOffFailure value)?  failure,TResult Function( TimeOffSuccess value)?  success,required TResult orElse(),}){
final _that = this;
switch (_that) {
case TimeOffLoading() when loading != null:
return loading(_that);case TimeOffFailure() when failure != null:
return failure(_that);case TimeOffSuccess() when success != null:
return success(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( TimeOffLoading value)  loading,required TResult Function( TimeOffFailure value)  failure,required TResult Function( TimeOffSuccess value)  success,}){
final _that = this;
switch (_that) {
case TimeOffLoading():
return loading(_that);case TimeOffFailure():
return failure(_that);case TimeOffSuccess():
return success(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( TimeOffLoading value)?  loading,TResult? Function( TimeOffFailure value)?  failure,TResult? Function( TimeOffSuccess value)?  success,}){
final _that = this;
switch (_that) {
case TimeOffLoading() when loading != null:
return loading(_that);case TimeOffFailure() when failure != null:
return failure(_that);case TimeOffSuccess() when success != null:
return success(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  loading,TResult Function( AppFailure failure)?  failure,TResult Function( SalonSchedule schedule,  String? filter,  TimeOffForm? form,  String? busyId,  AppFailure? failure,  TimeOffNotice? notice)?  success,required TResult orElse(),}) {final _that = this;
switch (_that) {
case TimeOffLoading() when loading != null:
return loading();case TimeOffFailure() when failure != null:
return failure(_that.failure);case TimeOffSuccess() when success != null:
return success(_that.schedule,_that.filter,_that.form,_that.busyId,_that.failure,_that.notice);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  loading,required TResult Function( AppFailure failure)  failure,required TResult Function( SalonSchedule schedule,  String? filter,  TimeOffForm? form,  String? busyId,  AppFailure? failure,  TimeOffNotice? notice)  success,}) {final _that = this;
switch (_that) {
case TimeOffLoading():
return loading();case TimeOffFailure():
return failure(_that.failure);case TimeOffSuccess():
return success(_that.schedule,_that.filter,_that.form,_that.busyId,_that.failure,_that.notice);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  loading,TResult? Function( AppFailure failure)?  failure,TResult? Function( SalonSchedule schedule,  String? filter,  TimeOffForm? form,  String? busyId,  AppFailure? failure,  TimeOffNotice? notice)?  success,}) {final _that = this;
switch (_that) {
case TimeOffLoading() when loading != null:
return loading();case TimeOffFailure() when failure != null:
return failure(_that.failure);case TimeOffSuccess() when success != null:
return success(_that.schedule,_that.filter,_that.form,_that.busyId,_that.failure,_that.notice);case _:
  return null;

}
}

}

/// @nodoc


class TimeOffLoading implements TimeOffState {
  const TimeOffLoading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TimeOffLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'TimeOffState.loading()';
}


}




/// @nodoc


class TimeOffFailure implements TimeOffState {
  const TimeOffFailure(this.failure);
  

 final  AppFailure failure;

/// Create a copy of TimeOffState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TimeOffFailureCopyWith<TimeOffFailure> get copyWith => _$TimeOffFailureCopyWithImpl<TimeOffFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TimeOffFailure&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failure);
}

@override
String toString() {
    return 'TimeOffState.failure(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $TimeOffFailureCopyWith<$Res> implements $TimeOffStateCopyWith<$Res> {
  factory $TimeOffFailureCopyWith(TimeOffFailure value, $Res Function(TimeOffFailure) _then) = _$TimeOffFailureCopyWithImpl;
@useResult
$Res call({
 AppFailure failure
});




}
/// @nodoc
class _$TimeOffFailureCopyWithImpl<$Res>
    implements $TimeOffFailureCopyWith<$Res> {
  _$TimeOffFailureCopyWithImpl(this._self, this._then);

  final TimeOffFailure _self;
  final $Res Function(TimeOffFailure) _then;

/// Create a copy of TimeOffState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(TimeOffFailure(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure,
  ));
}


}

/// @nodoc


class TimeOffSuccess implements TimeOffState {
  const TimeOffSuccess(this.schedule, {this.filter, this.form, this.busyId, this.failure, this.notice});
  

 final  SalonSchedule schedule;
 final  String? filter;
 final  TimeOffForm? form;
 final  String? busyId;
 final  AppFailure? failure;
 final  TimeOffNotice? notice;

/// Create a copy of TimeOffState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TimeOffSuccessCopyWith<TimeOffSuccess> get copyWith => _$TimeOffSuccessCopyWithImpl<TimeOffSuccess>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TimeOffSuccess&&(identical(other.schedule, schedule) || other.schedule == schedule)&&(identical(other.filter, filter) || other.filter == filter)&&(identical(other.form, form) || other.form == form)&&(identical(other.busyId, busyId) || other.busyId == busyId)&&(identical(other.failure, failure) || other.failure == failure)&&(identical(other.notice, notice) || other.notice == notice));
}


@override
int get hashCode {
    return Object.hash(runtimeType,schedule,filter,form,busyId,failure,notice);
}

@override
String toString() {
    return 'TimeOffState.success(schedule: $schedule, filter: $filter, form: $form, busyId: $busyId, failure: $failure, notice: $notice)';
}


}

/// @nodoc
abstract mixin class $TimeOffSuccessCopyWith<$Res> implements $TimeOffStateCopyWith<$Res> {
  factory $TimeOffSuccessCopyWith(TimeOffSuccess value, $Res Function(TimeOffSuccess) _then) = _$TimeOffSuccessCopyWithImpl;
@useResult
$Res call({
 SalonSchedule schedule, String? filter, TimeOffForm? form, String? busyId, AppFailure? failure, TimeOffNotice? notice
});


$TimeOffFormCopyWith<$Res>? get form;

}
/// @nodoc
class _$TimeOffSuccessCopyWithImpl<$Res>
    implements $TimeOffSuccessCopyWith<$Res> {
  _$TimeOffSuccessCopyWithImpl(this._self, this._then);

  final TimeOffSuccess _self;
  final $Res Function(TimeOffSuccess) _then;

/// Create a copy of TimeOffState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? schedule = null,Object? filter = freezed,Object? form = freezed,Object? busyId = freezed,Object? failure = freezed,Object? notice = freezed,}) {
  return _then(TimeOffSuccess(
null == schedule ? _self.schedule : schedule // ignore: cast_nullable_to_non_nullable
as SalonSchedule,filter: freezed == filter ? _self.filter : filter // ignore: cast_nullable_to_non_nullable
as String?,form: freezed == form ? _self.form : form // ignore: cast_nullable_to_non_nullable
as TimeOffForm?,busyId: freezed == busyId ? _self.busyId : busyId // ignore: cast_nullable_to_non_nullable
as String?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure?,notice: freezed == notice ? _self.notice : notice // ignore: cast_nullable_to_non_nullable
as TimeOffNotice?,
  ));
}

/// Create a copy of TimeOffState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TimeOffFormCopyWith<$Res>? get form {
    if (_self.form == null) {
    return null;
  }

  return $TimeOffFormCopyWith<$Res>(_self.form!, (value) {
    return _then(_self.copyWith(form: value));
  });
}
}

// dart format on
