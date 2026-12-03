// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'business_hours_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$HoursForm {

 SalonSchedule get schedule; HoursDraft get draft; HoursDraft get initial;
/// Create a copy of HoursForm
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HoursFormCopyWith<HoursForm> get copyWith => _$HoursFormCopyWithImpl<HoursForm>(this as HoursForm, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as HoursForm;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HoursForm&&(identical(other.schedule, _this.schedule) || other.schedule == _this.schedule)&&(identical(other.draft, _this.draft) || other.draft == _this.draft)&&(identical(other.initial, _this.initial) || other.initial == _this.initial));
}


@override
int get hashCode {
  final _this = this as HoursForm;
  return Object.hash(runtimeType,_this.schedule,_this.draft,_this.initial);
}

@override
String toString() {
  final _this = this as HoursForm;
  return 'HoursForm(schedule: ${_this.schedule}, draft: ${_this.draft}, initial: ${_this.initial})';
}


}

/// @nodoc
abstract mixin class $HoursFormCopyWith<$Res>  {
  factory $HoursFormCopyWith(HoursForm value, $Res Function(HoursForm) _then) = _$HoursFormCopyWithImpl;
@useResult
$Res call({
 SalonSchedule schedule, HoursDraft draft, HoursDraft initial
});




}
/// @nodoc
class _$HoursFormCopyWithImpl<$Res>
    implements $HoursFormCopyWith<$Res> {
  _$HoursFormCopyWithImpl(this._self, this._then);

  final HoursForm _self;
  final $Res Function(HoursForm) _then;

/// Create a copy of HoursForm
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? schedule = null,Object? draft = null,Object? initial = null,}) {
  return _then(HoursForm(
schedule: null == schedule ? _self.schedule : schedule // ignore: cast_nullable_to_non_nullable
as SalonSchedule,draft: null == draft ? _self.draft : draft // ignore: cast_nullable_to_non_nullable
as HoursDraft,initial: null == initial ? _self.initial : initial // ignore: cast_nullable_to_non_nullable
as HoursDraft,
  ));
}

}


/// Adds pattern-matching-related methods to [HoursForm].
extension HoursFormPatterns on HoursForm {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HoursForm value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HoursForm() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HoursForm value)  $default,){
final _that = this;
switch (_that) {
case _HoursForm():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HoursForm value)?  $default,){
final _that = this;
switch (_that) {
case _HoursForm() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( SalonSchedule schedule,  HoursDraft draft,  HoursDraft initial)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HoursForm() when $default != null:
return $default(_that.schedule,_that.draft,_that.initial);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( SalonSchedule schedule,  HoursDraft draft,  HoursDraft initial)  $default,) {final _that = this;
switch (_that) {
case _HoursForm():
return $default(_that.schedule,_that.draft,_that.initial);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( SalonSchedule schedule,  HoursDraft draft,  HoursDraft initial)?  $default,) {final _that = this;
switch (_that) {
case _HoursForm() when $default != null:
return $default(_that.schedule,_that.draft,_that.initial);case _:
  return null;

}
}

}

/// @nodoc


class _HoursForm extends HoursForm {
  const _HoursForm({required this.schedule, required this.draft, required this.initial}): super._();
  

@override final  SalonSchedule schedule;
@override final  HoursDraft draft;
@override final  HoursDraft initial;

/// Create a copy of HoursForm
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HoursFormCopyWith<_HoursForm> get copyWith => __$HoursFormCopyWithImpl<_HoursForm>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _HoursForm&&(identical(other.schedule, schedule) || other.schedule == schedule)&&(identical(other.draft, draft) || other.draft == draft)&&(identical(other.initial, initial) || other.initial == initial));
}


@override
int get hashCode {
    return Object.hash(runtimeType,schedule,draft,initial);
}

@override
String toString() {
    return 'HoursForm(schedule: $schedule, draft: $draft, initial: $initial)';
}


}

/// @nodoc
abstract mixin class _$HoursFormCopyWith<$Res> implements $HoursFormCopyWith<$Res> {
  factory _$HoursFormCopyWith(_HoursForm value, $Res Function(_HoursForm) _then) = __$HoursFormCopyWithImpl;
@override @useResult
$Res call({
 SalonSchedule schedule, HoursDraft draft, HoursDraft initial
});




}
/// @nodoc
class __$HoursFormCopyWithImpl<$Res>
    implements _$HoursFormCopyWith<$Res> {
  __$HoursFormCopyWithImpl(this._self, this._then);

  final _HoursForm _self;
  final $Res Function(_HoursForm) _then;

/// Create a copy of HoursForm
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? schedule = null,Object? draft = null,Object? initial = null,}) {
  return _then(_HoursForm(
schedule: null == schedule ? _self.schedule : schedule // ignore: cast_nullable_to_non_nullable
as SalonSchedule,draft: null == draft ? _self.draft : draft // ignore: cast_nullable_to_non_nullable
as HoursDraft,initial: null == initial ? _self.initial : initial // ignore: cast_nullable_to_non_nullable
as HoursDraft,
  ));
}


}

/// @nodoc
mixin _$BusinessHoursState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is BusinessHoursState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'BusinessHoursState()';
}


}

/// @nodoc
class $BusinessHoursStateCopyWith<$Res>  {
$BusinessHoursStateCopyWith(BusinessHoursState _, $Res Function(BusinessHoursState) __);
}


/// Adds pattern-matching-related methods to [BusinessHoursState].
extension BusinessHoursStatePatterns on BusinessHoursState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( BusinessHoursLoading value)?  loading,TResult Function( BusinessHoursFailure value)?  failure,TResult Function( BusinessHoursEditing value)?  editing,TResult Function( BusinessHoursSaving value)?  saving,required TResult orElse(),}){
final _that = this;
switch (_that) {
case BusinessHoursLoading() when loading != null:
return loading(_that);case BusinessHoursFailure() when failure != null:
return failure(_that);case BusinessHoursEditing() when editing != null:
return editing(_that);case BusinessHoursSaving() when saving != null:
return saving(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( BusinessHoursLoading value)  loading,required TResult Function( BusinessHoursFailure value)  failure,required TResult Function( BusinessHoursEditing value)  editing,required TResult Function( BusinessHoursSaving value)  saving,}){
final _that = this;
switch (_that) {
case BusinessHoursLoading():
return loading(_that);case BusinessHoursFailure():
return failure(_that);case BusinessHoursEditing():
return editing(_that);case BusinessHoursSaving():
return saving(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( BusinessHoursLoading value)?  loading,TResult? Function( BusinessHoursFailure value)?  failure,TResult? Function( BusinessHoursEditing value)?  editing,TResult? Function( BusinessHoursSaving value)?  saving,}){
final _that = this;
switch (_that) {
case BusinessHoursLoading() when loading != null:
return loading(_that);case BusinessHoursFailure() when failure != null:
return failure(_that);case BusinessHoursEditing() when editing != null:
return editing(_that);case BusinessHoursSaving() when saving != null:
return saving(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  loading,TResult Function( AppFailure failure)?  failure,TResult Function( HoursForm form,  List<RangeIssueAt> issues,  bool busy,  AppFailure? failure,  HoursNotice? notice,  List<TrimmedSchedule> trimmed)?  editing,TResult Function( HoursForm form)?  saving,required TResult orElse(),}) {final _that = this;
switch (_that) {
case BusinessHoursLoading() when loading != null:
return loading();case BusinessHoursFailure() when failure != null:
return failure(_that.failure);case BusinessHoursEditing() when editing != null:
return editing(_that.form,_that.issues,_that.busy,_that.failure,_that.notice,_that.trimmed);case BusinessHoursSaving() when saving != null:
return saving(_that.form);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  loading,required TResult Function( AppFailure failure)  failure,required TResult Function( HoursForm form,  List<RangeIssueAt> issues,  bool busy,  AppFailure? failure,  HoursNotice? notice,  List<TrimmedSchedule> trimmed)  editing,required TResult Function( HoursForm form)  saving,}) {final _that = this;
switch (_that) {
case BusinessHoursLoading():
return loading();case BusinessHoursFailure():
return failure(_that.failure);case BusinessHoursEditing():
return editing(_that.form,_that.issues,_that.busy,_that.failure,_that.notice,_that.trimmed);case BusinessHoursSaving():
return saving(_that.form);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  loading,TResult? Function( AppFailure failure)?  failure,TResult? Function( HoursForm form,  List<RangeIssueAt> issues,  bool busy,  AppFailure? failure,  HoursNotice? notice,  List<TrimmedSchedule> trimmed)?  editing,TResult? Function( HoursForm form)?  saving,}) {final _that = this;
switch (_that) {
case BusinessHoursLoading() when loading != null:
return loading();case BusinessHoursFailure() when failure != null:
return failure(_that.failure);case BusinessHoursEditing() when editing != null:
return editing(_that.form,_that.issues,_that.busy,_that.failure,_that.notice,_that.trimmed);case BusinessHoursSaving() when saving != null:
return saving(_that.form);case _:
  return null;

}
}

}

/// @nodoc


class BusinessHoursLoading implements BusinessHoursState {
  const BusinessHoursLoading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is BusinessHoursLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'BusinessHoursState.loading()';
}


}




/// @nodoc


class BusinessHoursFailure implements BusinessHoursState {
  const BusinessHoursFailure(this.failure);
  

 final  AppFailure failure;

/// Create a copy of BusinessHoursState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BusinessHoursFailureCopyWith<BusinessHoursFailure> get copyWith => _$BusinessHoursFailureCopyWithImpl<BusinessHoursFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is BusinessHoursFailure&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failure);
}

@override
String toString() {
    return 'BusinessHoursState.failure(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $BusinessHoursFailureCopyWith<$Res> implements $BusinessHoursStateCopyWith<$Res> {
  factory $BusinessHoursFailureCopyWith(BusinessHoursFailure value, $Res Function(BusinessHoursFailure) _then) = _$BusinessHoursFailureCopyWithImpl;
@useResult
$Res call({
 AppFailure failure
});




}
/// @nodoc
class _$BusinessHoursFailureCopyWithImpl<$Res>
    implements $BusinessHoursFailureCopyWith<$Res> {
  _$BusinessHoursFailureCopyWithImpl(this._self, this._then);

  final BusinessHoursFailure _self;
  final $Res Function(BusinessHoursFailure) _then;

/// Create a copy of BusinessHoursState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(BusinessHoursFailure(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure,
  ));
}


}

/// @nodoc


class BusinessHoursEditing implements BusinessHoursState {
  const BusinessHoursEditing(this.form, { List<RangeIssueAt> issues = const [], this.busy = false, this.failure, this.notice,  List<TrimmedSchedule> trimmed = const []}): _issues = issues,_trimmed = trimmed;
  

 final  HoursForm form;
 final  List<RangeIssueAt> _issues;
@JsonKey() List<RangeIssueAt> get issues {
  if (_issues is EqualUnmodifiableListView) return _issues;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_issues);
}

@JsonKey() final  bool busy;
 final  AppFailure? failure;
 final  HoursNotice? notice;
 final  List<TrimmedSchedule> _trimmed;
@JsonKey() List<TrimmedSchedule> get trimmed {
  if (_trimmed is EqualUnmodifiableListView) return _trimmed;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_trimmed);
}


/// Create a copy of BusinessHoursState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BusinessHoursEditingCopyWith<BusinessHoursEditing> get copyWith => _$BusinessHoursEditingCopyWithImpl<BusinessHoursEditing>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is BusinessHoursEditing&&(identical(other.form, form) || other.form == form)&&const DeepCollectionEquality().equals(other.issues, _issues)&&(identical(other.busy, busy) || other.busy == busy)&&(identical(other.failure, failure) || other.failure == failure)&&(identical(other.notice, notice) || other.notice == notice)&&const DeepCollectionEquality().equals(other.trimmed, _trimmed));
}


@override
int get hashCode {
    return Object.hash(runtimeType,form,const DeepCollectionEquality().hash(_issues),busy,failure,notice,const DeepCollectionEquality().hash(_trimmed));
}

@override
String toString() {
    return 'BusinessHoursState.editing(form: $form, issues: $issues, busy: $busy, failure: $failure, notice: $notice, trimmed: $trimmed)';
}


}

/// @nodoc
abstract mixin class $BusinessHoursEditingCopyWith<$Res> implements $BusinessHoursStateCopyWith<$Res> {
  factory $BusinessHoursEditingCopyWith(BusinessHoursEditing value, $Res Function(BusinessHoursEditing) _then) = _$BusinessHoursEditingCopyWithImpl;
@useResult
$Res call({
 HoursForm form, List<RangeIssueAt> issues, bool busy, AppFailure? failure, HoursNotice? notice, List<TrimmedSchedule> trimmed
});


$HoursFormCopyWith<$Res> get form;

}
/// @nodoc
class _$BusinessHoursEditingCopyWithImpl<$Res>
    implements $BusinessHoursEditingCopyWith<$Res> {
  _$BusinessHoursEditingCopyWithImpl(this._self, this._then);

  final BusinessHoursEditing _self;
  final $Res Function(BusinessHoursEditing) _then;

/// Create a copy of BusinessHoursState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? form = null,Object? issues = null,Object? busy = null,Object? failure = freezed,Object? notice = freezed,Object? trimmed = null,}) {
  return _then(BusinessHoursEditing(
null == form ? _self.form : form // ignore: cast_nullable_to_non_nullable
as HoursForm,issues: null == issues ? _self._issues : issues // ignore: cast_nullable_to_non_nullable
as List<RangeIssueAt>,busy: null == busy ? _self.busy : busy // ignore: cast_nullable_to_non_nullable
as bool,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure?,notice: freezed == notice ? _self.notice : notice // ignore: cast_nullable_to_non_nullable
as HoursNotice?,trimmed: null == trimmed ? _self._trimmed : trimmed // ignore: cast_nullable_to_non_nullable
as List<TrimmedSchedule>,
  ));
}

/// Create a copy of BusinessHoursState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$HoursFormCopyWith<$Res> get form {
  
  return $HoursFormCopyWith<$Res>(_self.form, (value) {
    return _then(_self.copyWith(form: value));
  });
}
}

/// @nodoc


class BusinessHoursSaving implements BusinessHoursState {
  const BusinessHoursSaving(this.form);
  

 final  HoursForm form;

/// Create a copy of BusinessHoursState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BusinessHoursSavingCopyWith<BusinessHoursSaving> get copyWith => _$BusinessHoursSavingCopyWithImpl<BusinessHoursSaving>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is BusinessHoursSaving&&(identical(other.form, form) || other.form == form));
}


@override
int get hashCode {
    return Object.hash(runtimeType,form);
}

@override
String toString() {
    return 'BusinessHoursState.saving(form: $form)';
}


}

/// @nodoc
abstract mixin class $BusinessHoursSavingCopyWith<$Res> implements $BusinessHoursStateCopyWith<$Res> {
  factory $BusinessHoursSavingCopyWith(BusinessHoursSaving value, $Res Function(BusinessHoursSaving) _then) = _$BusinessHoursSavingCopyWithImpl;
@useResult
$Res call({
 HoursForm form
});


$HoursFormCopyWith<$Res> get form;

}
/// @nodoc
class _$BusinessHoursSavingCopyWithImpl<$Res>
    implements $BusinessHoursSavingCopyWith<$Res> {
  _$BusinessHoursSavingCopyWithImpl(this._self, this._then);

  final BusinessHoursSaving _self;
  final $Res Function(BusinessHoursSaving) _then;

/// Create a copy of BusinessHoursState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? form = null,}) {
  return _then(BusinessHoursSaving(
null == form ? _self.form : form // ignore: cast_nullable_to_non_nullable
as HoursForm,
  ));
}

/// Create a copy of BusinessHoursState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$HoursFormCopyWith<$Res> get form {
  
  return $HoursFormCopyWith<$Res>(_self.form, (value) {
    return _then(_self.copyWith(form: value));
  });
}
}

// dart format on
