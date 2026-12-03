// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'booking_rules_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RulesForm {

 BookingRules get rules; Map<BookingRule, int?> get numbers; bool get noPreference;
/// Create a copy of RulesForm
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RulesFormCopyWith<RulesForm> get copyWith => _$RulesFormCopyWithImpl<RulesForm>(this as RulesForm, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RulesForm;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RulesForm&&(identical(other.rules, _this.rules) || other.rules == _this.rules)&&const DeepCollectionEquality().equals(other.numbers, _this.numbers)&&(identical(other.noPreference, _this.noPreference) || other.noPreference == _this.noPreference));
}


@override
int get hashCode {
  final _this = this as RulesForm;
  return Object.hash(runtimeType,_this.rules,const DeepCollectionEquality().hash(_this.numbers),_this.noPreference);
}

@override
String toString() {
  final _this = this as RulesForm;
  return 'RulesForm(rules: ${_this.rules}, numbers: ${_this.numbers}, noPreference: ${_this.noPreference})';
}


}

/// @nodoc
abstract mixin class $RulesFormCopyWith<$Res>  {
  factory $RulesFormCopyWith(RulesForm value, $Res Function(RulesForm) _then) = _$RulesFormCopyWithImpl;
@useResult
$Res call({
 BookingRules rules, Map<BookingRule, int?> numbers, bool noPreference
});




}
/// @nodoc
class _$RulesFormCopyWithImpl<$Res>
    implements $RulesFormCopyWith<$Res> {
  _$RulesFormCopyWithImpl(this._self, this._then);

  final RulesForm _self;
  final $Res Function(RulesForm) _then;

/// Create a copy of RulesForm
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? rules = null,Object? numbers = null,Object? noPreference = null,}) {
  return _then(RulesForm(
rules: null == rules ? _self.rules : rules // ignore: cast_nullable_to_non_nullable
as BookingRules,numbers: null == numbers ? _self.numbers : numbers // ignore: cast_nullable_to_non_nullable
as Map<BookingRule, int?>,noPreference: null == noPreference ? _self.noPreference : noPreference // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [RulesForm].
extension RulesFormPatterns on RulesForm {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RulesForm value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RulesForm() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RulesForm value)  $default,){
final _that = this;
switch (_that) {
case _RulesForm():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RulesForm value)?  $default,){
final _that = this;
switch (_that) {
case _RulesForm() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( BookingRules rules,  Map<BookingRule, int?> numbers,  bool noPreference)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RulesForm() when $default != null:
return $default(_that.rules,_that.numbers,_that.noPreference);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( BookingRules rules,  Map<BookingRule, int?> numbers,  bool noPreference)  $default,) {final _that = this;
switch (_that) {
case _RulesForm():
return $default(_that.rules,_that.numbers,_that.noPreference);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( BookingRules rules,  Map<BookingRule, int?> numbers,  bool noPreference)?  $default,) {final _that = this;
switch (_that) {
case _RulesForm() when $default != null:
return $default(_that.rules,_that.numbers,_that.noPreference);case _:
  return null;

}
}

}

/// @nodoc


class _RulesForm extends RulesForm {
  const _RulesForm({required this.rules, required  Map<BookingRule, int?> numbers, required this.noPreference}): _numbers = numbers,super._();
  

@override final  BookingRules rules;
 final  Map<BookingRule, int?> _numbers;
@override Map<BookingRule, int?> get numbers {
  if (_numbers is EqualUnmodifiableMapView) return _numbers;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_numbers);
}

@override final  bool noPreference;

/// Create a copy of RulesForm
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RulesFormCopyWith<_RulesForm> get copyWith => __$RulesFormCopyWithImpl<_RulesForm>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RulesForm&&(identical(other.rules, rules) || other.rules == rules)&&const DeepCollectionEquality().equals(other.numbers, _numbers)&&(identical(other.noPreference, noPreference) || other.noPreference == noPreference));
}


@override
int get hashCode {
    return Object.hash(runtimeType,rules,const DeepCollectionEquality().hash(_numbers),noPreference);
}

@override
String toString() {
    return 'RulesForm(rules: $rules, numbers: $numbers, noPreference: $noPreference)';
}


}

/// @nodoc
abstract mixin class _$RulesFormCopyWith<$Res> implements $RulesFormCopyWith<$Res> {
  factory _$RulesFormCopyWith(_RulesForm value, $Res Function(_RulesForm) _then) = __$RulesFormCopyWithImpl;
@override @useResult
$Res call({
 BookingRules rules, Map<BookingRule, int?> numbers, bool noPreference
});




}
/// @nodoc
class __$RulesFormCopyWithImpl<$Res>
    implements _$RulesFormCopyWith<$Res> {
  __$RulesFormCopyWithImpl(this._self, this._then);

  final _RulesForm _self;
  final $Res Function(_RulesForm) _then;

/// Create a copy of RulesForm
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? rules = null,Object? numbers = null,Object? noPreference = null,}) {
  return _then(_RulesForm(
rules: null == rules ? _self.rules : rules // ignore: cast_nullable_to_non_nullable
as BookingRules,numbers: null == numbers ? _self._numbers : numbers // ignore: cast_nullable_to_non_nullable
as Map<BookingRule, int?>,noPreference: null == noPreference ? _self.noPreference : noPreference // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
mixin _$BookingRulesState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is BookingRulesState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'BookingRulesState()';
}


}

/// @nodoc
class $BookingRulesStateCopyWith<$Res>  {
$BookingRulesStateCopyWith(BookingRulesState _, $Res Function(BookingRulesState) __);
}


/// Adds pattern-matching-related methods to [BookingRulesState].
extension BookingRulesStatePatterns on BookingRulesState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( BookingRulesLoading value)?  loading,TResult Function( BookingRulesFailure value)?  failure,TResult Function( BookingRulesEditing value)?  editing,TResult Function( BookingRulesConfirming value)?  confirming,TResult Function( BookingRulesSaving value)?  saving,required TResult orElse(),}){
final _that = this;
switch (_that) {
case BookingRulesLoading() when loading != null:
return loading(_that);case BookingRulesFailure() when failure != null:
return failure(_that);case BookingRulesEditing() when editing != null:
return editing(_that);case BookingRulesConfirming() when confirming != null:
return confirming(_that);case BookingRulesSaving() when saving != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( BookingRulesLoading value)  loading,required TResult Function( BookingRulesFailure value)  failure,required TResult Function( BookingRulesEditing value)  editing,required TResult Function( BookingRulesConfirming value)  confirming,required TResult Function( BookingRulesSaving value)  saving,}){
final _that = this;
switch (_that) {
case BookingRulesLoading():
return loading(_that);case BookingRulesFailure():
return failure(_that);case BookingRulesEditing():
return editing(_that);case BookingRulesConfirming():
return confirming(_that);case BookingRulesSaving():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( BookingRulesLoading value)?  loading,TResult? Function( BookingRulesFailure value)?  failure,TResult? Function( BookingRulesEditing value)?  editing,TResult? Function( BookingRulesConfirming value)?  confirming,TResult? Function( BookingRulesSaving value)?  saving,}){
final _that = this;
switch (_that) {
case BookingRulesLoading() when loading != null:
return loading(_that);case BookingRulesFailure() when failure != null:
return failure(_that);case BookingRulesEditing() when editing != null:
return editing(_that);case BookingRulesConfirming() when confirming != null:
return confirming(_that);case BookingRulesSaving() when saving != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  loading,TResult Function( AppFailure failure)?  failure,TResult Function( RulesForm form,  Set<BookingRule> errors,  AppFailure? failure,  bool saved)?  editing,TResult Function( RulesForm form)?  confirming,TResult Function( RulesForm form)?  saving,required TResult orElse(),}) {final _that = this;
switch (_that) {
case BookingRulesLoading() when loading != null:
return loading();case BookingRulesFailure() when failure != null:
return failure(_that.failure);case BookingRulesEditing() when editing != null:
return editing(_that.form,_that.errors,_that.failure,_that.saved);case BookingRulesConfirming() when confirming != null:
return confirming(_that.form);case BookingRulesSaving() when saving != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  loading,required TResult Function( AppFailure failure)  failure,required TResult Function( RulesForm form,  Set<BookingRule> errors,  AppFailure? failure,  bool saved)  editing,required TResult Function( RulesForm form)  confirming,required TResult Function( RulesForm form)  saving,}) {final _that = this;
switch (_that) {
case BookingRulesLoading():
return loading();case BookingRulesFailure():
return failure(_that.failure);case BookingRulesEditing():
return editing(_that.form,_that.errors,_that.failure,_that.saved);case BookingRulesConfirming():
return confirming(_that.form);case BookingRulesSaving():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  loading,TResult? Function( AppFailure failure)?  failure,TResult? Function( RulesForm form,  Set<BookingRule> errors,  AppFailure? failure,  bool saved)?  editing,TResult? Function( RulesForm form)?  confirming,TResult? Function( RulesForm form)?  saving,}) {final _that = this;
switch (_that) {
case BookingRulesLoading() when loading != null:
return loading();case BookingRulesFailure() when failure != null:
return failure(_that.failure);case BookingRulesEditing() when editing != null:
return editing(_that.form,_that.errors,_that.failure,_that.saved);case BookingRulesConfirming() when confirming != null:
return confirming(_that.form);case BookingRulesSaving() when saving != null:
return saving(_that.form);case _:
  return null;

}
}

}

/// @nodoc


class BookingRulesLoading implements BookingRulesState {
  const BookingRulesLoading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is BookingRulesLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'BookingRulesState.loading()';
}


}




/// @nodoc


class BookingRulesFailure implements BookingRulesState {
  const BookingRulesFailure(this.failure);
  

 final  AppFailure failure;

/// Create a copy of BookingRulesState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BookingRulesFailureCopyWith<BookingRulesFailure> get copyWith => _$BookingRulesFailureCopyWithImpl<BookingRulesFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is BookingRulesFailure&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failure);
}

@override
String toString() {
    return 'BookingRulesState.failure(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $BookingRulesFailureCopyWith<$Res> implements $BookingRulesStateCopyWith<$Res> {
  factory $BookingRulesFailureCopyWith(BookingRulesFailure value, $Res Function(BookingRulesFailure) _then) = _$BookingRulesFailureCopyWithImpl;
@useResult
$Res call({
 AppFailure failure
});




}
/// @nodoc
class _$BookingRulesFailureCopyWithImpl<$Res>
    implements $BookingRulesFailureCopyWith<$Res> {
  _$BookingRulesFailureCopyWithImpl(this._self, this._then);

  final BookingRulesFailure _self;
  final $Res Function(BookingRulesFailure) _then;

/// Create a copy of BookingRulesState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(BookingRulesFailure(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure,
  ));
}


}

/// @nodoc


class BookingRulesEditing implements BookingRulesState {
  const BookingRulesEditing(this.form, { Set<BookingRule> errors = const {}, this.failure, this.saved = false}): _errors = errors;
  

 final  RulesForm form;
 final  Set<BookingRule> _errors;
@JsonKey() Set<BookingRule> get errors {
  if (_errors is EqualUnmodifiableSetView) return _errors;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_errors);
}

 final  AppFailure? failure;
@JsonKey() final  bool saved;

/// Create a copy of BookingRulesState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BookingRulesEditingCopyWith<BookingRulesEditing> get copyWith => _$BookingRulesEditingCopyWithImpl<BookingRulesEditing>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is BookingRulesEditing&&(identical(other.form, form) || other.form == form)&&const DeepCollectionEquality().equals(other.errors, _errors)&&(identical(other.failure, failure) || other.failure == failure)&&(identical(other.saved, saved) || other.saved == saved));
}


@override
int get hashCode {
    return Object.hash(runtimeType,form,const DeepCollectionEquality().hash(_errors),failure,saved);
}

@override
String toString() {
    return 'BookingRulesState.editing(form: $form, errors: $errors, failure: $failure, saved: $saved)';
}


}

/// @nodoc
abstract mixin class $BookingRulesEditingCopyWith<$Res> implements $BookingRulesStateCopyWith<$Res> {
  factory $BookingRulesEditingCopyWith(BookingRulesEditing value, $Res Function(BookingRulesEditing) _then) = _$BookingRulesEditingCopyWithImpl;
@useResult
$Res call({
 RulesForm form, Set<BookingRule> errors, AppFailure? failure, bool saved
});


$RulesFormCopyWith<$Res> get form;

}
/// @nodoc
class _$BookingRulesEditingCopyWithImpl<$Res>
    implements $BookingRulesEditingCopyWith<$Res> {
  _$BookingRulesEditingCopyWithImpl(this._self, this._then);

  final BookingRulesEditing _self;
  final $Res Function(BookingRulesEditing) _then;

/// Create a copy of BookingRulesState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? form = null,Object? errors = null,Object? failure = freezed,Object? saved = null,}) {
  return _then(BookingRulesEditing(
null == form ? _self.form : form // ignore: cast_nullable_to_non_nullable
as RulesForm,errors: null == errors ? _self._errors : errors // ignore: cast_nullable_to_non_nullable
as Set<BookingRule>,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure?,saved: null == saved ? _self.saved : saved // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of BookingRulesState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RulesFormCopyWith<$Res> get form {
  
  return $RulesFormCopyWith<$Res>(_self.form, (value) {
    return _then(_self.copyWith(form: value));
  });
}
}

/// @nodoc


class BookingRulesConfirming implements BookingRulesState {
  const BookingRulesConfirming(this.form);
  

 final  RulesForm form;

/// Create a copy of BookingRulesState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BookingRulesConfirmingCopyWith<BookingRulesConfirming> get copyWith => _$BookingRulesConfirmingCopyWithImpl<BookingRulesConfirming>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is BookingRulesConfirming&&(identical(other.form, form) || other.form == form));
}


@override
int get hashCode {
    return Object.hash(runtimeType,form);
}

@override
String toString() {
    return 'BookingRulesState.confirming(form: $form)';
}


}

/// @nodoc
abstract mixin class $BookingRulesConfirmingCopyWith<$Res> implements $BookingRulesStateCopyWith<$Res> {
  factory $BookingRulesConfirmingCopyWith(BookingRulesConfirming value, $Res Function(BookingRulesConfirming) _then) = _$BookingRulesConfirmingCopyWithImpl;
@useResult
$Res call({
 RulesForm form
});


$RulesFormCopyWith<$Res> get form;

}
/// @nodoc
class _$BookingRulesConfirmingCopyWithImpl<$Res>
    implements $BookingRulesConfirmingCopyWith<$Res> {
  _$BookingRulesConfirmingCopyWithImpl(this._self, this._then);

  final BookingRulesConfirming _self;
  final $Res Function(BookingRulesConfirming) _then;

/// Create a copy of BookingRulesState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? form = null,}) {
  return _then(BookingRulesConfirming(
null == form ? _self.form : form // ignore: cast_nullable_to_non_nullable
as RulesForm,
  ));
}

/// Create a copy of BookingRulesState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RulesFormCopyWith<$Res> get form {
  
  return $RulesFormCopyWith<$Res>(_self.form, (value) {
    return _then(_self.copyWith(form: value));
  });
}
}

/// @nodoc


class BookingRulesSaving implements BookingRulesState {
  const BookingRulesSaving(this.form);
  

 final  RulesForm form;

/// Create a copy of BookingRulesState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BookingRulesSavingCopyWith<BookingRulesSaving> get copyWith => _$BookingRulesSavingCopyWithImpl<BookingRulesSaving>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is BookingRulesSaving&&(identical(other.form, form) || other.form == form));
}


@override
int get hashCode {
    return Object.hash(runtimeType,form);
}

@override
String toString() {
    return 'BookingRulesState.saving(form: $form)';
}


}

/// @nodoc
abstract mixin class $BookingRulesSavingCopyWith<$Res> implements $BookingRulesStateCopyWith<$Res> {
  factory $BookingRulesSavingCopyWith(BookingRulesSaving value, $Res Function(BookingRulesSaving) _then) = _$BookingRulesSavingCopyWithImpl;
@useResult
$Res call({
 RulesForm form
});


$RulesFormCopyWith<$Res> get form;

}
/// @nodoc
class _$BookingRulesSavingCopyWithImpl<$Res>
    implements $BookingRulesSavingCopyWith<$Res> {
  _$BookingRulesSavingCopyWithImpl(this._self, this._then);

  final BookingRulesSaving _self;
  final $Res Function(BookingRulesSaving) _then;

/// Create a copy of BookingRulesState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? form = null,}) {
  return _then(BookingRulesSaving(
null == form ? _self.form : form // ignore: cast_nullable_to_non_nullable
as RulesForm,
  ));
}

/// Create a copy of BookingRulesState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RulesFormCopyWith<$Res> get form {
  
  return $RulesFormCopyWith<$Res>(_self.form, (value) {
    return _then(_self.copyWith(form: value));
  });
}
}

// dart format on
